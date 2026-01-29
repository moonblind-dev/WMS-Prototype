require 'net/http'
require 'uri'
require 'json'

# API 테스트
uri = URI('http://localhost:3000/api/v1/items')
uri.query = URI.encode_www_form({
  'q[barcode_or_item_code_eq]' => '8801234560009'
})

puts "=== Testing Items API ==="
puts "URL: #{uri}"
puts

http = Net::HTTP.new(uri.host, uri.port)
request = Net::HTTP::Get.new(uri.request_uri)

# 인증 없이 시도 (BaseController의 인증 설정 확인)
response = http.request(request)

puts "Status: #{response.code}"
puts "Body:"
puts JSON.pretty_generate(JSON.parse(response.body))
