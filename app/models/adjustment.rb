class Adjustment < ApplicationRecord
  # 조정 사유 enum
  enum :reason_code, {
    physical_count: 'physical_count',
    damage: 'damage',
    theft: 'theft',
    expiry: 'expiry',
    system_error: 'system_error',
    other: 'other'
  }

  # 조정 상태 enum
  enum :status, {
    pending: 'pending',
    approved: 'approved',
    rejected: 'rejected',
    completed: 'completed'
  }, default: :pending

  # Associations
  belongs_to :item
  belongs_to :location
  belongs_to :requested_by, class_name: 'User'
  belongs_to :approved_by, class_name: 'User', optional: true

  # Validations
  validates :adjustment_number, presence: true, uniqueness: true
  validates :before_quantity, presence: true
  validates :adjustment_quantity, presence: true
  validates :after_quantity, presence: true
  validates :reason_code, presence: true

  # Callbacks
  before_validation :generate_adjustment_number, on: :create
  before_save :calculate_total_value

  # Scopes
  scope :pending_approval, -> { where(status: :pending, requires_approval: true) }
  scope :by_status, ->(status) { where(status: status) }

  # PaperTrail 감사 추적
  has_paper_trail

  # 조정 금액 계산 및 승인 필요 여부 설정
  def calculate_total_value
    if unit_price.present? && adjustment_quantity.present?
      self.total_value = unit_price * adjustment_quantity.abs
      self.requires_approval = total_value >= 1_000_000
    end
  end

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["adjustment_number", "adjustment_quantity", "after_quantity",
     "approved_at", "approved_by_id", "before_quantity", "created_at",
     "id", "item_id", "location_id", "notes", "reason_code",
     "reason_description", "requested_by_id", "requires_approval",
     "status", "total_value", "unit_price", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["approved_by", "item", "location", "requested_by"]
  end

  private

  def generate_adjustment_number
    return if adjustment_number.present?

    date_prefix = Time.current.strftime('%Y%m%d')
    last_adjustment = Adjustment.where('adjustment_number LIKE ?', "ADJ#{date_prefix}%").order(:adjustment_number).last
    sequence = last_adjustment ? last_adjustment.adjustment_number[-4..].to_i + 1 : 1
    self.adjustment_number = "ADJ#{date_prefix}#{sequence.to_s.rjust(4, '0')}"
  end
end
