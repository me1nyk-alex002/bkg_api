# frozen_string_literal: true

class FinancialTransaction < ApplicationRecord
  audited

  enum :status, { expired: -20, failed: -10, pending: 0, completed: 10 }
  enum :kind, { payment: 0, refund: -10 }
  enum :payment_provider, { stripe: 10 }

  belongs_to :order, touch: true

  has_many :refund_transactions, foreign_key: :financial_transaction_id, class_name: 'FinancialTransaction'
  belongs_to :payment_transaction, foreign_key: :financial_transaction_id, class_name: 'FinancialTransaction', optional: true

  def amount=(value)
    if refund?
      super(value.to_d.abs * -1)
    else
      super
    end
  end
end
