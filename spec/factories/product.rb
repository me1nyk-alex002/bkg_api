# frozen_string_literal: true

FactoryBot.define do
  factory :product do
    name { Faker::Commerce.product_name }
    description { Faker::Lorem.sentence }
    price_cents { (Faker::Commerce.price(range: 0..100.0) * 100).to_i }
    price_currency { 'USD' }
    active { true }
    metadata { {} }
  end
end
