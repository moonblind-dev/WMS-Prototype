puts "=== Available Locations ==="
Location.limit(10).each do |loc|
  puts "ID: #{loc.id} | Code: #{loc.location_code} | Zone: #{loc.zone} | Barcode: #{loc.barcode || 'None'}"
end
