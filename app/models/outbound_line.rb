class OutboundLine < ApplicationRecord
  # 라인 상태 enum
  enum :status, {
    pending: 'pending',
    allocated: 'allocated',
    picking: 'picking',
    picked: 'picked',
    short: 'short',
    cancelled: 'cancelled'
  }, default: :pending

  # Associations
  belongs_to :outbound
  belongs_to :item
  belongs_to :location, optional: true

  # Validations
  validates :line_number, presence: true
  validates :ordered_quantity, presence: true, numericality: { greater_than: 0 }
  validates :allocated_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :picked_quantity, numericality: { greater_than_or_equal_to: 0 }

  # Scopes
  scope :pending, -> { where(status: [:pending, :allocated, :picking]) }
  scope :by_status, ->(status) { where(status: status) }
  scope :by_pick_sequence, -> { order(pick_sequence: :asc) }

  # PaperTrail 감사 추적
  has_paper_trail

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["allocated_quantity", "created_at", "id", "item_id", "line_number",
     "location_id", "lot_number", "notes", "ordered_quantity", "outbound_id",
     "pick_sequence", "picked_quantity", "status", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["item", "location", "outbound"]
  end
end
