# 출하 전 상태 확인
puts "=== Before Shipping ==="
outbound = Outbound.find(5)
inventory = Inventory.find_by(item_id: 40, location_id: 970)

puts "Outbound ##{outbound.id}:"
puts "  Status: #{outbound.status}"
puts "  Number: #{outbound.outbound_number}"
puts "  Carrier: #{outbound.carrier}"
puts "  Tracking Number: #{outbound.tracking_number}"
puts "  Shipped Date: #{outbound.shipped_date || '(not shipped)'}"
puts

puts "Inventory (Item #40, Location #970):"
puts "  Quantity: #{inventory.quantity}"
puts "  Allocated: #{inventory.allocated_quantity}"
puts "  Available: #{inventory.quantity - inventory.allocated_quantity}"
puts

# 출고 라인 확인
line = outbound.outbound_lines.first
puts "OutboundLine ##{line.id}:"
puts "  Picked Quantity: #{line.picked_quantity}"
puts

# 출하 실행
puts "=== Executing Ship ==="
ship_params = {
  carrier: 'CJ대한통운',
  tracking_number: 'TRACK123456789'
}

puts "Ship params: #{ship_params.inspect}"
puts

result = OutboundService.ship(outbound, ship_params)

if result[:success]
  puts "✓ Ship SUCCESS!"
  puts
else
  puts "✗ Ship FAILED!"
  puts "Error: #{result[:error]}"
  puts
  exit 1
end

# 출하 후 상태 확인
puts "=== After Shipping ==="
outbound.reload
inventory.reload

puts "Outbound ##{outbound.id}:"
puts "  Status: #{outbound.status}"
puts "  Shipped Date: #{outbound.shipped_date}"
puts

puts "Inventory (Item #40, Location #970):"
puts "  Quantity: #{inventory.quantity} (was #{inventory.quantity + line.picked_quantity})"
puts "  Allocated: #{inventory.allocated_quantity} (was #{inventory.allocated_quantity + line.picked_quantity})"
puts "  Available: #{inventory.quantity - inventory.allocated_quantity}"
puts

# 재고 변화 확인
puts "Inventory Changes:"
puts "  - Quantity decreased by: #{line.picked_quantity}"
puts "  - Allocated decreased by: #{line.picked_quantity}"
puts

# 상태 변경 확인
if outbound.status == 'shipped'
  puts "✓ Status changed to SHIPPED!"
  puts "✓ Outbound process COMPLETE!"
else
  puts "✗ Status is still: #{outbound.status}"
end
