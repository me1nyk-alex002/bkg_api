# frozen_string_literal: true

class OrderItems::Forms::Create < BaseForm
  PERMITTED_ATTRIBUTES = %i[product_id quantity].freeze
  REQUIRED_ATTRIBUTES = %i[product_id quantity].freeze

  validates :quantity, numericality: { greater_than: 0 }, if: -> { quantity.present? }
end
