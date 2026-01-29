require 'rails_helper'

RSpec.describe OutboundLine, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:line_number) }
    it { is_expected.to validate_presence_of(:ordered_quantity) }
    it { is_expected.to validate_numericality_of(:ordered_quantity).is_greater_than(0) }
    it { is_expected.to validate_numericality_of(:allocated_quantity).is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_numericality_of(:picked_quantity).is_greater_than_or_equal_to(0) }
  end

  describe 'status enum' do
    it 'defines pending status' do
      line = build(:outbound_line, status: :pending)
      expect(line.pending?).to be true
    end

    it 'defines allocated status' do
      line = build(:outbound_line, status: :allocated)
      expect(line.allocated?).to be true
    end

    it 'defines picking status' do
      line = build(:outbound_line, status: :picking)
      expect(line.picking?).to be true
    end

    it 'defines picked status' do
      line = build(:outbound_line, status: :picked)
      expect(line.picked?).to be true
    end

    it 'defines short status' do
      line = build(:outbound_line, status: :short)
      expect(line.short?).to be true
    end

    it 'defines cancelled status' do
      line = build(:outbound_line, status: :cancelled)
      expect(line.cancelled?).to be true
    end

    it 'defaults to pending' do
      line = OutboundLine.new
      expect(line.status).to eq('pending')
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:outbound) }
    it { is_expected.to belong_to(:item) }
    it { is_expected.to belong_to(:location).optional }
  end
end
