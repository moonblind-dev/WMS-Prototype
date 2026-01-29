class Location < ApplicationRecord
  # 로케이션 타입 enum
  enum :location_type, {
    general: 'general',
    fast_mover: 'fast_mover',
    bulk: 'bulk',
    defect: 'defect',
    inspection: 'inspection'
  }, default: :general

  # Validations
  validates :location_code, presence: true, uniqueness: true
  validates :barcode, presence: true, uniqueness: true
  validates :zone, presence: true

  # Associations
  has_many :inventories, dependent: :restrict_with_error

  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_zone, ->(zone) { where(zone: zone) }
  scope :by_type, ->(type) { where(location_type: type) }

  # 로케이션 코드 생성 헬퍼
  def full_code
    [zone, aisle, rack, level, bin].compact.join('-')
  end

  # Ransack 검색 허용 속성
  def self.ransackable_attributes(auth_object = nil)
    %w[id location_code barcode zone aisle rack level bin location_type active created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[inventories]
  end
end
