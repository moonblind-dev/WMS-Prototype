inbound = Inbound.find(14)
puts "Updating inbound line status..."

inbound.inbound_lines.each do |line|
  if line.received_quantity >= line.expected_quantity
    line.update!(status: :putaway)
    puts "Line #{line.line_number}: #{line.item.name} - Updated to putaway"
  end
end

puts "\n=== Updated Inbound Lines ==="
inbound.reload
inbound.inbound_lines.each do |line|
  puts "Line #{line.line_number}: #{line.item.name} | Status: #{line.status} | Received: #{line.received_quantity}"
end
