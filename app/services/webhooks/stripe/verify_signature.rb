# frozen_string_literal: true

class Webhooks::Stripe::VerifySignature < BaseAction
  attr_reader :payload, :signature

  def call
    response(:success, event: construct_event)
  rescue Stripe::SignatureVerificationError, JSON::ParserError => e
    response(:failure, errors: { signature: [e.message] })
  end

  private

  def construct_event
    Stripe::Webhook.construct_event(payload, signature, RCreds.fetch(:stripe, :webhook_secret))
  end
end
