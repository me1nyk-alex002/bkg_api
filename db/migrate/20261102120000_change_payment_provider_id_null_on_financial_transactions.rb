# frozen_string_literal: true

class ChangePaymentProviderIdNullOnFinancialTransactions < ActiveRecord::Migration[8.0]
  def change
    change_column_null :financial_transactions, :payment_provider_id, true
  end
end
