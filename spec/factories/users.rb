FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    name { Faker::Name.name }
    password { 'password123' }
    password_confirmation { 'password123' }
    role { :picker }
    active { true }

    trait :admin do
      role { :admin }
    end

    trait :manager do
      role { :manager }
    end

    trait :receiver do
      role { :receiver }
    end

    trait :picker do
      role { :picker }
    end

    trait :packer do
      role { :packer }
    end

    trait :inactive do
      active { false }
    end
  end
end
