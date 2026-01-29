class Item < ApplicationRecord
  # 로케이션 타입 enum
  enum :location_type, {
    general: 'general',
    fast_mover: 'fast_mover',
    bulk: 'bulk'
  }

  # Validations
  validates :item_code, presence: true, uniqueness: true
  validates :name, presence: true
  validates :unit, presence: true

  # Associations
  has_many :inventories, dependent: :restrict_with_error
  has_many :inbound_lines, dependent: :restrict_with_error
  has_many :outbound_lines, dependent: :restrict_with_error
  has_many :transfers, dependent: :restrict_with_error
  has_many :adjustments, dependent: :restrict_with_error

  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_brand, ->(brand) { where(brand: brand) }

  # Ransack 검색 허용 속성
  def self.ransackable_attributes(auth_object = nil)
    %w[id item_code barcode name unit category brand safety_stock location_type active created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[inventories inbound_lines outbound_lines]
  end
end
