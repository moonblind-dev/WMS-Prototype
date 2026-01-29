class Inventory < ApplicationRecord
  # Optimistic Locking
  self.locking_column = :lock_version

  # 재고 상태 enum
  enum :status, {
    available: 'available',
    reserved: 'reserved',
    hold: 'hold',
    damaged: 'damaged'
  }, default: :available

  # Associations
  belongs_to :item
  belongs_to :location

  # Validations
  validates :quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :allocated_quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Scopes
  scope :available, -> { where(status: :available) }
  scope :by_item, ->(item_id) { where(item_id: item_id) }
  scope :by_location, ->(location_id) { where(location_id: location_id) }
  scope :with_stock, -> { where('quantity > 0') }

  # 가용재고 계산
  def available_quantity
    quantity - allocated_quantity
  end

  # PaperTrail 감사 추적
  has_paper_trail

  # Ransack 검색 허용 속성
  def self.ransackable_attributes(auth_object = nil)
    %w[id item_id location_id quantity allocated_quantity lot_number expiry_date status created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[item location]
  end
end
