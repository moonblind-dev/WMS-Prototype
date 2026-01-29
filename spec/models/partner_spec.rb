require 'rails_helper'

RSpec.describe Partner, type: :model do
  describe 'validations' do
    subject { build(:partner) }

    it { is_expected.to validate_presence_of(:partner_code) }
    it { is_expected.to validate_uniqueness_of(:partner_code) }
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:partner_type) }
  end

  describe 'partner_type enum' do
    it 'defines supplier type' do
      partner = build(:partner, partner_type: :supplier)
      expect(partner.supplier?).to be true
    end

    it 'defines customer type' do
      partner = build(:partner, partner_type: :customer)
      expect(partner.customer?).to be true
    end

    it 'defines both type' do
      partner = build(:partner, partner_type: :both)
      expect(partner.both?).to be true
    end
  end

  describe 'scopes' do
    let!(:active_partner) { create(:partner, active: true) }
    let!(:inactive_partner) { create(:partner, active: false) }

    it 'returns only active partners' do
      expect(Partner.active).to include(active_partner)
      expect(Partner.active).not_to include(inactive_partner)
    end

    describe '.suppliers' do
      let!(:supplier) { create(:partner, :supplier) }
      let!(:customer) { create(:partner, :customer) }

      it 'returns only suppliers' do
        expect(Partner.suppliers).to include(supplier)
        expect(Partner.suppliers).not_to include(customer)
      end
    end

    describe '.customers' do
      let!(:supplier) { create(:partner, :supplier) }
      let!(:customer) { create(:partner, :customer) }

      it 'returns only customers' do
        expect(Partner.customers).to include(customer)
        expect(Partner.customers).not_to include(supplier)
      end
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:inbounds) }
    it { is_expected.to have_many(:outbounds) }
  end
end
