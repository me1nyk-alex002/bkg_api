# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Webhooks::Stripe::Process do
  subject(:res) { described_class.call(params:) }

  let(:transaction) { create(:financial_transaction) }
  let(:payment_intent_id) { "pi_#{SecureRandom.hex(12)}" }
  let(:event_type) { 'payment_intent.succeeded' }
  let(:metadata) { { order_id: transaction.order_id.to_s, transaction_id: transaction.id.to_s } }
  let(:params) do
    {
      id: "evt_#{SecureRandom.hex(12)}",
      object: 'event',
      type: event_type,
      data: { object: { id: payment_intent_id, object: 'payment_intent', metadata: } }
    }
  end

  describe 'when payment intent succeeded' do
    it 'completes the transaction and stores the payment intent id' do
      expect(res).to be_success

      expect(transaction.reload).to have_attributes(status: 'completed', payment_provider_id: payment_intent_id)
    end
  end

  describe 'when payment failed after the transaction was completed' do
    let(:transaction) { create(:financial_transaction, :completed) }
    let(:event_type) { 'payment_intent.payment_failed' }

    it 'keeps the transaction completed' do
      expect(res).to be_consider_success

      expect(transaction.reload).to be_completed
    end
  end

  describe 'when checkout session expired without a payment intent' do
    let(:event_type) { 'checkout.session.expired' }
    let(:params) do
      {
        id: "evt_#{SecureRandom.hex(12)}",
        object: 'event',
        type: event_type,
        data: { object: { id: "cs_#{SecureRandom.hex(12)}", object: 'checkout.session', payment_intent: nil, metadata: } }
      }
    end

    it 'expires the transaction' do
      expect(res).to be_success

      expect(transaction.reload).to be_expired
    end
  end

  describe 'when event type is not handled' do
    let(:event_type) { 'payment_intent.created' }

    it 'skips the event' do
      expect(res).to be_skipped

      expect(transaction.reload).to be_pending
    end
  end

  describe 'when refund events arrive' do
    let(:payment) { create(:financial_transaction, :completed) }
    let(:transaction) { create(:financial_transaction, :refund, order: payment.order, payment_transaction: payment, amount: payment.amount) }
    let(:refund_id) { "re_#{SecureRandom.hex(12)}" }
    let(:refund_status) { 'succeeded' }
    let(:event_type) { 'refund.updated' }
    let(:params) do
      {
        id: "evt_#{SecureRandom.hex(12)}",
        object: 'event',
        type: event_type,
        data: { object: { id: refund_id, object: 'refund', status: refund_status, metadata: } }
      }
    end

    describe 'when refund succeeded' do
      it 'completes the refund and marks the order refunded' do
        expect(res).to be_success

        expect(transaction.reload).to have_attributes(status: 'completed', payment_provider_id: refund_id)
        expect(transaction.order.reload).to be_refunded
      end
    end

    describe 'when refund failed' do
      let(:event_type) { 'refund.failed' }
      let(:refund_status) { 'failed' }

      it 'fails the refund and keeps the order completed' do
        expect(res).to be_success

        expect(transaction.reload).to be_failed
        expect(transaction.order.reload).to be_completed
      end
    end

    describe 'when the same refund event is delivered twice' do
      let(:transaction) { create(:financial_transaction, :refund, :completed, order: payment.order, payment_transaction: payment) }

      it 'skips the event' do
        expect(res).to be_skipped

        expect(transaction.reload).to be_completed
      end
    end

    describe 'when refund is still pending' do
      let(:refund_status) { 'pending' }

      it 'skips the event' do
        expect(res).to be_skipped

        expect(transaction.reload).to be_pending
      end
    end
  end
end
