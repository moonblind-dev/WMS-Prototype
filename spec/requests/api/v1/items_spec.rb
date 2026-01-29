require 'rails_helper'

RSpec.describe 'Api::V1::Items', type: :request do
  let(:admin) { User.create!(email: 'admin@test.com', password: 'password', name: 'Admin', role: :admin) }

  before do
    sign_in admin
  end

  describe 'GET /api/v1/items' do
    it '품목 목록을 반환한다' do
      Item.create!(
        item_code: 'TEST001',
        barcode: '1234567890',
        name: '테스트 품목',
        unit: 'EA',
        active: true
      )

      get '/api/v1/items'

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['data']).to be_an(Array)
      expect(json['data'].first['name']).to eq('테스트 품목')
    end
  end

  describe 'POST /api/v1/items' do
    it '새 품목을 생성한다' do
      item_params = {
        item: {
          item_code: 'NEW001',
          barcode: '9876543210',
          name: '새 품목',
          unit: 'EA',
          category: '전자제품',
          brand: '테스트',
          active: true
        }
      }

      post '/api/v1/items', params: item_params

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['data']['name']).to eq('새 품목')
      expect(Item.count).to eq(1)
    end
  end

  describe 'GET /api/v1/items/:id' do
    it '특정 품목을 반환한다' do
      item = Item.create!(
        item_code: 'TEST002',
        barcode: '1111111111',
        name: '상세 조회 테스트',
        unit: 'EA',
        active: true
      )

      get "/api/v1/items/#{item.id}"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['data']['name']).to eq('상세 조회 테스트')
    end
  end
end
