class CycleCountLine < ApplicationRecord
  # 실사 라인 상태 enum
  enum :status, {
    pending: 'pending',
    counted: 'counted',
    adjusted: 'adjusted'
  }, default: :pending

  # Associations
  belongs_to :cycle_count
  belongs_to :inventory

  # Validations
  validates :expected_quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :counted_quantity, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Callbacks
  before_save :calculate_difference

  # Scopes
  scope :pending, -> { where(status: :pending) }
  scope :counted, -> { where(status: :counted) }
  scope :with_difference, -> { where.not(difference: 0) }

  # Ransack 검색 가능 속성
  def self.ransackable_attributes(auth_object = nil)
    ["counted_quantity", "created_at", "cycle_count_id", "difference",
     "expected_quantity", "id", "inventory_id", "notes", "status", "updated_at"]
  end

  def self.ransackable_associations(auth_object = nil)
    ["cycle_count", "inventory"]
  end

  private

  def calculate_difference
    if counted_quantity.present?
      self.difference = counted_quantity - expected_quantity
    end
  end
end
