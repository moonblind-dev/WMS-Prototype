FactoryBot.define do
  factory :inbound_line do
    association :inbound
    association :item
    sequence(:line_number) { |n| n }
    expected_quantity { Faker::Number.between(from: 10, to: 100) }
    received_quantity { 0 }
    defect_quantity { 0 }
    status { :pending }

    trait :pending do
      status { :pending }
    end

    trait :receiving do
      status { :receiving }
    end

    trait :putaway do
      status { :putaway }
      association :location
    end

    trait :completed do
      status { :completed }
      received_quantity { expected_quantity }
      association :location
    end

    trait :cancelled do
      status { :cancelled }
    end

    trait :with_lot do
      sequence(:lot_number) { |n| "LOT#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
      expiry_date { Faker::Date.forward(days: 365) }
    end
  end
end
