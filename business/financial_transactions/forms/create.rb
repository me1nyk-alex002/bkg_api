# frozen_string_literal: true

class FinancialTransactions::Forms::Create < BaseForm
  PERMITTED_ATTRIBUTES = %i[
    order_id financial_transaction_id status kind payment_provider payment_provider_id amount currency_code payload
  ].freeze
  REQUIRED_ATTRIBUTES = %i[order_id status kind payment_provider amount currency_code].freeze
end
