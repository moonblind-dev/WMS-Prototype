class Inbound < ApplicationRecord
  # 입고 상태 enum
  enum :status, {
    scheduled: 'scheduled',
    arrived: 'arrived',
    receiving: 'receiving',
    completed: 'completed',
    cancelled: 'cancelled'
  }, default: :scheduled

  # Associations
  belongs_to :partner
  belongs_to :created_by, class_name: 'User', optional: true
  belongs_to :updated_by, class_name: 'User', optional: true
  has_many :inbound_lines, dependent: :destroy

  # Validations
  validates :inbound_number, presence: true, uniqueness: true
  validates :expected_date, presence: true

  # Scopes
  scope :pending, -> { where(status: [:scheduled, :arrived, :receiving]) }
  scope :by_status, ->(status) { where(status: status) }
  scope :by_date_range, ->(from, to) { where(expected_date: from..to) }

  # PaperTrail 감사 추적
  has_paper_trail

  # Ransack 검색 허용 속성
  def self.ransackable_attributes(auth_object = nil)
    %w[id inbound_number partner_id status expected_date received_date created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[partner inbound_lines]
  end

  # 입고 번호 자동 생성
  before_validation :generate_inbound_number, on: :create

  private

  def generate_inbound_number
    return if inbound_number.present?

    date_prefix = Time.current.strftime('%Y%m%d')
    last_inbound = Inbound.where('inbound_number LIKE ?', "IN#{date_prefix}%").order(:inbound_number).last
    sequence = last_inbound ? last_inbound.inbound_number[-4..].to_i + 1 : 1
    self.inbound_number = "IN#{date_prefix}#{sequence.to_s.rjust(4, '0')}"
  end
end
