class ReturnSerializer < ActiveModel::Serializer
  attributes :id,
             :return_number,
             :partner_id,
             :partner_name,
             :original_outbound_id,
             :original_outbound_number,
             :return_date,
             :status,
             :return_reason,
             :notes,
             :received_by_id,
             :received_by_name,
             :inspected_by_id,
             :inspected_by_name,
             :received_at,
             :inspected_at,
             :completed_at,
             :created_at,
             :updated_at,
             :total_lines,
             :total_expected_quantity,
             :total_received_quantity

  has_many :return_lines

  def partner_name
    object.partner&.name
  end

  def original_outbound_number
    object.original_outbound&.outbound_number
  end

  def received_by_name
    object.received_by&.name
  end

  def inspected_by_name
    object.inspected_by&.name
  end

  def total_lines
    object.return_lines.size
  end

  def total_expected_quantity
    object.return_lines.sum(:expected_quantity)
  end

  def total_received_quantity
    object.return_lines.sum(:received_quantity)
  end
end
