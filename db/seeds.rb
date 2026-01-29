# 시드 데이터 생성
puts "Seeding database..."

# 1. 사용자 생성
puts "Creating users..."
admin = User.find_or_create_by!(email: 'admin@wms.com') do |user|
  user.name = '시스템 관리자'
  user.password = 'password123'
  user.role = :admin
  user.active = true
end

manager = User.find_or_create_by!(email: 'manager@wms.com') do |user|
  user.name = '창고 관리자'
  user.password = 'password123'
  user.role = :manager
  user.active = true
end

receiver = User.find_or_create_by!(email: 'receiver@wms.com') do |user|
  user.name = '입고 담당자'
  user.password = 'password123'
  user.role = :receiver
  user.active = true
end

picker = User.find_or_create_by!(email: 'picker@wms.com') do |user|
  user.name = '피킹 담당자'
  user.password = 'password123'
  user.role = :picker
  user.active = true
end

packer = User.find_or_create_by!(email: 'packer@wms.com') do |user|
  user.name = '포장 담당자'
  user.password = 'password123'
  user.role = :packer
  user.active = true
end

# 2. 로케이션 생성
puts "Creating locations..."

# 일반 보관 구역 (Zone A)
('01'..'05').each do |aisle|
  ('01'..'04').each do |rack|
    ('01'..'03').each do |level|
      ('01'..'04').each do |bin|
        Location.find_or_create_by!(
          location_code: "A-#{aisle}-#{rack}-#{level}-#{bin}"
        ) do |loc|
          loc.barcode = "LOCA#{aisle}#{rack}#{level}#{bin}"
          loc.zone = 'A'
          loc.aisle = aisle
          loc.rack = rack
          loc.level = level
          loc.bin = bin
          loc.location_type = :general
          loc.active = true
        end
      end
    end
  end
end

# 피킹 구역 (Zone P)
('01'..'03').each do |aisle|
  ('01'..'02').each do |rack|
    ('01'..'02').each do |level|
      ('01'..'06').each do |bin|
        Location.find_or_create_by!(
          location_code: "P-#{aisle}-#{rack}-#{level}-#{bin}"
        ) do |loc|
          loc.barcode = "LOCP#{aisle}#{rack}#{level}#{bin}"
          loc.zone = 'P'
          loc.aisle = aisle
          loc.rack = rack
          loc.level = level
          loc.bin = bin
          loc.location_type = :fast_mover
          loc.active = true
        end
      end
    end
  end
end

# 벌크 구역 (Zone B)
('01'..'02').each do |aisle|
  ('01'..'03').each do |rack|
    Location.find_or_create_by!(
      location_code: "B-#{aisle}-#{rack}-01-01"
    ) do |loc|
      loc.barcode = "LOCB#{aisle}#{rack}0101"
      loc.zone = 'B'
      loc.aisle = aisle
      loc.rack = rack
      loc.level = '01'
      loc.bin = '01'
      loc.location_type = :bulk
      loc.active = true
    end
  end
end

# 검수 구역 (Zone I)
Location.find_or_create_by!(location_code: 'I-01-01-01-01') do |loc|
  loc.barcode = 'LOCI01010101'
  loc.zone = 'I'
  loc.aisle = '01'
  loc.rack = '01'
  loc.level = '01'
  loc.bin = '01'
  loc.location_type = :inspection
  loc.active = true
end

# 불량 구역 (Zone D)
Location.find_or_create_by!(location_code: 'D-01-01-01-01') do |loc|
  loc.barcode = 'LOCD01010101'
  loc.zone = 'D'
  loc.aisle = '01'
  loc.rack = '01'
  loc.level = '01'
  loc.bin = '01'
  loc.location_type = :defect
  loc.active = true
end

# 3. 거래처 생성
puts "Creating partners..."

# 공급사
['삼성전자', 'LG전자', '현대모비스', '포스코', 'SK하이닉스'].each_with_index do |name, i|
  Partner.find_or_create_by!(partner_code: "SUP#{(i + 1).to_s.rjust(4, '0')}") do |p|
    p.name = name
    p.partner_type = :supplier
    p.contact_name = "담당자#{i + 1}"
    p.contact_phone = "02-1234-#{(1000 + i).to_s}"
    p.contact_email = "contact#{i + 1}@supplier.com"
    p.active = true
  end
end

# 고객
['쿠팡', '네이버', '카카오', '배달의민족', '마켓컬리'].each_with_index do |name, i|
  Partner.find_or_create_by!(partner_code: "CUS#{(i + 1).to_s.rjust(4, '0')}") do |p|
    p.name = name
    p.partner_type = :customer
    p.contact_name = "담당자#{i + 1}"
    p.contact_phone = "02-5678-#{(1000 + i).to_s}"
    p.contact_email = "contact#{i + 1}@customer.com"
    p.active = true
  end
end

# 4. 품목 생성
puts "Creating items..."

items_data = [
  { code: 'ITEM000001', name: '노트북 (15인치)', unit: 'EA', category: '전자제품', brand: '삼성' },
  { code: 'ITEM000002', name: '무선 마우스', unit: 'EA', category: '전자제품', brand: 'LG' },
  { code: 'ITEM000003', name: '키보드 (기계식)', unit: 'EA', category: '전자제품', brand: '로지텍' },
  { code: 'ITEM000004', name: '모니터 (27인치)', unit: 'EA', category: '전자제품', brand: '삼성' },
  { code: 'ITEM000005', name: 'USB 케이블', unit: 'EA', category: '케이블', brand: '앤커' },
  { code: 'ITEM000006', name: 'HDMI 케이블', unit: 'EA', category: '케이블', brand: '벨킨' },
  { code: 'ITEM000007', name: '외장하드 (1TB)', unit: 'EA', category: '저장장치', brand: '삼성' },
  { code: 'ITEM000008', name: 'SSD (512GB)', unit: 'EA', category: '저장장치', brand: 'SK하이닉스' },
  { code: 'ITEM000009', name: '웹캠', unit: 'EA', category: '전자제품', brand: '로지텍' },
  { code: 'ITEM000010', name: '이어폰 (무선)', unit: 'EA', category: '음향기기', brand: '삼성' }
]

items_data.each_with_index do |data, i|
  Item.find_or_create_by!(item_code: data[:code]) do |item|
    item.barcode = "880123456#{i.to_s.rjust(4, '0')}"
    item.name = data[:name]
    item.unit = data[:unit]
    item.category = data[:category]
    item.brand = data[:brand]
    item.safety_stock = 10
    item.active = true
  end
end

# 5. 샘플 재고 생성
puts "Creating sample inventories..."

items = Item.all.to_a
locations = Location.where(location_type: :general).limit(10).to_a

items.each_with_index do |item, i|
  if locations[i]
    Inventory.find_or_create_by!(item: item, location: locations[i], lot_number: nil) do |inv|
      inv.quantity = rand(50..200)
      inv.allocated_quantity = 0
      inv.status = :available
    end
  end
end

# 6. 샘플 입고 데이터 생성
puts "Creating sample inbounds..."

suppliers = Partner.where(partner_type: :supplier).to_a
inspection_location = Location.find_by(location_type: :inspection)

# 완료된 입고
3.times do |i|
  inbound = Inbound.create!(
    inbound_number: "IB-#{Date.today.strftime('%Y%m%d')}-#{(i + 1).to_s.rjust(4, '0')}",
    partner: suppliers.sample,
    expected_date: Date.today - (3 - i).days,
    received_date: Date.today - (2 - i).days,
    status: :completed,
    notes: "완료된 입고 #{i + 1}"
  )

  # 입고 라인 생성
  rand(2..4).times do |line_idx|
    item = items.sample
    quantity = rand(10..50)
    InboundLine.create!(
      inbound: inbound,
      item: item,
      line_number: line_idx + 1,
      expected_quantity: quantity,
      received_quantity: quantity,
      location: locations.sample,
      status: :completed
    )
  end
end

# 진행 중인 입고
inbound = Inbound.create!(
  inbound_number: "IB-#{Date.today.strftime('%Y%m%d')}-0004",
  partner: suppliers.sample,
  expected_date: Date.today,
  received_date: Date.today,
  status: :receiving,
  notes: "진행 중인 입고"
)

3.times do |line_idx|
  item = items.sample
  quantity = rand(10..30)
  InboundLine.create!(
    inbound: inbound,
    item: item,
    line_number: line_idx + 1,
    expected_quantity: quantity,
    received_quantity: (quantity * 0.5).to_i,
    location: inspection_location,
    status: :receiving
  )
end

# 예정된 입고
2.times do |i|
  inbound = Inbound.create!(
    inbound_number: "IB-#{(Date.today + (i + 1).days).strftime('%Y%m%d')}-#{(i + 1).to_s.rjust(4, '0')}",
    partner: suppliers.sample,
    expected_date: Date.today + (i + 1).days,
    status: :scheduled,
    notes: "예정된 입고 #{i + 1}"
  )

  rand(2..3).times do |line_idx|
    InboundLine.create!(
      inbound: inbound,
      item: items.sample,
      line_number: line_idx + 1,
      expected_quantity: rand(20..50),
      status: :pending
    )
  end
end

# 7. 샘플 출고 데이터 생성
puts "Creating sample outbounds..."

customers = Partner.where(partner_type: :customer).to_a

# 완료된 출고
2.times do |i|
  outbound = Outbound.create!(
    outbound_number: "OB-#{Date.today.strftime('%Y%m%d')}-#{(i + 1).to_s.rjust(4, '0')}",
    partner: customers.sample,
    expected_date: Date.today - 1.day,
    shipped_date: Date.today,
    status: :shipped,
    priority: 1,
    notes: "완료된 출고 #{i + 1}"
  )

  line_num = 0
  rand(2..3).times do
    inventory = Inventory.where('quantity > 0').sample
    next unless inventory

    line_num += 1
    quantity = [inventory.quantity, rand(5..15)].min
    OutboundLine.create!(
      outbound: outbound,
      item: inventory.item,
      location: inventory.location,
      line_number: line_num,
      ordered_quantity: quantity,
      allocated_quantity: quantity,
      picked_quantity: quantity,
      status: :picked
    )
  end
end

# 피킹 중인 출고
outbound = Outbound.create!(
  outbound_number: "OB-#{Date.today.strftime('%Y%m%d')}-0003",
  partner: customers.sample,
  expected_date: Date.today,
  status: :picking,
  priority: 1,
  notes: "피킹 중인 출고"
)

2.times do |line_idx|
  inventory = Inventory.where('quantity > 0').sample
  next unless inventory

  quantity = [inventory.quantity, rand(5..10)].min
  OutboundLine.create!(
    outbound: outbound,
    item: inventory.item,
    location: inventory.location,
    line_number: line_idx + 1,
    ordered_quantity: quantity,
    allocated_quantity: quantity,
    picked_quantity: (quantity * 0.7).to_i,
    status: :picking
  )
end

# 할당된 출고
outbound = Outbound.create!(
  outbound_number: "OB-#{Date.today.strftime('%Y%m%d')}-0004",
  partner: customers.sample,
  expected_date: Date.today,
  status: :allocated,
  priority: 1,
  notes: "할당된 출고"
)

2.times do |line_idx|
  inventory = Inventory.where('quantity > allocated_quantity').sample
  next unless inventory

  quantity = [(inventory.quantity - inventory.allocated_quantity), rand(5..10)].min
  OutboundLine.create!(
    outbound: outbound,
    item: inventory.item,
    location: inventory.location,
    line_number: line_idx + 1,
    ordered_quantity: quantity,
    allocated_quantity: quantity,
    status: :allocated
  )

  # 재고 할당
  inventory.update!(allocated_quantity: inventory.allocated_quantity + quantity)
end

puts "Seed completed!"
puts ""
puts "=" * 50
puts "Login credentials:"
puts "  Admin: admin@wms.com / password123"
puts "  Manager: manager@wms.com / password123"
puts "  Receiver: receiver@wms.com / password123"
puts "  Picker: picker@wms.com / password123"
puts "  Packer: packer@wms.com / password123"
puts "=" * 50
puts ""
puts "Data summary:"
puts "  Locations: #{Location.count}"
puts "  Items: #{Item.count}"
puts "  Partners: #{Partner.count}"
puts "  Inventories: #{Inventory.count}"
puts "  Inbounds: #{Inbound.count}"
puts "  Outbounds: #{Outbound.count}"
puts "="
