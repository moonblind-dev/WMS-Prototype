FactoryBot.define do
  factory :transfer do
    sequence(:transfer_number) { |n| "TR#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    association :item
    association :from_location, factory: :location
    association :to_location, factory: :location
    quantity { Faker::Number.between(from: 1, to: 50) }
    status { :pending }
    requested_at { Time.current }

    trait :pending do
      status { :pending }
    end

    trait :in_progress do
      status { :in_progress }
    end

    trait :completed do
      status { :completed }
      completed_at { Time.current }
    end

    trait :cancelled do
      status { :cancelled }
    end

    trait :with_reason do
      reason { Faker::Lorem.sentence(word_count: 5) }
    end

    trait :with_lot do
      sequence(:lot_number) { |n| "LOT#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    end
  end
end
