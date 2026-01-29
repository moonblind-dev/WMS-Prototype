FactoryBot.define do
  factory :location do
    sequence(:location_code) { |n| "A-01-01-01-#{n.to_s.rjust(2, '0')}" }
    sequence(:barcode) { |n| "LOC#{n.to_s.rjust(8, '0')}" }
    zone { 'A' }
    aisle { '01' }
    rack { '01' }
    level { '01' }
    sequence(:bin) { |n| n.to_s.rjust(2, '0') }
    location_type { :general }
    active { true }

    trait :general do
      location_type { :general }
      zone { 'A' }
    end

    trait :fast_mover do
      location_type { :fast_mover }
      zone { 'P' }
    end

    trait :bulk do
      location_type { :bulk }
      zone { 'B' }
    end

    trait :defect do
      location_type { :defect }
      zone { 'D' }
    end

    trait :inspection do
      location_type { :inspection }
      zone { 'I' }
    end

    trait :with_capacity do
      max_capacity { Faker::Number.between(from: 50, to: 200) }
      max_weight { Faker::Number.decimal(l_digits: 3, r_digits: 3) }
    end

    trait :inactive do
      active { false }
    end
  end
end
