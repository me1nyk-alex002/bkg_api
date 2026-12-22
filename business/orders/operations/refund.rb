# frozen_string_literal: true

class Orders::Operations::Refund < BaseOperation
  def call
    return validation_fail unless create_refund_transaction_if

    refund_on_stripe!.then do |res|
      if res.success?
        assign_attributes
        save_record!

        success(record:)
      else
        fail_refund_transaction!
        response(:failure, errors: res.errors)
      end
    end
  end

  private

  def create_refund_transaction_if
    record.with_lock do
      next false unless form_valid?

      refund_transaction
    end
  end

  def refund_transaction
    @refund_transaction ||= FinancialTransactions::Operations::Create.call!(
      record_params: {
        kind: :refund,
        order_id: record.id,
        financial_transaction_id: payment_transaction.id,
        amount: payment_transaction.amount,
        currency_code: payment_transaction.currency_code,
        status: :pending,
        payment_provider: :stripe
      }
    ).data[:record]
  end

  def payment_transaction
    @payment_transaction ||= record.payments.completed.where.not(payment_provider_id: nil).order(:id).last
  end

  def refund_on_stripe!
    @stripe_refund_response ||= Orders::Actions::RequestStripeRefund.call(record:, refund_transaction:, reason: form.refund_reason)
  end

  def fail_refund_transaction!
    FinancialTransactions::Operations::UpdateStatus.call!(record: refund_transaction, record_params: { status: :failed })
  end
end
