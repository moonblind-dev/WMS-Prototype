require 'rails_helper'

RSpec.describe Inbound, type: :model do
  describe 'validations' do
    subject { build(:inbound) }

    it { is_expected.to validate_presence_of(:expected_date) }

    it 'auto-generates inbound_number' do
      inbound = build(:inbound, inbound_number: nil)
      inbound.valid?
      expect(inbound.inbound_number).to be_present
    end

    it 'validates uniqueness of inbound_number' do
      existing = create(:inbound)
      duplicate = build(:inbound, inbound_number: existing.inbound_number)
      expect(duplicate).not_to be_valid
    end
  end

  describe 'status enum' do
    it 'defines scheduled status' do
      inbound = build(:inbound, status: :scheduled)
      expect(inbound.scheduled?).to be true
    end

    it 'defines arrived status' do
      inbound = build(:inbound, status: :arrived)
      expect(inbound.arrived?).to be true
    end

    it 'defines receiving status' do
      inbound = build(:inbound, status: :receiving)
      expect(inbound.receiving?).to be true
    end

    it 'defines completed status' do
      inbound = build(:inbound, status: :completed)
      expect(inbound.completed?).to be true
    end

    it 'defines cancelled status' do
      inbound = build(:inbound, status: :cancelled)
      expect(inbound.cancelled?).to be true
    end

    it 'defaults to scheduled' do
      inbound = Inbound.new
      expect(inbound.status).to eq('scheduled')
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:partner) }
    it { is_expected.to belong_to(:created_by).class_name('User').optional }
    it { is_expected.to belong_to(:updated_by).class_name('User').optional }
    it { is_expected.to have_many(:inbound_lines).dependent(:destroy) }
  end
end
