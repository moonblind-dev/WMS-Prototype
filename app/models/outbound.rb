class Outbound < ApplicationRecord
  # 출고 상태 enum
  enum :status, {
    received: 'received',
    allocated: 'allocated',
    picking: 'picking',
    picked: 'picked',
    packing: 'packing',
    packed: 'packed',
    shipped: 'shipped',
    cancelled: 'cancelled'
  }, default: :received

  # Associations
  belongs_to :partner
  belongs_to :created_by, class_name: 'User', optional: true
  belongs_to :updated_by, class_name: 'User', optional: true
  has_many :outbound_lines, dependent: :destroy

  accepts_nested_attributes_for :outbound_lines, allow_destroy: true

  # Validations
  validates :outbound_number, presence: true, uniqueness: true
  validates :expected_date, presence: true
  validates :priority, presence: true

  # Scopes
  scope :pending, -> { where(status: [:received, :allocated, :picking, :picked, :packing, :packed]) }
  scope :by_status, ->(status) { where(status: status) }
  scope :by_priority, -> { order(priority: :asc) }
  scope :by_date_range, ->(from, to) { where(expected_date: from..to) }

  # PaperTrail 감사 추적
  has_paper_trail

  # 출고 번호 자동 생성
  before_validation :generate_outbound_number, on: :create

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["carrier", "created_at", "created_by_id", "expected_date", "id",
     "notes", "order_number", "outbound_number", "partner_id",
     "picked_quantity", "priority", "shipped_date", "shipping_address",
     "status", "total_lines", "total_quantity", "tracking_number",
     "updated_at", "updated_by_id"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["created_by", "outbound_lines", "partner", "updated_by"]
  end

  private

  def generate_outbound_number
    return if outbound_number.present?

    date_prefix = Time.current.strftime('%Y%m%d')
    last_outbound = Outbound.where('outbound_number LIKE ?', "OUT#{date_prefix}%").order(:outbound_number).last
    sequence = last_outbound ? last_outbound.outbound_number[-4..].to_i + 1 : 1
    self.outbound_number = "OUT#{date_prefix}#{sequence.to_s.rjust(4, '0')}"
  end
end
