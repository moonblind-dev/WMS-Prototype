class Transfer < ApplicationRecord
  # 이동 상태 enum
  enum :status, {
    pending: 'pending',
    in_progress: 'in_progress',
    completed: 'completed',
    cancelled: 'cancelled'
  }, default: :pending

  # Associations
  belongs_to :item
  belongs_to :from_location, class_name: 'Location'
  belongs_to :to_location, class_name: 'Location'
  belongs_to :requested_by, class_name: 'User', optional: true
  belongs_to :completed_by, class_name: 'User', optional: true

  # Validations
  validates :transfer_number, presence: true, uniqueness: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :requested_at, presence: true

  # Scopes
  scope :pending, -> { where(status: [:pending, :in_progress]) }
  scope :by_status, ->(status) { where(status: status) }

  # PaperTrail 감사 추적
  has_paper_trail

  # 이동 번호 자동 생성
  before_validation :generate_transfer_number, on: :create
  before_validation :set_requested_at, on: :create

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["completed_at", "completed_by_id", "created_at", "from_location_id",
     "id", "item_id", "quantity", "reason", "requested_at",
     "requested_by_id", "status", "to_location_id", "transfer_number", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["completed_by", "from_location", "item", "requested_by", "to_location"]
  end

  private

  def generate_transfer_number
    return if transfer_number.present?

    date_prefix = Time.current.strftime('%Y%m%d')
    last_transfer = Transfer.where('transfer_number LIKE ?', "TR#{date_prefix}%").order(:transfer_number).last
    sequence = last_transfer ? last_transfer.transfer_number[-4..].to_i + 1 : 1
    self.transfer_number = "TR#{date_prefix}#{sequence.to_s.rjust(4, '0')}"
  end

  def set_requested_at
    self.requested_at ||= Time.current
  end
end
