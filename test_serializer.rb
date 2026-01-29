require 'active_model_serializers'

# 품목 조회
items = Item.where('barcode = ? OR item_code = ?', '8801234560009', '8801234560009')
puts "Found #{items.count} item(s)"
puts

if items.any?
  item = items.first
  puts "Item data:"
  puts "  ID: #{item.id}"
  puts "  Code: #{item.item_code}"
  puts "  Barcode: #{item.barcode}"
  puts "  Name: #{item.name}"
  puts

  # Serializer 테스트
  serialized = ActiveModelSerializers::SerializableResource.new(
    items,
    each_serializer: Api::V1::ItemSerializer
  ).as_json

  puts "Serialized output:"
  puts JSON.pretty_generate(serialized)
end
