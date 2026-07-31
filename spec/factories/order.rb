# frozen_string_literal: true

FactoryBot.define do
  factory :order do
    user
    uuid { SecureRandom.uuid }
  end
end
