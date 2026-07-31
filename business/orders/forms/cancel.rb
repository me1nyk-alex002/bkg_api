# frozen_string_literal: true

class Orders::Forms::Cancel < BaseForm
  PERMITTED_ATTRIBUTES = %i[customer_cancellation_reason status].freeze
  REQUIRED_ATTRIBUTES = %i[customer_cancellation_reason].freeze
end
