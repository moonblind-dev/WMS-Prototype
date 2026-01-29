require 'rails_helper'

RSpec.describe InventoryService do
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

  describe '.by_item' do
    it '품목별 재고를 집계한다' do
      Inventory.create!(
        item: item,
        location: location,
        quantity: 100,
        allocated_quantity: 30,
        status: :available
      )

      result = InventoryService.by_item(item.id)

      expect(result[:total_quantity]).to eq(100)
      expect(result[:total_allocated]).to eq(30)
      expect(result[:total_available]).to eq(70)
    end
  end

  describe '.by_location' do
    it '로케이션별 재고를 조회한다' do
      Inventory.create!(
        item: item,
        location: location,
        quantity: 50,
        allocated_quantity: 10,
        status: :available
      )

      result = InventoryService.by_location(location.id)

      expect(result[:total_quantity]).to eq(50)
      expect(result[:total_allocated]).to eq(10)
      expect(result[:total_available]).to eq(40)
    end
  end
end
