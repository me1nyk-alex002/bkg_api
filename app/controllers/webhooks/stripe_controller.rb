# frozen_string_literal: true

class Webhooks::StripeController < Webhooks::BaseController
  def create
    Webhooks::Stripe::VerifySignature.call(payload: request.raw_post, signature: request.headers['Stripe-Signature']).then do |res|
      if res.success?
        Webhooks::Stripe::Process.call_async!(params: res.data[:event].to_hash)
      else
        Rails.logger.warn("[Stripe webhook] Signature verification failed: #{res.humanized_errors}")
      end
    end

    head :ok
  end
end
