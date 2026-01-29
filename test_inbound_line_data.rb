# InboundLine 14의 데이터 구조 확인

line = InboundLine.joins(:inbound).where(inbounds: {id: 14}).first

if line
  puts "=== InboundLine Data ==="
  puts "Line ID: #{line.id}"
  puts "Line ID type: #{line.id.class}"
  puts "Item ID: #{line.item_id}"
  puts "Item ID type: #{line.item_id.class}"
  puts "Item: #{line.item.name}"
  puts

  # Inbound 상세 API 응답 시뮬레이션
  inbound = line.inbound
  serialized_line = {
    id: line.id,
    line_number: line.line_number,
    status: line.status,
    expected_quantity: line.expected_quantity,
    received_quantity: line.received_quantity,
    defect_quantity: line.defect_quantity,
    lot_number: line.lot_number,
    expiry_date: line.expiry_date,
    item: line.item ? {
      id: line.item.id,
      item_code: line.item.item_code,
      name: line.item.name,
      unit: line.item.unit
    } : nil,
    location: nil
  }

  puts "=== Serialized Line (as JSON) ==="
  puts JSON.pretty_generate(serialized_line)
  puts

  # Item 검색 API 응답 시뮬레이션
  items = Item.where('barcode = ? OR item_code = ?', '8801234560009', '8801234560009')

  if items.any?
    item = items.first
    serialized_item = {
      id: item.id,
      item_code: item.item_code,
      barcode: item.barcode,
      name: item.name,
      unit: item.unit
    }

    puts "=== Items API Response ==="
    puts JSON.pretty_generate({
      data: [serialized_item],
      meta: {
        current_page: 1,
        total_pages: 1,
        total_count: 1,
        per_page: 20
      }
    })
    puts

    # ID 비교 테스트
    puts "=== ID Comparison Test ==="
    puts "Line item_id: #{line.item_id} (type: #{line.item_id.class})"
    puts "Found item id: #{item.id} (type: #{item.id.class})"
    puts "Direct comparison (===): #{item.id === line.item_id}"
    puts "Number comparison: #{item.id.to_i === line.item_id.to_i}"
    puts "Number() comparison would be: Number(#{item.id}) === Number(#{line.item_id})"
  else
    puts "ERROR: Item not found!"
  end
else
  puts "ERROR: InboundLine not found!"
end
