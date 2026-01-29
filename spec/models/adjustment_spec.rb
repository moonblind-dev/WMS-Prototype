require 'rails_helper'

RSpec.describe Adjustment, type: :model do
  describe 'validations' do
    subject { build(:adjustment) }

    it { is_expected.to validate_presence_of(:before_quantity) }
    it { is_expected.to validate_presence_of(:adjustment_quantity) }
    it { is_expected.to validate_presence_of(:after_quantity) }
    it { is_expected.to validate_presence_of(:reason_code) }

    it 'auto-generates adjustment_number' do
      adjustment = build(:adjustment, adjustment_number: nil)
      adjustment.valid?
      expect(adjustment.adjustment_number).to be_present
    end

    it 'validates uniqueness of adjustment_number' do
      existing = create(:adjustment)
      duplicate = build(:adjustment, adjustment_number: existing.adjustment_number)
      expect(duplicate).not_to be_valid
    end
  end

  describe 'reason_code enum' do
    it 'defines physical_count reason' do
      adjustment = build(:adjustment, reason_code: :physical_count)
      expect(adjustment.physical_count?).to be true
    end

    it 'defines damage reason' do
      adjustment = build(:adjustment, reason_code: :damage)
      expect(adjustment.damage?).to be true
    end

    it 'defines theft reason' do
      adjustment = build(:adjustment, reason_code: :theft)
      expect(adjustment.theft?).to be true
    end

    it 'defines expiry reason' do
      adjustment = build(:adjustment, reason_code: :expiry)
      expect(adjustment.expiry?).to be true
    end

    it 'defines system_error reason' do
      adjustment = build(:adjustment, reason_code: :system_error)
      expect(adjustment.system_error?).to be true
    end

    it 'defines other reason' do
      adjustment = build(:adjustment, reason_code: :other)
      expect(adjustment.other?).to be true
    end
  end

  describe 'status enum' do
    it 'defines pending status' do
      adjustment = build(:adjustment, status: :pending)
      expect(adjustment.pending?).to be true
    end

    it 'defines approved status' do
      adjustment = build(:adjustment, status: :approved)
      expect(adjustment.approved?).to be true
    end

    it 'defines rejected status' do
      adjustment = build(:adjustment, status: :rejected)
      expect(adjustment.rejected?).to be true
    end

    it 'defines completed status' do
      adjustment = build(:adjustment, status: :completed)
      expect(adjustment.completed?).to be true
    end

    it 'defaults to pending' do
      adjustment = Adjustment.new
      expect(adjustment.status).to eq('pending')
    end
  end

  describe 'requires_approval logic' do
    it 'sets requires_approval true when total_value >= 1,000,000' do
      adjustment = build(:adjustment, unit_price: 10000, adjustment_quantity: 100)
      adjustment.calculate_total_value
      expect(adjustment.requires_approval).to be true
    end

    it 'sets requires_approval false when total_value < 1,000,000' do
      adjustment = build(:adjustment, unit_price: 1000, adjustment_quantity: 10)
      adjustment.calculate_total_value
      expect(adjustment.requires_approval).to be false
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:item) }
    it { is_expected.to belong_to(:location) }
    it { is_expected.to belong_to(:requested_by).class_name('User') }
    it { is_expected.to belong_to(:approved_by).class_name('User').optional }
  end
end
