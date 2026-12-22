# frozen_string_literal: true

class Webhooks::Stripe::Process < Webhooks::Base
  STATUS_MAP = {
    'payment_intent.succeeded' => :completed,
    'payment_intent.payment_failed' => :failed,
    'payment_intent.canceled' => :expired,
    'checkout.session.expired' => :expired
  }.freeze

  REFUND_EVENTS = %w[refund.created refund.updated refund.failed].freeze

  def call
    return process_refund if refund_event?
    return response(:skipped, consider_success: true) if skip_event?

    update_transaction_status
  end

  private

  def refund_event?
    event.type.in?(REFUND_EVENTS)
  end

  def process_refund
    Webhooks::Stripe::ProcessRefund.call(params:)
  end

  def skip_event?
    provider_status.nil? || transaction.nil?
  end

  def update_transaction_status
    FinancialTransactions::Operations::UpdateStatus.call!(record: transaction, record_params: transaction_params)
  end

  def transaction_params
    { status: provider_status, payment_provider_id: payment_intent_id }.compact
  end

  def event
    @event ||= Stripe::Event.construct_from(params)
  end

  def event_object
    event.data.object
  end

  def provider_status
    @provider_status ||= STATUS_MAP[event.type]
  end

  def transaction
    @transaction ||= FinancialTransaction.payment.stripe.find_by(id: transaction_id) || find_transaction_by_payment_intent_if
  end

  # Events created outside of the checkout flow carry no transaction_id in metadata
  def find_transaction_by_payment_intent_if
    return if payment_intent_id.blank?

    FinancialTransaction.payment.stripe.find_by(payment_provider_id: payment_intent_id)
  end

  def transaction_id
    event_object.try(:metadata).try(:[], 'transaction_id')
  end

  # Checkout creates the PaymentIntent lazily, so an expired session may have none
  def payment_intent_id
    @payment_intent_id ||= payment_intent_event? ? event_object.id : event_object.try(:payment_intent)
  end

  def payment_intent_event?
    event.type.start_with?('payment_intent.')
  end
end
