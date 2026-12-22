# frozen_string_literal: true

FactoryBot.define do
  factory :order do
    user
    uuid { SecureRandom.uuid }

    trait :paid do
      after(:create) { |order| create(:financial_transaction, :completed, order:) }
    end
  end
end
