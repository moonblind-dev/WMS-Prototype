require 'rails_helper'

RSpec.describe 'Api::V1::Inbounds', type: :request do
  let!(:admin) { create(:user, :admin) }
  let!(:partner) { create(:partner, :supplier) }
  let!(:item1) { create(:item) }
  let!(:item2) { create(:item) }
  let!(:location) { create(:location, :general) }

  before do
    sign_in admin
  end

  describe 'GET /api/v1/inbounds' do
    let!(:inbound1) { create(:inbound, partner: partner, status: :scheduled) }
    let!(:inbound2) { create(:inbound, partner: partner, status: :completed) }

    it '입고 목록을 반환한다' do
      get '/api/v1/inbounds', as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']).to be_an(Array)
      expect(json['data'].length).to eq(2)
    end

    it '상태로 필터링한다' do
      get '/api/v1/inbounds', params: { q: { status_eq: 'scheduled' } }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data'].length).to eq(1)
    end

    it '페이지네이션이 적용된다' do
      get '/api/v1/inbounds', params: { page: 1, per_page: 10 }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['meta']).to include('current_page', 'total_pages', 'total_count')
    end
  end

  describe 'GET /api/v1/inbounds/:id' do
    let!(:inbound) { create(:inbound, partner: partner) }
    let!(:line) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100) }

    it '입고 상세를 반환한다' do
      get "/api/v1/inbounds/#{inbound.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['data']['id']).to eq(inbound.id)
      expect(json['data']['lines']).to be_an(Array)
      expect(json['data']['lines'].length).to eq(1)
    end

    it '존재하지 않는 입고는 404를 반환한다' do
      get '/api/v1/inbounds/99999', as: :json

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST /api/v1/inbounds' do
    let(:valid_params) do
      {
        partner_id: partner.id,
        expected_date: Date.tomorrow.to_s,
        notes: '테스트 입고',
        lines: [
          { item_id: item1.id, expected_quantity: 100, lot_number: 'LOT001' },
          { item_id: item2.id, expected_quantity: 50 }
        ]
      }
    end

    it '입고 예정을 생성한다' do
      expect {
        post '/api/v1/inbounds', params: valid_params, as: :json
      }.to change(Inbound, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['data']['status']).to eq('scheduled')
      expect(json['data']['lines'].length).to eq(2)
    end

    it '필수 파라미터 누락 시 에러를 반환한다' do
      post '/api/v1/inbounds', params: { partner_id: nil }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'POST /api/v1/inbounds/:id/receive' do
    let!(:inbound) { create(:inbound, partner: partner, status: :scheduled) }
    let!(:line) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100) }

    it '입고 검수를 처리한다' do
      receive_params = {
        lines: [
          { id: line.id, received_quantity: 95, defect_quantity: 5 }
        ]
      }

      post "/api/v1/inbounds/#{inbound.id}/receive", params: receive_params, as: :json

      expect(response).to have_http_status(:ok)
      expect(line.reload.received_quantity).to eq(95)
      expect(inbound.reload.status).to eq('receiving')
    end
  end

  describe 'POST /api/v1/inbounds/:id/putaway' do
    let!(:inbound) { create(:inbound, partner: partner, status: :receiving) }
    let!(:line) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100, received_quantity: 100, status: :receiving) }

    it '적치 처리를 수행한다' do
      putaway_params = {
        lines: [
          { id: line.id, location_id: location.id, quantity: 100 }
        ]
      }

      expect {
        post "/api/v1/inbounds/#{inbound.id}/putaway", params: putaway_params, as: :json
      }.to change(Inventory, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(line.reload.status).to eq('completed')
    end
  end

  describe 'POST /api/v1/inbounds/:id/complete' do
    let!(:inbound) { create(:inbound, partner: partner, status: :receiving) }
    let!(:line) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100, received_quantity: 100, status: :completed, location: location) }

    it '입고를 완료 처리한다' do
      post "/api/v1/inbounds/#{inbound.id}/complete", as: :json

      expect(response).to have_http_status(:ok)
      expect(inbound.reload.status).to eq('completed')
    end
  end

  describe 'DELETE /api/v1/inbounds/:id' do
    let!(:inbound) { create(:inbound, partner: partner, status: :scheduled) }
    let!(:line) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100) }

    it '입고를 취소한다' do
      delete "/api/v1/inbounds/#{inbound.id}", params: { reason: '테스트 취소' }, as: :json

      expect(response).to have_http_status(:ok)
      expect(inbound.reload.status).to eq('cancelled')
    end

    it '완료된 입고는 취소할 수 없다' do
      inbound.update!(status: :completed)

      delete "/api/v1/inbounds/#{inbound.id}", params: { reason: '취소' }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
