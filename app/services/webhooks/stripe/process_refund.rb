# frozen_string_literal: true

class Webhooks::Stripe::ProcessRefund < Webhooks::Base
  STATUS_MAP = {
    'succeeded' => :completed,
    'failed' => :failed,
    'canceled' => :expired
  }.freeze

  def call
    return response(:skipped, consider_success: true) if skip_event?

    update_transaction_status
  end

  private

  def skip_event?
    provider_status.nil? || transaction.nil?
  end

  def update_transaction_status
    FinancialTransactions::Operations::UpdateStatus.call!(
      record: transaction,
      record_params: { status: provider_status, payment_provider_id: stripe_refund.id }
    )
  end

  def event
    @event ||= Stripe::Event.construct_from(params)
  end

  def stripe_refund
    event.data.object
  end

  def provider_status
    @provider_status ||= STATUS_MAP[stripe_refund.status]
  end

  def transaction
    @transaction ||= FinancialTransaction.refund.stripe.find_by(id: transaction_id) ||
                     FinancialTransaction.refund.stripe.find_by(payment_provider_id: stripe_refund.id)
  end

  def transaction_id
    stripe_refund.try(:metadata).try(:[], 'transaction_id')
  end
end
