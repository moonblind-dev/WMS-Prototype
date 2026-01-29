class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable

  # Role enum for RBAC
  enum :role, {
    admin: 'admin',
    manager: 'manager',
    receiver: 'receiver',
    picker: 'picker',
    packer: 'packer'
  }, default: :picker

  # Validations
  validates :name, presence: true
  validates :role, presence: true

  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_role, ->(role) { where(role: role) }

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["active", "created_at", "email", "id", "name", "role", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    []
  end
end
