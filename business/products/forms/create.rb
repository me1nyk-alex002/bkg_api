# frozen_string_literal: true

class Products::Forms::Create < Products::Forms::Base
  REQUIRED_ATTRIBUTES = %i[name description price price_currency active].freeze
end
