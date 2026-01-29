require 'rails_helper'

RSpec.describe Location, type: :model do
  describe 'validations' do
    subject { build(:location) }

    it { is_expected.to validate_presence_of(:location_code) }
    it { is_expected.to validate_uniqueness_of(:location_code) }
    it { is_expected.to validate_presence_of(:barcode) }
    it { is_expected.to validate_uniqueness_of(:barcode) }
    it { is_expected.to validate_presence_of(:zone) }
  end

  describe 'location_type enum' do
    it 'defines general type' do
      location = build(:location, location_type: :general)
      expect(location.general?).to be true
    end

    it 'defines fast_mover type' do
      location = build(:location, location_type: :fast_mover)
      expect(location.fast_mover?).to be true
    end

    it 'defines bulk type' do
      location = build(:location, location_type: :bulk)
      expect(location.bulk?).to be true
    end

    it 'defines defect type' do
      location = build(:location, location_type: :defect)
      expect(location.defect?).to be true
    end

    it 'defines inspection type' do
      location = build(:location, location_type: :inspection)
      expect(location.inspection?).to be true
    end

    it 'defaults to general' do
      location = Location.new
      expect(location.location_type).to eq('general')
    end
  end

  describe 'scopes' do
    let!(:active_location) { create(:location, active: true) }
    let!(:inactive_location) { create(:location, active: false) }

    it 'returns only active locations' do
      expect(Location.active).to include(active_location)
      expect(Location.active).not_to include(inactive_location)
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:inventories) }
  end
end
