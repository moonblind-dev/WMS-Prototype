puts "=== Suppliers ==="
suppliers = Partner.where(partner_type: 'supplier').limit(10)
if suppliers.any?
  suppliers.each do |p|
    puts "ID: #{p.id} | Code: #{p.partner_code} | Name: #{p.name}"
  end
else
  puts "No suppliers found. Creating test supplier..."
  supplier = Partner.create!(
    partner_code: 'SUP001',
    name: '테스트 공급업체',
    partner_type: 'supplier',
    contact_name: '홍길동',
    contact_phone: '010-1234-5678',
    contact_email: 'supplier@test.com',
    address: '서울시 강남구',
    active: true
  )
  puts "Created supplier: ID=#{supplier.id}, Name=#{supplier.name}"
end
