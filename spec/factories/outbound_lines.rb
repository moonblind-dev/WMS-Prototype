FactoryBot.define do
  factory :outbound_line do
    association :outbound
    association :item
    sequence(:line_number) { |n| n }
    ordered_quantity { Faker::Number.between(from: 1, to: 20) }
    allocated_quantity { 0 }
    picked_quantity { 0 }
    status { :pending }

    trait :pending do
      status { :pending }
    end

    trait :allocated do
      status { :allocated }
      allocated_quantity { ordered_quantity }
      association :location
    end

    trait :picking do
      status { :picking }
      allocated_quantity { ordered_quantity }
      association :location
    end

    trait :picked do
      status { :picked }
      allocated_quantity { ordered_quantity }
      picked_quantity { ordered_quantity }
      association :location
    end

    trait :short do
      status { :short }
      allocated_quantity { ordered_quantity / 2 }
      picked_quantity { ordered_quantity / 2 }
      association :location
    end

    trait :cancelled do
      status { :cancelled }
    end

    trait :with_lot do
      sequence(:lot_number) { |n| "LOT#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    end
  end
end
