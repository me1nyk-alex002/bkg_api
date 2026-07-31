# frozen_string_literal: true

FactoryBot.define do
  factory :product do
    name { Faker::Commerce.product_name }
    description { Faker::Lorem.sentence }
    price { Faker::Commerce.price(range: 0..100.0) }
    price_currency { 'USD' }
    active { true }
    metadata { {} }
  end
end
