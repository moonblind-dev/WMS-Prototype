FactoryBot.define do
  factory :inventory do
    association :item
    association :location
    quantity { Faker::Number.between(from: 10, to: 100) }
    allocated_quantity { 0 }
    status { :available }

    trait :with_lot do
      sequence(:lot_number) { |n| "LOT#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
      expiry_date { Faker::Date.forward(days: 365) }
    end

    trait :reserved do
      status { :reserved }
      allocated_quantity { Faker::Number.between(from: 1, to: 10) }
    end

    trait :hold do
      status { :hold }
    end

    trait :damaged do
      status { :damaged }
    end

    trait :with_allocation do
      allocated_quantity { Faker::Number.between(from: 1, to: 10) }
    end
  end
end
