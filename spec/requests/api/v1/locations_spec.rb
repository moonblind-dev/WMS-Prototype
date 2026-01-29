require 'rails_helper'

RSpec.describe 'Api::V1::Locations', type: :request do
  let!(:admin) { create(:user, :admin) }

  before do
    sign_in admin
  end

  describe 'GET /api/v1/locations' do
    it '로케이션 목록을 조회한다' do
      create_list(:location, 3)

      get '/api/v1/locations', as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(3)
    end

    it 'Zone별로 필터링한다' do
      create(:location, zone: 'A')
      create(:location, zone: 'B')

      get '/api/v1/locations', params: { q: { zone_eq: 'A' } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(1)
      expect(json['data'][0]['zone']).to eq('A')
    end

    it '로케이션 타입별로 필터링한다' do
      create(:location, location_type: 'general')
      create(:location, location_type: 'fast_mover')

      get '/api/v1/locations', params: { q: { location_type_eq: 'general' } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(1)
      expect(json['data'][0]['location_type']).to eq('general')
    end
  end

  describe 'GET /api/v1/locations/:id' do
    it '로케이션 상세 정보를 조회한다' do
      location = create(:location)

      get "/api/v1/locations/#{location.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['id']).to eq(location.id)
      expect(json['data']['location_code']).to eq(location.location_code)
    end
  end

  describe 'POST /api/v1/locations' do
    it '로케이션을 생성한다' do
      location_params = {
        location: {
          location_code: 'A-01-01-01-01',
          zone: 'A',
          aisle: '01',
          rack: '01',
          level: '01',
          bin: '01',
          location_type: 'general',
          barcode: 'LOCA0101010101',
          active: true
        }
      }

      post '/api/v1/locations', params: location_params, as: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['data']['location_code']).to eq('A-01-01-01-01')
      expect(json['data']['zone']).to eq('A')
    end

    it '필수 필드 없이 생성 시 실패한다' do
      location_params = {
        location: {
          location_code: ''
        }
      }

      post '/api/v1/locations', params: location_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it '중복된 location_code로 생성 시 실패한다' do
      existing = create(:location, location_code: 'A-01-01-01-01')
      location_params = {
        location: {
          location_code: 'A-01-01-01-01',
          zone: 'A',
          aisle: '01',
          rack: '01',
          level: '01',
          bin: '01',
          location_type: 'general'
        }
      }

      post '/api/v1/locations', params: location_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH /api/v1/locations/:id' do
    it '로케이션 정보를 수정한다' do
      location = create(:location)
      update_params = {
        location: {
          location_type: 'fast_mover',
          active: false
        }
      }

      patch "/api/v1/locations/#{location.id}", params: update_params, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['location_type']).to eq('fast_mover')
      expect(json['data']['active']).to be_falsey
    end

    it 'location_code는 수정할 수 없다' do
      location = create(:location, location_code: 'A-01-01-01-01')
      update_params = {
        location: {
          location_code: 'B-01-01-01-01'
        }
      }

      patch "/api/v1/locations/#{location.id}", params: update_params, as: :json

      location.reload
      expect(location.location_code).to eq('A-01-01-01-01')
    end
  end

  describe 'DELETE /api/v1/locations/:id' do
    it '재고가 없는 로케이션을 삭제한다' do
      location = create(:location)

      delete "/api/v1/locations/#{location.id}", as: :json

      expect(response).to have_http_status(:ok)
      expect(Location.exists?(location.id)).to be_falsey
    end

    it '재고가 있는 로케이션 삭제 시 실패한다' do
      location = create(:location)
      item = create(:item)
      create(:inventory, location: location, item: item, quantity: 10)

      delete "/api/v1/locations/#{location.id}", as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(Location.exists?(location.id)).to be_truthy
    end
  end
end
