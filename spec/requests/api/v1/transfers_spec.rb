require 'rails_helper'

RSpec.describe 'Api::V1::Transfers', type: :request do
  let!(:admin) { create(:user, :admin) }
  let!(:item) { create(:item) }
  let!(:from_location) { create(:location, zone: 'A') }
  let!(:to_location) { create(:location, zone: 'B') }

  before do
    sign_in admin
  end

  describe 'GET /api/v1/transfers' do
    it '이동 목록을 조회한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      create_list(:transfer, 3, item: item, from_location: from_location, to_location: to_location, quantity: 10)

      get '/api/v1/transfers', as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(3)
    end

    it '상태별로 필터링한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      create(:transfer, item: item, from_location: from_location, to_location: to_location, quantity: 10, status: :pending)
      create(:transfer, item: item, from_location: from_location, to_location: to_location, quantity: 10, status: :completed)

      get '/api/v1/transfers', params: { q: { status_eq: 'pending' } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(1)
      expect(json['data'][0]['status']).to eq('pending')
    end

    it '출발 로케이션으로 필터링한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      create(:transfer, item: item, from_location: from_location, to_location: to_location, quantity: 10)
      other_location = create(:location, zone: 'C')
      other_inventory = create(:inventory, item: item, location: other_location, quantity: 100, allocated_quantity: 0)
      create(:transfer, item: item, from_location: other_location, to_location: to_location, quantity: 10)

      get '/api/v1/transfers', params: { q: { from_location_id_eq: from_location.id } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(1)
    end
  end

  describe 'GET /api/v1/transfers/:id' do
    it '이동 상세 정보를 조회한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      transfer = create(:transfer, item: item, from_location: from_location, to_location: to_location, quantity: 10)

      get "/api/v1/transfers/#{transfer.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['id']).to eq(transfer.id)
      expect(json['data']['item_id']).to eq(item.id)
    end
  end

  describe 'POST /api/v1/transfers' do
    it '재고 이동을 생성한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0, lot_number: 'LOT001')

      transfer_params = {
        transfer: {
          item_id: item.id,
          from_location_id: from_location.id,
          to_location_id: to_location.id,
          quantity: 10,
          lot_number: 'LOT001'
        }
      }

      post '/api/v1/transfers', params: transfer_params, as: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['data']['status']).to eq('pending')
      expect(json['data']['quantity']).to eq(10)
    end

    it '필수 필드 없이 생성 시 실패한다' do
      transfer_params = {
        transfer: {
          item_id: nil,
          from_location_id: from_location.id,
          to_location_id: to_location.id,
          quantity: 10
        }
      }

      post '/api/v1/transfers', params: transfer_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it '출발지와 도착지가 같으면 생성 실패한다' do
      transfer_params = {
        transfer: {
          item_id: item.id,
          from_location_id: from_location.id,
          to_location_id: from_location.id,
          quantity: 10
        }
      }

      post '/api/v1/transfers', params: transfer_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['error']).to include('출발지와 도착지가 같을 수 없습니다')
    end

    it '재고 부족 시 생성 실패한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 5, allocated_quantity: 0)

      transfer_params = {
        transfer: {
          item_id: item.id,
          from_location_id: from_location.id,
          to_location_id: to_location.id,
          quantity: 10
        }
      }

      post '/api/v1/transfers', params: transfer_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['error']).to include('재고가 부족합니다')
    end
  end

  describe 'POST /api/v1/transfers/:id/execute' do
    it '이동을 실행하고 재고를 업데이트한다' do
      from_inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      transfer = create(:transfer,
                       item: item,
                       from_location: from_location,
                       to_location: to_location,
                       quantity: 10,
                       status: :pending)

      post "/api/v1/transfers/#{transfer.id}/execute", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['status']).to eq('completed')

      # 출발지 재고 감소 확인
      from_inventory.reload
      expect(from_inventory.quantity).to eq(90)

      # 도착지 재고 증가 확인
      to_inventory = Inventory.find_by(item: item, location: to_location)
      expect(to_inventory).to be_present
      expect(to_inventory.quantity).to eq(10)
    end

    it '이미 완료된 이동은 재실행 실패한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      transfer = create(:transfer,
                       item: item,
                       from_location: from_location,
                       to_location: to_location,
                       quantity: 10,
                       status: :completed)

      post "/api/v1/transfers/#{transfer.id}/execute", as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['error']).to include('이미 완료된 이동입니다')
    end
  end

  describe 'DELETE /api/v1/transfers/:id' do
    it '대기 중인 이동을 취소한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      transfer = create(:transfer,
                       item: item,
                       from_location: from_location,
                       to_location: to_location,
                       quantity: 10,
                       status: :pending)

      delete "/api/v1/transfers/#{transfer.id}", as: :json

      expect(response).to have_http_status(:ok)
      transfer.reload
      expect(transfer.status).to eq('cancelled')
    end

    it '완료된 이동은 취소 실패한다' do
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      transfer = create(:transfer,
                       item: item,
                       from_location: from_location,
                       to_location: to_location,
                       quantity: 10,
                       status: :completed)

      delete "/api/v1/transfers/#{transfer.id}", as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
