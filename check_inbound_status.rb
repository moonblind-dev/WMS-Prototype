inbound = Inbound.find(14)
puts "Inbound Number: #{inbound.inbound_number}"
puts "Status: #{inbound.status}"
puts "\n=== Inbound Lines ==="
inbound.inbound_lines.each do |line|
  puts "Line #{line.line_number}: #{line.item.name} | Status: #{line.status} | Received: #{line.received_quantity} | Location: #{line.location&.location_code || 'None'}"
end
