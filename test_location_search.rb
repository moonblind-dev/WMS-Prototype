# 컨트롤러 로직 테스트
params = {
  q: {
    barcode_or_location_code_eq: 'A-01-01-03-02'
  }
}

# 컨트롤러 로직 시뮬레이션
if params[:q] && params[:q][:barcode_or_location_code_eq]
  search_value = params[:q].delete(:barcode_or_location_code_eq)
  params[:q][:g] = {
    '0' => {
      'm' => 'or',
      'barcode_eq' => search_value,
      'location_code_eq' => search_value
    }
  }
end

puts "Modified params: #{params.inspect}"

# Ransack 검색
q = Location.ransack(params[:q])
locations = q.result.order(location_code: :asc)

puts "\nSQL: #{locations.to_sql}"
puts "\nResults:"
locations.each do |loc|
  puts "  ID: #{loc.id}, Code: #{loc.location_code}, Barcode: #{loc.barcode}"
end
