# Inbound API 응답 시뮬레이션

inbound = Inbound.find(14)

# serialize_inbound 메서드 시뮬레이션
response = {
  id: inbound.id,
  inbound_number: inbound.inbound_number,
  status: inbound.status,
  expected_date: inbound.expected_date,
  received_date: inbound.received_date,
  total_lines: inbound.inbound_lines.count,
  total_quantity: inbound.inbound_lines.sum(:expected_quantity),
  received_quantity: inbound.inbound_lines.sum(:received_quantity),
  partner: inbound.partner ? {
    id: inbound.partner.id,
    partner_code: inbound.partner.partner_code,
    name: inbound.partner.name,
    partner_type: inbound.partner.partner_type
  } : nil,
  notes: inbound.notes,
  created_at: inbound.created_at,
  updated_at: inbound.updated_at
}

puts "=== Inbound API Response (without lines) ==="
puts JSON.pretty_generate(response)
