require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:role) }
  end

  describe 'role enum' do
    it 'defines admin role' do
      user = build(:user, role: :admin)
      expect(user.admin?).to be true
    end

    it 'defines manager role' do
      user = build(:user, role: :manager)
      expect(user.manager?).to be true
    end

    it 'defines receiver role' do
      user = build(:user, role: :receiver)
      expect(user.receiver?).to be true
    end

    it 'defines picker role' do
      user = build(:user, role: :picker)
      expect(user.picker?).to be true
    end

    it 'defines packer role' do
      user = build(:user, role: :packer)
      expect(user.packer?).to be true
    end
  end

  describe 'active status' do
    it 'defaults to active' do
      user = create(:user)
      expect(user.active).to be true
    end

    it 'can be deactivated' do
      user = create(:user, active: false)
      expect(user.active).to be false
    end
  end

  describe 'Devise modules' do
    it 'authenticates with valid password' do
      user = create(:user, password: 'password123')
      expect(user.valid_password?('password123')).to be true
    end

    it 'rejects invalid password' do
      user = create(:user, password: 'password123')
      expect(user.valid_password?('wrongpassword')).to be false
    end
  end
end
