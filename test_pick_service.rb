# 피킹 전 상태 확인
puts "=== Before Picking ==="
outbound = Outbound.find(5)
line = OutboundLine.find(10)

puts "Outbound ##{outbound.id}:"
puts "  Status: #{outbound.status}"
puts "  Number: #{outbound.outbound_number}"
puts

puts "OutboundLine ##{line.id}:"
puts "  Item: #{line.item.name} (ID: #{line.item_id})"
puts "  Location: #{line.location.location_code} (ID: #{line.location_id})"
puts "  Ordered Qty: #{line.ordered_quantity}"
puts "  Picked Qty: #{line.picked_quantity || 0}"
puts

# 피킹 실행
puts "=== Executing Pick ==="
pick_params = {
  line_id: 10,
  location_id: 970,
  item_id: 40,
  quantity: 1
}

puts "Pick params: #{pick_params.inspect}"
puts

result = OutboundService.pick(outbound, pick_params)

if result[:success]
  puts "✓ Pick SUCCESS!"
  puts
else
  puts "✗ Pick FAILED!"
  puts "Error: #{result[:error]}"
  puts
  exit 1
end

# 피킹 후 상태 확인
puts "=== After Picking ==="
outbound.reload
line.reload

puts "Outbound ##{outbound.id}:"
puts "  Status: #{outbound.status}"
puts

puts "OutboundLine ##{line.id}:"
puts "  Ordered Qty: #{line.ordered_quantity}"
puts "  Picked Qty: #{line.picked_quantity}"
puts

# 진행률 확인
total_ordered = outbound.outbound_lines.sum(:ordered_quantity)
total_picked = outbound.outbound_lines.sum(:picked_quantity)
progress = (total_picked.to_f / total_ordered * 100).round(1)

puts "Progress: #{total_picked}/#{total_ordered} (#{progress}%)"
puts

# 완료 여부 확인
if line.picked_quantity >= line.ordered_quantity
  puts "✓ Line is COMPLETE!"
else
  puts "  Line needs #{line.ordered_quantity - line.picked_quantity} more to pick"
end
