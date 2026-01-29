# 입고 테스트 데이터 생성

# 공급업체 확인 또는 생성
supplier = Partner.find_or_create_by!(partner_code: 'SUP000001') do |p|
  p.name = '테스트 공급업체'
  p.partner_type = :supplier
  p.contact_name = '홍길동'
  p.contact_phone = '02-1234-5678'
  p.contact_email = 'supplier@test.com'
  p.active = true
end

puts "✓ Supplier: #{supplier.name} (ID: #{supplier.id})"

# 품목 확인 (기존 품목 사용)
item = Item.find(40)
puts "✓ Item: #{item.name} (ID: #{item.id}, Code: #{item.item_code}, Barcode: #{item.barcode})"

# 사용자 확인
user = User.find(16)
puts "✓ User: #{user.name} (ID: #{user.id})"
puts

# 입고 예정 생성
puts "=== Creating Inbound ==="
inbound_params = {
  partner_id: supplier.id,
  expected_date: Date.current,
  notes: '테스트 입고',
  lines: [
    {
      item_id: item.id,
      expected_quantity: 10,
      lot_number: 'LOT20260126001'
    }
  ]
}

result = InboundService.create_inbound(inbound_params, user)

if result[:success]
  inbound = result[:inbound]
  puts "✓ Inbound created successfully!"
  puts "  ID: #{inbound.id}"
  puts "  Number: #{inbound.inbound_number}"
  puts "  Status: #{inbound.status}"
  puts "  Expected Date: #{inbound.expected_date}"
  puts

  puts "Lines:"
  inbound.inbound_lines.each do |line|
    puts "  Line #{line.line_number}:"
    puts "    Item: #{line.item.name}"
    puts "    Expected Qty: #{line.expected_quantity}"
    puts "    Lot Number: #{line.lot_number}"
    puts "    Status: #{line.status}"
  end
  puts

  puts "=== Test Data Summary ==="
  puts "Inbound ID: #{inbound.id}"
  puts "Inbound Number: #{inbound.inbound_number}"
  puts "Item ID: #{item.id}"
  puts "Item Code: #{item.item_code}"
  puts "Item Barcode: #{item.barcode}"
  puts "Item Name: #{item.name}"
  puts
  puts "✓ Ready for receiving test!"
  puts "  URL: http://localhost:3000/inbounds/#{inbound.id}/receiving"
else
  puts "✗ Failed to create inbound"
  puts "Errors: #{result[:errors].join(', ')}"
  exit 1
end
