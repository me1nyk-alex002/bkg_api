# frozen_string_literal: true

class Products::Forms::Base < BaseForm
  PERMITTED_ATTRIBUTES = %i[name description price_cents price_currency active metadata].freeze

  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }, if: -> { price_cents.present? }
end
