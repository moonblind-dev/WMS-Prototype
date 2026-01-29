class CycleCount < ApplicationRecord
  # 실사 상태 enum
  enum :status, {
    scheduled: 'scheduled',
    in_progress: 'in_progress',
    completed: 'completed',
    cancelled: 'cancelled'
  }, default: :scheduled

  # Associations
  belongs_to :location, optional: true
  belongs_to :counted_by, class_name: 'User', optional: true
  has_many :cycle_count_lines, dependent: :destroy
  has_many :inventories, through: :cycle_count_lines

  # Validations
  validates :count_number, presence: true, uniqueness: true
  validates :count_date, presence: true

  # Scopes
  scope :by_status, ->(status) { where(status: status) }
  scope :by_date, ->(date) { where(count_date: date) }

  # PaperTrail 감사 추적
  has_paper_trail

  # 실사 번호 자동 생성
  before_validation :generate_count_number, on: :create

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["completed_at", "count_date", "count_number", "counted_by_id",
     "created_at", "id", "location_id", "notes", "status", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["counted_by", "cycle_count_lines", "inventories", "location"]
  end

  private

  def generate_count_number
    return if count_number.present?

    date_prefix = Time.current.strftime('%Y%m%d')
    last_count = CycleCount.where('count_number LIKE ?', "CC#{date_prefix}%").order(:count_number).last
    sequence = last_count ? last_count.count_number[-4..].to_i + 1 : 1
    self.count_number = "CC#{date_prefix}#{sequence.to_s.rjust(4, '0')}"
  end
end
