require 'rails_helper'

RSpec.describe Item, type: :model do
  describe 'validations' do
    subject { build(:item) }

    it { is_expected.to validate_presence_of(:item_code) }
    it { is_expected.to validate_uniqueness_of(:item_code) }
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:unit) }
  end

  describe 'location_type enum' do
    it 'defines general type' do
      item = build(:item, location_type: :general)
      expect(item.general?).to be true
    end

    it 'defines fast_mover type' do
      item = build(:item, location_type: :fast_mover)
      expect(item.fast_mover?).to be true
    end

    it 'defines bulk type' do
      item = build(:item, location_type: :bulk)
      expect(item.bulk?).to be true
    end
  end

  describe 'scopes' do
    let!(:active_item) { create(:item, active: true) }
    let!(:inactive_item) { create(:item, active: false) }

    it 'returns only active items' do
      expect(Item.active).to include(active_item)
      expect(Item.active).not_to include(inactive_item)
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:inventories) }
    it { is_expected.to have_many(:inbound_lines) }
    it { is_expected.to have_many(:outbound_lines) }
    it { is_expected.to have_many(:transfers) }
    it { is_expected.to have_many(:adjustments) }
  end
end
