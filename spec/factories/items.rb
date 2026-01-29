FactoryBot.define do
  factory :item do
    sequence(:item_code) { |n| "ITEM#{n.to_s.rjust(6, '0')}" }
    sequence(:barcode) { |n| "4901234#{n.to_s.rjust(6, '0')}" }
    name { Faker::Commerce.product_name }
    unit { 'EA' }
    brand { Faker::Company.name }
    category { Faker::Commerce.department }
    active { true }

    trait :with_dimensions do
      width { Faker::Number.decimal(l_digits: 2, r_digits: 2) }
      height { Faker::Number.decimal(l_digits: 2, r_digits: 2) }
      depth { Faker::Number.decimal(l_digits: 2, r_digits: 2) }
      weight { Faker::Number.decimal(l_digits: 1, r_digits: 3) }
    end

    trait :with_price do
      unit_price { Faker::Commerce.price(range: 100..10000) }
    end

    trait :general do
      location_type { :general }
    end

    trait :fast_mover do
      location_type { :fast_mover }
    end

    trait :bulk do
      location_type { :bulk }
    end

    trait :inactive do
      active { false }
    end
  end
end
