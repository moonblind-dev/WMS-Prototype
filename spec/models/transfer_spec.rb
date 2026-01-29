require 'rails_helper'

RSpec.describe Transfer, type: :model do
  describe 'validations' do
    subject { build(:transfer) }

    it { is_expected.to validate_presence_of(:quantity) }
    it { is_expected.to validate_numericality_of(:quantity).is_greater_than(0) }

    it 'auto-generates transfer_number' do
      transfer = build(:transfer, transfer_number: nil)
      transfer.valid?
      expect(transfer.transfer_number).to be_present
    end

    it 'validates uniqueness of transfer_number' do
      item = create(:item)
      from_location = create(:location)
      inventory = create(:inventory, item: item, location: from_location, quantity: 100, allocated_quantity: 0)
      existing = create(:transfer, item: item, from_location: from_location, quantity: 10)
      duplicate = build(:transfer, item: item, from_location: from_location, quantity: 10, transfer_number: existing.transfer_number)
      expect(duplicate).not_to be_valid
    end

    it 'auto-sets requested_at' do
      transfer = build(:transfer, requested_at: nil)
      transfer.valid?
      expect(transfer.requested_at).to be_present
    end
  end

  describe 'status enum' do
    it 'defines pending status' do
      transfer = build(:transfer, status: :pending)
      expect(transfer.pending?).to be true
    end

    it 'defines in_progress status' do
      transfer = build(:transfer, status: :in_progress)
      expect(transfer.in_progress?).to be true
    end

    it 'defines completed status' do
      transfer = build(:transfer, status: :completed)
      expect(transfer.completed?).to be true
    end

    it 'defines cancelled status' do
      transfer = build(:transfer, status: :cancelled)
      expect(transfer.cancelled?).to be true
    end

    it 'defaults to pending' do
      transfer = Transfer.new
      expect(transfer.status).to eq('pending')
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:item) }
    it { is_expected.to belong_to(:from_location).class_name('Location') }
    it { is_expected.to belong_to(:to_location).class_name('Location') }
    it { is_expected.to belong_to(:requested_by).class_name('User').optional }
    it { is_expected.to belong_to(:completed_by).class_name('User').optional }
  end
end
