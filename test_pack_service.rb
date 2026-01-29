# 포장 전 상태 확인
puts "=== Before Packing ==="
outbound = Outbound.find(5)

puts "Outbound ##{outbound.id}:"
puts "  Status: #{outbound.status}"
puts "  Number: #{outbound.outbound_number}"
puts "  Carrier: #{outbound.carrier || '(empty)'}"
puts "  Tracking Number: #{outbound.tracking_number || '(empty)'}"
puts "  Notes: #{outbound.notes || '(empty)'}"
puts

# 피킹 완료 확인
total_ordered = outbound.outbound_lines.sum(:ordered_quantity)
total_picked = outbound.outbound_lines.sum(:picked_quantity)
puts "Picking Status: #{total_picked}/#{total_ordered}"
puts

# 포장 실행
puts "=== Executing Pack ==="
pack_params = {
  box_count: 1,
  total_weight: 0.5,
  tracking_number: 'TRACK123456789',
  carrier: 'CJ대한통운',
  packing_notes: '깨지기 쉬운 물품, 취급주의'
}

puts "Pack params: #{pack_params.inspect}"
puts

result = OutboundService.pack(outbound, pack_params)

if result[:success]
  puts "✓ Pack SUCCESS!"
  puts
else
  puts "✗ Pack FAILED!"
  puts "Error: #{result[:error]}"
  puts
  exit 1
end

# 포장 후 상태 확인
puts "=== After Packing ==="
outbound.reload

puts "Outbound ##{outbound.id}:"
puts "  Status: #{outbound.status}"
puts "  Carrier: #{outbound.carrier}"
puts "  Tracking Number: #{outbound.tracking_number}"
puts "  Notes:"
outbound.notes.split("\n").each do |line|
  puts "    #{line}"
end
puts

# 상태 변경 확인
if outbound.status == 'packed'
  puts "✓ Status changed to PACKED!"
  puts "✓ Ready for shipping!"
else
  puts "✗ Status is still: #{outbound.status}"
end
