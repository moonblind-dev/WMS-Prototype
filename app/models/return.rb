class Return < ApplicationRecord
  # Associations
  belongs_to :partner
  belongs_to :original_outbound, class_name: 'Outbound', optional: true
  belongs_to :received_by, class_name: 'User', optional: true
  belongs_to :inspected_by, class_name: 'User', optional: true
  has_many :return_lines, dependent: :destroy

  # Validations
  validates :return_number, presence: true, uniqueness: true, length: { maximum: 30 }
  validates :return_date, presence: true
  validates :status, presence: true, inclusion: { in: %w[registered received inspected completed cancelled] }
  validates :return_reason, length: { maximum: 100 }, allow_blank: true

  # Callbacks
  before_validation :generate_return_number, on: :create

  # Enums
  enum :status, {
    registered: 'registered',
    received: 'received',
    inspected: 'inspected',
    completed: 'completed',
    cancelled: 'cancelled'
  }, prefix: true

  # Ransack
  def self.ransackable_attributes(auth_object = nil)
    %w[return_number return_date status return_reason partner_id created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[partner original_outbound received_by inspected_by return_lines]
  end

  # Paper Trail
  has_paper_trail

  # Instance Methods
  def can_receive?
    status_registered?
  end

  def can_inspect?
    status_received?
  end

  def can_complete?
    status_inspected?
  end

  def can_cancel?
    %w[registered received].include?(status)
  end

  def receive!(user)
    return false unless can_receive?

    update(
      status: 'received',
      received_by: user,
      received_at: Time.current
    )
  end

  def inspect_return!(user)
    return false unless can_inspect?

    update(
      status: 'inspected',
      inspected_by: user,
      inspected_at: Time.current
    )
  end

  def complete!
    return false unless can_complete?

    transaction do
      # Process each return line based on disposition
      return_lines.each do |line|
        next unless line.disposition.present?

        case line.disposition
        when 'restock'
          # Find or create inventory for restocking
          inventory = Inventory.find_or_initialize_by(
            item: line.item,
            lot_number: line.lot_number
          )
          inventory.quantity ||= 0
          inventory.quantity += line.received_quantity
          inventory.save!

          # Create transaction record
          InventoryTransaction.create!(
            inventory: inventory,
            transaction_type: 'return_in',
            quantity: line.received_quantity,
            reference_type: 'Return',
            reference_id: id,
            occurred_at: Time.current
          )
        when 'scrap', 'return_to_vendor'
          # Just record the transaction, don't update inventory
          InventoryTransaction.create!(
            item: line.item,
            transaction_type: 'return_scrap',
            quantity: line.received_quantity,
            reference_type: 'Return',
            reference_id: id,
            occurred_at: Time.current
          )
        end
      end

      update(
        status: 'completed',
        completed_at: Time.current
      )
    end
  end

  def cancel!
    return false unless can_cancel?

    update(status: 'cancelled')
  end

  private

  def generate_return_number
    return if return_number.present?

    date_str = (return_date || Date.current).strftime('%Y%m%d')
    last_return = Return.where('return_number LIKE ?', "RT#{date_str}%").order(:return_number).last

    if last_return
      last_seq = last_return.return_number[-4..].to_i
      new_seq = last_seq + 1
    else
      new_seq = 1
    end

    self.return_number = "RT#{date_str}#{new_seq.to_s.rjust(4, '0')}"
  end
end
