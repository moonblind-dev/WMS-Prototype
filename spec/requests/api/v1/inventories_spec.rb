require 'rails_helper'

RSpec.describe 'Api::V1::Inventories', type: :request do
  let(:admin) { User.create!(email: 'admin@test.com', password: 'password', name: 'Admin', role: :admin) }
  let(:item) do
    Item.create!(
      item_code: 'ITEM001',
      barcode: '1234567890',
      name: '테스트 품목',
      unit: 'EA',
      active: true
    )
  end
  let(:location) do
    Location.create!(
      location_code: 'A-01-01-01-01',
      barcode: 'LOC001',
      zone: 'A',
      aisle: '01',
      rack: '01',
      level: '01',
      bin: '01',
      location_type: :general,
      active: true
    )
  end

  before do
    sign_in admin
  end

  describe 'GET /api/v1/inventories' do
    it '재고 목록을 반환한다' do
      Inventory.create!(
        item: item,
        location: location,
        quantity: 100,
        allocated_quantity: 0,
        status: :available
      )

      get '/api/v1/inventories'

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['data']).to be_an(Array)
    end
  end
end
