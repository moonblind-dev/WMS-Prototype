require 'rails_helper'

RSpec.describe InboundService, type: :service do
  let!(:admin) { create(:user, :admin) }
  let!(:partner) { create(:partner, :supplier) }
  let!(:item1) { create(:item) }
  let!(:item2) { create(:item) }
  let!(:location1) { create(:location, :general) }
  let!(:location2) { create(:location, :general) }

  describe '.create_inbound' do
    let(:valid_params) do
      {
        partner_id: partner.id,
        expected_date: Date.tomorrow,
        notes: '테스트 입고',
        lines: [
          { item_id: item1.id, expected_quantity: 100, lot_number: 'LOT001' },
          { item_id: item2.id, expected_quantity: 50, lot_number: 'LOT002' }
        ]
      }
    end

    it '입고 예정을 생성한다' do
      result = InboundService.create_inbound(valid_params, admin)

      expect(result[:success]).to be true
      expect(result[:inbound]).to be_persisted
      expect(result[:inbound].status).to eq('scheduled')
      expect(result[:inbound].inbound_lines.count).to eq(2)
    end

    it '입고 번호가 자동 생성된다' do
      result = InboundService.create_inbound(valid_params, admin)

      expect(result[:inbound].inbound_number).to match(/^IN\d{8}\d{4}$/)
    end

    it '라인 번호가 순서대로 할당된다' do
      result = InboundService.create_inbound(valid_params, admin)

      lines = result[:inbound].inbound_lines.order(:line_number)
      expect(lines.map(&:line_number)).to eq([1, 2])
    end

    it '필수 파라미터가 없으면 실패한다' do
      invalid_params = { partner_id: nil, expected_date: nil, lines: [] }
      result = InboundService.create_inbound(invalid_params, admin)

      expect(result[:success]).to be false
      expect(result[:errors]).to be_present
    end
  end

  describe '.receive' do
    let!(:inbound) { create(:inbound, partner: partner, status: :scheduled) }
    let!(:line1) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100, received_quantity: 0) }
    let!(:line2) { create(:inbound_line, inbound: inbound, item: item2, expected_quantity: 50, received_quantity: 0) }

    it '입고 검수를 처리한다' do
      receive_params = {
        lines: [
          { id: line1.id, received_quantity: 95, defect_quantity: 5 },
          { id: line2.id, received_quantity: 50, defect_quantity: 0 }
        ]
      }

      result = InboundService.receive(inbound, receive_params, admin)

      expect(result[:success]).to be true
      expect(line1.reload.received_quantity).to eq(95)
      expect(line1.defect_quantity).to eq(5)
      expect(line1.status).to eq('receiving')
      expect(inbound.reload.status).to eq('receiving')
    end

    it '완료된 입고는 검수할 수 없다' do
      inbound.update!(status: :completed)

      result = InboundService.receive(inbound, { lines: [] }, admin)

      expect(result[:success]).to be false
      expect(result[:errors]).to include('이미 완료된 입고입니다.')
    end
  end

  describe '.putaway' do
    let!(:inbound) { create(:inbound, partner: partner, status: :receiving) }
    let!(:line) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100, received_quantity: 100, status: :receiving) }

    it '적치 처리를 수행한다' do
      putaway_params = {
        lines: [
          { id: line.id, location_id: location1.id, quantity: 100 }
        ]
      }

      result = InboundService.putaway(inbound, putaway_params, admin)

      expect(result[:success]).to be true
      expect(line.reload.location_id).to eq(location1.id)
      expect(line.status).to eq('completed')
    end

    it '적치 시 재고가 증가한다' do
      putaway_params = {
        lines: [
          { id: line.id, location_id: location1.id, quantity: 100, lot_number: 'LOT001' }
        ]
      }

      expect {
        InboundService.putaway(inbound, putaway_params, admin)
      }.to change(Inventory, :count).by(1)

      inventory = Inventory.last
      expect(inventory.item_id).to eq(item1.id)
      expect(inventory.location_id).to eq(location1.id)
      expect(inventory.quantity).to eq(100)
      expect(inventory.lot_number).to eq('LOT001')
    end

    it '기존 재고가 있으면 수량을 증가시킨다' do
      existing_inventory = create(:inventory, item: item1, location: location1, quantity: 50, lot_number: 'LOT001')

      putaway_params = {
        lines: [
          { id: line.id, location_id: location1.id, quantity: 100, lot_number: 'LOT001' }
        ]
      }

      expect {
        InboundService.putaway(inbound, putaway_params, admin)
      }.not_to change(Inventory, :count)

      expect(existing_inventory.reload.quantity).to eq(150)
    end
  end

  describe '.complete' do
    let!(:inbound) { create(:inbound, partner: partner, status: :receiving) }
    let!(:line1) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100, received_quantity: 100, status: :completed, location: location1) }
    let!(:line2) { create(:inbound_line, inbound: inbound, item: item2, expected_quantity: 50, received_quantity: 50, status: :completed, location: location2) }

    it '입고를 완료 처리한다' do
      result = InboundService.complete(inbound, admin)

      expect(result[:success]).to be true
      expect(inbound.reload.status).to eq('completed')
      expect(inbound.received_date).to be_present
    end

    it '미완료 라인이 있으면 완료할 수 없다' do
      line1.update!(status: :receiving)

      result = InboundService.complete(inbound, admin)

      expect(result[:success]).to be false
      expect(result[:errors]).to include('미완료된 라인이 있습니다.')
    end
  end

  describe '.cancel' do
    let!(:inbound) { create(:inbound, partner: partner, status: :scheduled) }
    let!(:line) { create(:inbound_line, inbound: inbound, item: item1, expected_quantity: 100) }

    it '입고를 취소 처리한다' do
      result = InboundService.cancel(inbound, '테스트 취소 사유', admin)

      expect(result[:success]).to be true
      expect(inbound.reload.status).to eq('cancelled')
      expect(line.reload.status).to eq('cancelled')
    end

    it '완료된 입고는 취소할 수 없다' do
      inbound.update!(status: :completed)

      result = InboundService.cancel(inbound, '취소 사유', admin)

      expect(result[:success]).to be false
      expect(result[:errors]).to include('완료된 입고는 취소할 수 없습니다.')
    end

    it '재고가 적치된 입고는 취소할 수 없다' do
      create(:inventory, item: item1, location: location1, quantity: 100)
      inbound.update!(status: :receiving)
      line.update!(status: :completed, location: location1, received_quantity: 100)

      result = InboundService.cancel(inbound, '취소 사유', admin)

      expect(result[:success]).to be false
      expect(result[:errors]).to include('이미 적치된 재고가 있어 취소할 수 없습니다.')
    end
  end

  describe '.search' do
    let!(:inbound1) { create(:inbound, partner: partner, status: :scheduled, expected_date: Date.today) }
    let!(:inbound2) { create(:inbound, partner: partner, status: :completed, expected_date: Date.yesterday) }

    it '상태로 검색한다' do
      result = InboundService.search(status: 'scheduled')

      expect(result.count).to eq(1)
      expect(result.first).to eq(inbound1)
    end

    it '날짜 범위로 검색한다' do
      result = InboundService.search(from_date: Date.yesterday, to_date: Date.today)

      expect(result.count).to eq(2)
    end
  end
end
