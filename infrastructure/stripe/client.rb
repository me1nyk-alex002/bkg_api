# frozen_string_literal: true

class Stripe::Client
  INTEGRATION_PROVIDER = 'BKG_API'

  attr_reader :secret_key

  def initialize(secret_key: nil)
    @secret_key = RCreds.fetch(:stripe, :secret_key) || secret_key
  end

  def checkout_session(line_items:, success_url:, metadata:, mode: 'payment')
    stripe_client.v1.checkout.sessions.create(
      {
        line_items:,
        mode:,
        success_url:,
        integration_identifier: INTEGRATION_PROVIDER,
        metadata: metadata,
        payment_intent_data: {
          metadata: metadata
        }
      }
    )
  rescue Stripe::StripeError => e
    raise Stripe::Resource::Error, e.message
  end

  def create_refund(payment_intent:, amount:, reason:, metadata:, idempotency_key:)
    stripe_client.v1.refunds.create(
      { payment_intent:, amount:, reason:, metadata: },
      { idempotency_key: }
    )
  rescue Stripe::StripeError => e
    raise Stripe::Resource::Error, e.message
  end

  private

  def stripe_client
    @client ||= Stripe::StripeClient.new(secret_key)
  end
end
