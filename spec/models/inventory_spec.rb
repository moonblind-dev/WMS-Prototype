require 'rails_helper'

RSpec.describe Inventory, type: :model do
  describe 'validations' do
    subject { build(:inventory) }

    it { is_expected.to validate_presence_of(:quantity) }
    it { is_expected.to validate_presence_of(:allocated_quantity) }
    it { is_expected.to validate_numericality_of(:quantity).is_greater_than_or_equal_to(0) }
    it { is_expected.to validate_numericality_of(:allocated_quantity).is_greater_than_or_equal_to(0) }
  end

  describe 'status enum' do
    it 'defines available status' do
      inventory = build(:inventory, status: :available)
      expect(inventory.available?).to be true
    end

    it 'defines reserved status' do
      inventory = build(:inventory, status: :reserved)
      expect(inventory.reserved?).to be true
    end

    it 'defines hold status' do
      inventory = build(:inventory, status: :hold)
      expect(inventory.hold?).to be true
    end

    it 'defines damaged status' do
      inventory = build(:inventory, status: :damaged)
      expect(inventory.damaged?).to be true
    end

    it 'defaults to available' do
      inventory = Inventory.new
      expect(inventory.status).to eq('available')
    end
  end

  describe '#available_quantity' do
    it 'calculates available quantity' do
      inventory = build(:inventory, quantity: 100, allocated_quantity: 30)
      expect(inventory.available_quantity).to eq(70)
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:item) }
    it { is_expected.to belong_to(:location) }
  end

  describe 'optimistic locking' do
    it 'uses lock_version column' do
      expect(Inventory.locking_column).to eq('lock_version')
    end
  end
end
