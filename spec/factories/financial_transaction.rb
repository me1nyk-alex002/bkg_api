# frozen_string_literal: true

FactoryBot.define do
  factory :financial_transaction do
    order
    # payment_transaction
    kind { :payment }
    status { :pending }
    payment_provider { :stripe }
    payment_provider_id { "pi_#{SecureRandom.hex(12)}" }
    amount { Faker::Commerce.price(range: 1..100.0) }
    currency_code { 'USD' }
    payload { {} }

    trait :completed do
      status { :completed }
    end

    trait :failed do
      status { :failed }
    end

    trait :refund do
      kind { :refund }
      payment_provider_id { "re_#{SecureRandom.hex(12)}" }
    end
  end
end
