# frozen_string_literal: true

class Orders::Actions::RequestStripeRefund < BaseAction
  attr_reader :record, :refund_transaction, :reason

  def call
    response(:success, stripe_refund: create_stripe_refund)
  rescue Stripe::Resource::Error => e
    response(:failure, errors: { stripe: [e.message] })
  end

  private

  def create_stripe_refund
    client.create_refund(
      payment_intent: refund_transaction.payment_transaction.payment_provider_id,
      amount: amount_in_cents,
      reason:,
      metadata: { order_id: record.id, transaction_id: refund_transaction.id },
      idempotency_key: "refund-#{refund_transaction.id}"
    )
  end

  def amount_in_cents
    (refund_transaction.amount.abs * 100).to_i
  end

  def client
    @client ||= Stripe::Client.new
  end
end
