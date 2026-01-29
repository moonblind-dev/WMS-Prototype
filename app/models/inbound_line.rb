class InboundLine < ApplicationRecord
  # 라인 상태 enum
  enum :status, {
    pending: 'pending',
    receiving: 'receiving',
    putaway: 'putaway',
    completed: 'completed',
    cancelled: 'cancelled'
  }, default: :pending

  # Associations
  belongs_to :inbound
  belongs_to :item
  belongs_to :location, optional: true

  # Validations
  validates :line_number, presence: true
  validates :expected_quantity, presence: true, numericality: { greater_than: 0 }
  validates :received_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :defect_quantity, numericality: { greater_than_or_equal_to: 0 }

  # Scopes
  scope :pending, -> { where(status: [:pending, :receiving, :putaway]) }
  scope :by_status, ->(status) { where(status: status) }

  # PaperTrail 감사 추적
  has_paper_trail

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["created_at", "defect_quantity", "expected_quantity", "id",
     "inbound_id", "item_id", "line_number", "location_id", "lot_number",
     "received_quantity", "status", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["inbound", "item", "location"]
  end
end
