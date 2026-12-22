# frozen_string_literal: true

class FinancialTransactions::Forms::UpdateStatus < BaseForm
  PERMITTED_ATTRIBUTES = %i[status payment_provider_id].freeze
  REQUIRED_ATTRIBUTES = %i[status].freeze
end
