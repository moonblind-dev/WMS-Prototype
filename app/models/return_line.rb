class ReturnLine < ApplicationRecord
  # Associations
  belongs_to :return
  belongs_to :item

  # Validations
  validates :expected_quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :received_quantity, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :condition, presence: true, inclusion: { in: %w[pending good damaged defective] }
  validates :disposition, inclusion: { in: %w[restock scrap return_to_vendor] }, allow_blank: true
  validates :lot_number, length: { maximum: 50 }, allow_blank: true

  # Enums
  enum :condition, {
    pending: 'pending',
    good: 'good',
    damaged: 'damaged',
    defective: 'defective'
  }, prefix: true

  enum :disposition, {
    restock: 'restock',
    scrap: 'scrap',
    return_to_vendor: 'return_to_vendor'
  }, prefix: true, allow_nil: true

  # Callbacks
  before_save :set_default_disposition

  # Paper Trail
  has_paper_trail

  # Instance Methods
  def receive(quantity, condition_value)
    self.received_quantity = quantity
    self.condition = condition_value
    save
  end

  def inspect_item(disposition_value, notes_text = nil)
    self.disposition = disposition_value
    self.notes = notes_text if notes_text.present?
    save
  end

  def difference
    return 0 if received_quantity.nil?
    received_quantity - expected_quantity
  end

  private

  def set_default_disposition
    return if disposition.present? || condition_pending?

    # Auto-set disposition based on condition
    case condition
    when 'good'
      self.disposition = 'restock'
    when 'damaged', 'defective'
      self.disposition = 'scrap'
    end
  end
end
