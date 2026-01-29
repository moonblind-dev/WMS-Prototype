require 'net/http'
require 'uri'
require 'json'

# JWT 토큰 생성
user = User.find(16)
token = user.generate_jwt_token

# API 요청
uri = URI('http://localhost:3000/api/v1/outbounds/5/pick')
http = Net::HTTP.new(uri.host, uri.port)

request = Net::HTTP::Post.new(uri.path)
request['Authorization'] = "Bearer #{token}"
request['Content-Type'] = 'application/json'
request.body = {
  line_id: 10,
  location_id: 970,
  item_id: 40,
  quantity: 1
}.to_json

puts "=== Sending Pick Request ==="
puts "URL: #{uri}"
puts "Body: #{request.body}"
puts

response = http.request(request)

puts "=== Response ==="
puts "Status: #{response.code}"
puts "Body: #{JSON.pretty_generate(JSON.parse(response.body))}"
puts

# 결과 확인
if response.code == '200'
  puts "=== Checking Updated Data ==="
  line = OutboundLine.find(10)
  outbound = Outbound.find(5)

  puts "OutboundLine #10:"
  puts "  - Ordered Qty: #{line.ordered_quantity}"
  puts "  - Picked Qty: #{line.picked_quantity}"
  puts
  puts "Outbound #5:"
  puts "  - Status: #{outbound.status}"
  puts "  - Progress: #{outbound.outbound_lines.sum(:picked_quantity)}/#{outbound.outbound_lines.sum(:ordered_quantity)}"
end
