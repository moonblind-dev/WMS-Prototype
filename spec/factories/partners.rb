FactoryBot.define do
  factory :partner do
    sequence(:partner_code) { |n| "PTN#{n.to_s.rjust(6, '0')}" }
    partner_type { :supplier }
    name { Faker::Company.name }
    business_number { Faker::Company.ein }
    contact_name { Faker::Name.name }
    contact_phone { Faker::PhoneNumber.phone_number }
    contact_email { Faker::Internet.email }
    address { Faker::Address.full_address }
    postal_code { Faker::Address.zip_code }
    active { true }

    trait :supplier do
      partner_type { :supplier }
    end

    trait :customer do
      partner_type { :customer }
    end

    trait :both do
      partner_type { :both }
    end

    trait :inactive do
      active { false }
    end
  end
end
