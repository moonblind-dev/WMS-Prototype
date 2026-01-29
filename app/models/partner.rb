class Partner < ApplicationRecord
  # 거래처 타입 enum
  enum :partner_type, {
    supplier: 'supplier',
    customer: 'customer',
    both: 'both'
  }

  # Validations
  validates :partner_code, presence: true, uniqueness: true
  validates :name, presence: true
  validates :partner_type, presence: true

  # Associations
  has_many :inbounds, dependent: :restrict_with_error
  has_many :outbounds, dependent: :restrict_with_error

  # Scopes
  scope :active, -> { where(active: true) }
  scope :suppliers, -> { where(partner_type: [:supplier, :both]) }
  scope :customers, -> { where(partner_type: [:customer, :both]) }

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["active", "address", "business_number", "contact_email", "contact_name",
     "contact_phone", "created_at", "id", "name", "notes", "partner_code",
     "partner_type", "postal_code", "shipping_method", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["inbounds", "outbounds"]
  end
end
