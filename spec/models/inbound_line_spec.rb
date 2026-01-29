require 'rails_helper'

RSpec.describe InboundLine, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:line_number) }
    it { is_expected.to validate_presence_of(:expected_quantity) }
    it { is_expected.to validate_numericality_of(:expected_quantity).is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:received_quantity).is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_numericality_of(:defect_quantity).is_greater_than_or_equal_to(0) }
  end

  describe 'status enum' do
    it 'defines pending status' do
      line = build(:inbound_line, status: :pending)
      expect(line.pending?).to be true
    end

    it 'defines receiving status' do
      line = build(:inbound_line, status: :receiving)
      expect(line.receiving?).to be true
    end

    it 'defines putaway status' do
      line = build(:inbound_line, status: :putaway)
      expect(line.putaway?).to be true
    end

    it 'defines completed status' do
      line = build(:inbound_line, status: :completed)
      expect(line.completed?).to be true
    end

    it 'defines cancelled status' do
      line = build(:inbound_line, status: :cancelled)
      expect(line.cancelled?).to be true
    end

    it 'defaults to pending' do
      line = InboundLine.new
      expect(line.status).to eq('pending')
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:inbound) }
    it { is_expected.to belong_to(:item) }
    it { is_expected.to belong_to(:location).optional }
  end
end
