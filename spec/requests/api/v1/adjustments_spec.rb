require 'rails_helper'

RSpec.describe 'Api::V1::Adjustments', type: :request do
  let!(:admin) { create(:user, :admin) }
  let!(:item) { create(:item) }
  let!(:location) { create(:location) }

  before do
    sign_in admin
  end

  describe 'GET /api/v1/adjustments' do
    it '조정 목록을 조회한다' do
      create_list(:adjustment, 3, item: item, location: location, requested_by: admin)

      get '/api/v1/adjustments', as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(3)
    end

    it '품목으로 필터링한다' do
      other_item = create(:item)
      create(:adjustment, item: item, location: location, requested_by: admin)
      create(:adjustment, item: other_item, location: location, requested_by: admin)

      get '/api/v1/adjustments', params: { q: { item_id_eq: item.id } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(1)
    end
  end

  describe 'GET /api/v1/adjustments/:id' do
    it '조정 상세 정보를 조회한다' do
      adjustment = create(:adjustment, item: item, location: location, requested_by: admin)

      get "/api/v1/adjustments/#{adjustment.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['id']).to eq(adjustment.id)
    end
  end

  describe 'POST /api/v1/adjustments' do
    it '재고 증가 조정을 생성하고 재고를 업데이트한다' do
      inventory = create(:inventory, item: item, location: location, quantity: 100, allocated_quantity: 0)

      adjustment_params = {
        adjustment: {
          item_id: item.id,
          location_id: location.id,
          adjustment_quantity: 10,
          reason_code: 'other',
          reason_detail: '입고 누락'
        }
      }

      post '/api/v1/adjustments', params: adjustment_params, as: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['data']['adjustment_quantity']).to eq(10)

      inventory.reload
      expect(inventory.quantity).to eq(110)
    end

    it '재고 감소 조정을 생성하고 재고를 업데이트한다' do
      inventory = create(:inventory, item: item, location: location, quantity: 100, allocated_quantity: 0)

      adjustment_params = {
        adjustment: {
          item_id: item.id,
          location_id: location.id,
          adjustment_quantity: -10,
          reason_code: 'damage',
          reason_detail: '파손'
        }
      }

      post '/api/v1/adjustments', params: adjustment_params, as: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['data']['adjustment_quantity']).to eq(-10)

      inventory.reload
      expect(inventory.quantity).to eq(90)
    end

    it '재고가 부족한 경우 감소 조정 실패한다' do
      inventory = create(:inventory, item: item, location: location, quantity: 5, allocated_quantity: 0)

      adjustment_params = {
        adjustment: {
          item_id: item.id,
          location_id: location.id,
          adjustment_quantity: -10,
          reason_code: 'damage'
        }
      }

      post '/api/v1/adjustments', params: adjustment_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['error']).to include('음수가 될 수 없습니다')
    end

    it '필수 필드 없이 생성 시 실패한다' do
      adjustment_params = {
        adjustment: {
          item_id: nil,
          location_id: location.id,
          adjustment_quantity: 10
        }
      }

      post '/api/v1/adjustments', params: adjustment_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
