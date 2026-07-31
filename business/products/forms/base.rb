# frozen_string_literal: true

class Products::Forms::Base < BaseForm
  PERMITTED_ATTRIBUTES = %i[name description price price_currency active metadata].freeze

  validates :price, numericality: { greater_than_or_equal_to: 0 }, if: -> { price.present? }
end
