require 'rails_helper'

RSpec.describe 'Api::V1::Partners', type: :request do
  let!(:admin) { create(:user, :admin) }

  before do
    sign_in admin
  end

  describe 'GET /api/v1/partners' do
    it '거래처 목록을 조회한다' do
      create_list(:partner, 3)

      get '/api/v1/partners', as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(3)
    end

    it '거래처 구분으로 필터링한다' do
      create(:partner, partner_type: 'supplier')
      create(:partner, partner_type: 'customer')

      get '/api/v1/partners', params: { q: { partner_type_eq: 'supplier' } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(1)
      expect(json['data'][0]['partner_type']).to eq('supplier')
    end

    it '거래처명으로 검색한다' do
      create(:partner, name: 'ABC 공급사')
      create(:partner, name: 'XYZ 고객사')

      get '/api/v1/partners', params: { q: { name_cont: 'ABC' } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].size).to eq(1)
      expect(json['data'][0]['name']).to include('ABC')
    end
  end

  describe 'GET /api/v1/partners/:id' do
    it '거래처 상세 정보를 조회한다' do
      partner = create(:partner)

      get "/api/v1/partners/#{partner.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['id']).to eq(partner.id)
      expect(json['data']['name']).to eq(partner.name)
    end
  end

  describe 'POST /api/v1/partners' do
    it '거래처를 생성한다' do
      partner_params = {
        partner: {
          partner_code: 'SUP001',
          name: '테스트 공급업체',
          partner_type: 'supplier',
          contact_name: '홍길동',
          contact_phone: '010-1234-5678',
          contact_email: 'test@example.com',
          address: '서울시 강남구',
          city: '서울',
          postal_code: '12345',
          active: true
        }
      }

      post '/api/v1/partners', params: partner_params, as: :json

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['data']['partner_code']).to eq('SUP001')
      expect(json['data']['name']).to eq('테스트 공급업체')
    end

    it '필수 필드 없이 생성 시 실패한다' do
      partner_params = {
        partner: {
          partner_code: '',
          name: ''
        }
      }

      post '/api/v1/partners', params: partner_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it '중복된 partner_code로 생성 시 실패한다' do
      existing = create(:partner, partner_code: 'SUP001')
      partner_params = {
        partner: {
          partner_code: 'SUP001',
          name: '테스트 거래처',
          partner_type: 'supplier'
        }
      }

      post '/api/v1/partners', params: partner_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH /api/v1/partners/:id' do
    it '거래처 정보를 수정한다' do
      partner = create(:partner)
      update_params = {
        partner: {
          name: '수정된 거래처명',
          contact_phone: '010-9999-9999',
          active: false
        }
      }

      patch "/api/v1/partners/#{partner.id}", params: update_params, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['name']).to eq('수정된 거래처명')
      expect(json['data']['contact_phone']).to eq('010-9999-9999')
      expect(json['data']['active']).to be_falsey
    end

    it 'partner_code는 수정할 수 없다' do
      partner = create(:partner, partner_code: 'SUP001')
      update_params = {
        partner: {
          partner_code: 'SUP999'
        }
      }

      patch "/api/v1/partners/#{partner.id}", params: update_params, as: :json

      partner.reload
      expect(partner.partner_code).to eq('SUP001')
    end
  end

  describe 'DELETE /api/v1/partners/:id' do
    it '거래처를 삭제한다' do
      partner = create(:partner)

      delete "/api/v1/partners/#{partner.id}", as: :json

      expect(response).to have_http_status(:ok)
      expect(Partner.exists?(partner.id)).to be_falsey
    end

    it '거래 이력이 있는 거래처 삭제 시 실패한다' do
      partner = create(:partner, partner_type: 'supplier')
      inbound = create(:inbound, partner: partner)

      delete "/api/v1/partners/#{partner.id}", as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(Partner.exists?(partner.id)).to be_truthy
    end
  end
end
