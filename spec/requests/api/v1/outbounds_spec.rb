require 'rails_helper'

RSpec.describe 'Api::V1::Outbounds', type: :request do
  let!(:admin) { create(:user, :admin) }
  let!(:partner) { create(:partner, partner_type: 'customer') }
  let!(:item) { create(:item) }
  let!(:location) { create(:location) }

  before do
    sign_in admin
  end

  describe 'GET /api/v1/outbounds' do
    it '출고 목록을 조회한다' do
      create_list(:outbound, 3, partner: partner)

      get '/api/v1/outbounds', as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(3)
    end

    it '상태별로 출고를 필터링한다' do
      create(:outbound, partner: partner, status: :received)
      create(:outbound, partner: partner, status: :allocated)

      get '/api/v1/outbounds', params: { q: { status_eq: 'received' } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(1)
      expect(json['data'][0]['status']).to eq('received')
    end
  end

  describe 'GET /api/v1/outbounds/:id' do
    it '출고 상세 정보를 조회한다' do
      outbound = create(:outbound, partner: partner)
      create(:outbound_line, outbound: outbound, item: item, location: location)

      get "/api/v1/outbounds/#{outbound.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['id']).to eq(outbound.id)
      expect(json['data']['outbound_lines'].size).to eq(1)
    end
  end

  describe 'POST /api/v1/outbounds' do
    it '출고를 생성한다' do
      outbound_params = {
        outbound: {
          partner_id: partner.id,
          expected_date: Date.tomorrow,
          priority: 1,
          shipping_address: '서울시 강남구',
          outbound_lines_attributes: [
            {
              line_number: 1,
              item_id: item.id,
              ordered_quantity: 10
            }
          ]
        }
      }

      post '/api/v1/outbounds', params: outbound_params, as: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['data']['partner_id']).to eq(partner.id)
      expect(json['data']['status']).to eq('received')
    end

    it '필수 필드 없이 출고 생성 시 실패한다' do
      outbound_params = {
        outbound: {
          partner_id: nil,
          expected_date: Date.tomorrow
        }
      }

      post '/api/v1/outbounds', params: outbound_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH /api/v1/outbounds/:id' do
    it '출고 정보를 수정한다' do
      outbound = create(:outbound, partner: partner)
      update_params = {
        outbound: {
          shipping_address: '서울시 서초구'
        }
      }

      patch "/api/v1/outbounds/#{outbound.id}", params: update_params, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['shipping_address']).to eq('서울시 서초구')
    end
  end

  describe 'DELETE /api/v1/outbounds/:id' do
    it '출고를 삭제한다' do
      outbound = create(:outbound, partner: partner)

      delete "/api/v1/outbounds/#{outbound.id}", as: :json

      expect(response).to have_http_status(:ok)
      expect(Outbound.exists?(outbound.id)).to be_falsey
    end
  end

  describe 'POST /api/v1/outbounds/:id/allocate' do
    it '재고를 할당한다' do
      outbound = create(:outbound, partner: partner, status: :received)
      outbound_line = create(:outbound_line, outbound: outbound, item: item, ordered_quantity: 10)
      inventory = create(:inventory, item: item, location: location, quantity: 20, allocated_quantity: 0)

      post "/api/v1/outbounds/#{outbound.id}/allocate", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['status']).to eq('allocated')

      inventory.reload
      expect(inventory.allocated_quantity).to eq(10)
    end

    it '재고 부족 시 할당 실패한다' do
      outbound = create(:outbound, partner: partner, status: :received)
      create(:outbound_line, outbound: outbound, item: item, ordered_quantity: 10)
      create(:inventory, item: item, location: location, quantity: 5, allocated_quantity: 0)

      post "/api/v1/outbounds/#{outbound.id}/allocate", as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['error']).to include('재고가 부족')
    end

    it '이미 할당된 출고는 재할당 실패한다' do
      outbound = create(:outbound, partner: partner, status: :allocated)

      post "/api/v1/outbounds/#{outbound.id}/allocate", as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'POST /api/v1/outbounds/:id/pick' do
    let(:outbound) { create(:outbound, partner: partner, status: :allocated) }
    let(:outbound_line) do
      create(:outbound_line,
             outbound: outbound,
             item: item,
             location: location,
             ordered_quantity: 10,
             picked_quantity: 0)
    end

    before do
      create(:inventory, item: item, location: location, quantity: 20, allocated_quantity: 10)
    end

    it '피킹을 처리한다' do
      pick_params = {
        line_id: outbound_line.id,
        location_id: location.id,
        item_id: item.id,
        quantity: 10
      }

      post "/api/v1/outbounds/#{outbound.id}/pick", params: pick_params, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['status']).to eq('picked')

      outbound_line.reload
      expect(outbound_line.picked_quantity).to eq(10)
    end

    it '부분 피킹을 처리한다' do
      pick_params = {
        line_id: outbound_line.id,
        location_id: location.id,
        item_id: item.id,
        quantity: 5
      }

      post "/api/v1/outbounds/#{outbound.id}/pick", params: pick_params, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['status']).to eq('picking')

      outbound_line.reload
      expect(outbound_line.picked_quantity).to eq(5)
    end

    it '로케이션 불일치 시 피킹 실패한다' do
      wrong_location = create(:location)
      pick_params = {
        line_id: outbound_line.id,
        location_id: wrong_location.id,
        item_id: item.id,
        quantity: 10
      }

      post "/api/v1/outbounds/#{outbound.id}/pick", params: pick_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['error']).to include('로케이션이 일치하지 않습니다')
    end

    it '품목 불일치 시 피킹 실패한다' do
      wrong_item = create(:item)
      pick_params = {
        line_id: outbound_line.id,
        location_id: location.id,
        item_id: wrong_item.id,
        quantity: 10
      }

      post "/api/v1/outbounds/#{outbound.id}/pick", params: pick_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['error']).to include('품목이 일치하지 않습니다')
    end
  end

  describe 'POST /api/v1/outbounds/:id/pack' do
    it '포장을 처리한다' do
      outbound = create(:outbound, partner: partner, status: :picked)
      pack_params = {
        box_count: 2,
        total_weight: 15.5,
        tracking_number: 'TRK123456',
        packing_notes: '파손주의'
      }

      post "/api/v1/outbounds/#{outbound.id}/pack", params: pack_params, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['status']).to eq('packed')
      expect(json['data']['tracking_number']).to eq('TRK123456')
    end

    it '피킹되지 않은 출고는 포장 실패한다' do
      outbound = create(:outbound, partner: partner, status: :allocated)

      post "/api/v1/outbounds/#{outbound.id}/pack", as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'POST /api/v1/outbounds/:id/ship' do
    let(:outbound) { create(:outbound, partner: partner, status: :packed) }
    let(:outbound_line) do
      create(:outbound_line,
             outbound: outbound,
             item: item,
             location: location,
             ordered_quantity: 10,
             picked_quantity: 10)
    end
    let(:inventory) do
      create(:inventory,
             item: item,
             location: location,
             quantity: 20,
             allocated_quantity: 10)
    end

    before do
      outbound_line # ensure line exists
      inventory # ensure inventory exists
    end

    it '출하를 처리하고 재고를 차감한다' do
      ship_params = {
        carrier: 'CJ대한통운',
        tracking_number: 'TRK123456'
      }

      post "/api/v1/outbounds/#{outbound.id}/ship", params: ship_params, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['status']).to eq('shipped')
      expect(json['data']['shipped_date']).to be_present

      inventory.reload
      expect(inventory.quantity).to eq(10)
      expect(inventory.allocated_quantity).to eq(0)
    end

    it '포장되지 않은 출고는 출하 실패한다' do
      outbound.update(status: :picked)

      post "/api/v1/outbounds/#{outbound.id}/ship", as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
