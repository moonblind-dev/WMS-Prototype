require 'rails_helper'

RSpec.describe Outbound, type: :model do
  describe 'validations' do
    subject { build(:outbound) }

    it { is_expected.to validate_presence_of(:expected_date) }
    it { is_expected.to validate_presence_of(:priority) }

    it 'auto-generates outbound_number' do
      outbound = build(:outbound, outbound_number: nil)
      outbound.valid?
      expect(outbound.outbound_number).to be_present
    end

    it 'validates uniqueness of outbound_number' do
      existing = create(:outbound)
      duplicate = build(:outbound, outbound_number: existing.outbound_number)
      expect(duplicate).not_to be_valid
    end
  end

  describe 'status enum' do
    it 'defines received status' do
      outbound = build(:outbound, status: :received)
      expect(outbound.received?).to be true
    end

    it 'defines allocated status' do
      outbound = build(:outbound, status: :allocated)
      expect(outbound.allocated?).to be true
    end

    it 'defines picking status' do
      outbound = build(:outbound, status: :picking)
      expect(outbound.picking?).to be true
    end

    it 'defines picked status' do
      outbound = build(:outbound, status: :picked)
      expect(outbound.picked?).to be true
    end

    it 'defines packing status' do
      outbound = build(:outbound, status: :packing)
      expect(outbound.packing?).to be true
    end

    it 'defines packed status' do
      outbound = build(:outbound, status: :packed)
      expect(outbound.packed?).to be true
    end

    it 'defines shipped status' do
      outbound = build(:outbound, status: :shipped)
      expect(outbound.shipped?).to be true
    end

    it 'defines cancelled status' do
      outbound = build(:outbound, status: :cancelled)
      expect(outbound.cancelled?).to be true
    end

    it 'defaults to received' do
      outbound = Outbound.new
      expect(outbound.status).to eq('received')
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:partner) }
    it { is_expected.to belong_to(:created_by).class_name('User').optional }
    it { is_expected.to belong_to(:updated_by).class_name('User').optional }
    it { is_expected.to have_many(:outbound_lines).dependent(:destroy) }
  end
end
