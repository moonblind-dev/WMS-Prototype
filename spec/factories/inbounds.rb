FactoryBot.define do
  factory :inbound do
    sequence(:inbound_number) { |n| "IN#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    association :partner, factory: [:partner, :supplier]
    expected_date { Faker::Date.forward(days: 7) }
    status { :scheduled }
    total_lines { 0 }
    total_quantity { 0 }
    received_quantity { 0 }

    trait :scheduled do
      status { :scheduled }
    end

    trait :arrived do
      status { :arrived }
    end

    trait :receiving do
      status { :receiving }
    end

    trait :completed do
      status { :completed }
      received_date { Date.current }
    end

    trait :cancelled do
      status { :cancelled }
    end

    trait :with_po do
      sequence(:po_number) { |n| "PO#{Time.current.strftime('%Y%m%d')}#{n.to_s.rjust(4, '0')}" }
    end
  end
end
