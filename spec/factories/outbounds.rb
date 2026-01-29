FactoryBot.define do
  factory :outbound do
    sequence(:outbound_number) { |n| "OUT#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    association :partner, factory: [:partner, :customer]
    expected_date { Faker::Date.forward(days: 3) }
    status { :received }
    priority { 5 }
    total_lines { 0 }
    total_quantity { 0 }
    picked_quantity { 0 }

    trait :received do
      status { :received }
    end

    trait :allocated do
      status { :allocated }
    end

    trait :picking do
      status { :picking }
    end

    trait :picked do
      status { :picked }
    end

    trait :packing do
      status { :packing }
    end

    trait :packed do
      status { :packed }
    end

    trait :shipped do
      status { :shipped }
      shipped_date { Date.current }
    end

    trait :cancelled do
      status { :cancelled }
    end

    trait :high_priority do
      priority { 1 }
    end

    trait :low_priority do
      priority { 10 }
    end

    trait :with_order do
      sequence(:order_number) { |n| "ORD#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    end

    trait :with_tracking do
      tracking_number { Faker::Alphanumeric.alphanumeric(number: 12).upcase }
      carrier { ['CJ대한통운', '한진택배', '로젠택배', '우체국택배'].sample }
    end
  end
end
