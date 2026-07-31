# frozen_string_literal: true

class Orders::Forms::Create < BaseForm
  PERMITTED_ATTRIBUTES = %i[order_items].freeze
  REQUIRED_ATTRIBUTES = %i[order_items].freeze

  def nested_forms_mapping
    { order_items: [OrderItems::Forms::Create] }
  end
end
