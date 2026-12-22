# frozen_string_literal: true

class FinancialTransactions::Operations::Create < BaseOperation
  def call
    build_record
    mutate_record_call!
  end

  private

  def build_record
    @record = FinancialTransaction.new
  end
end
