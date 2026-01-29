# ItemsController index 액션 시뮬레이션

params = {
  q: {
    barcode_or_item_code_eq: '8801234560009'
  }
}

# 컨트롤러 로직
if params[:q] && params[:q][:barcode_or_item_code_eq]
  search_value = params[:q].delete(:barcode_or_item_code_eq)
  params[:q][:g] = {
    '0' => {
      'm' => 'or',
      'barcode_eq' => search_value,
      'item_code_eq' => search_value
    }
  }
end

puts "Modified params: #{params.inspect}"
puts

@q = Item.ransack(params[:q])
items = @q.result.order(created_at: :desc).limit(20)

puts "SQL: #{items.to_sql}"
puts

puts "Results:"
items.each do |item|
  puts "  ID: #{item.id}"
  puts "  Code: #{item.item_code}"
  puts "  Barcode: #{item.barcode}"
  puts "  Name: #{item.name}"
  puts
end

puts "Total count: #{items.count}"
