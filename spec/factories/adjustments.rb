FactoryBot.define do
  factory :adjustment do
    sequence(:adjustment_number) { |n| "ADJ#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    association :item
    association :location
    association :requested_by, factory: :user
    before_quantity { Faker::Number.between(from: 50, to: 100) }
    adjustment_quantity { Faker::Number.between(from: -10, to: 10) }
    after_quantity { before_quantity + adjustment_quantity }
    reason_code { :physical_count }
    status { :pending }
    requires_approval { false }

    trait :pending do
      status { :pending }
    end

    trait :approved do
      status { :approved }
      association :approved_by, factory: :user
      approved_at { Time.current }
    end

    trait :rejected do
      status { :rejected }
      association :approved_by, factory: :user
      approved_at { Time.current }
    end

    trait :completed do
      status { :completed }
    end

    trait :physical_count do
      reason_code { :physical_count }
    end

    trait :damage do
      reason_code { :damage }
    end

    trait :theft do
      reason_code { :theft }
    end

    trait :expiry do
      reason_code { :expiry }
    end

    trait :system_error do
      reason_code { :system_error }
    end

    trait :other do
      reason_code { :other }
      reason_detail { Faker::Lorem.sentence(word_count: 10) }
    end

    trait :requires_approval do
      requires_approval { true }
      unit_price { 100000 }
      adjustment_quantity { 10 }
      total_value { 1000000 }
    end

    trait :with_value do
      unit_price { Faker::Commerce.price(range: 1000..10000) }
      total_value { unit_price * adjustment_quantity.abs }
    end

    trait :with_lot do
      sequence(:lot_number) { |n| "LOT#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    end
  end
end
