# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Orders::Operations::Refund do
  subject(:res) { described_class.call(record:, record_params:) }

  let(:record) { create(:order, :paid) }
  let(:payment) { record.payments.last }
  let(:record_params) { { refund_reason: Orders::Forms::Refund::REASONS.sample } }
  let(:stripe_refund) { Stripe::Refund.construct_from(id: "re_#{SecureRandom.hex(12)}", object: 'refund', status: 'pending') }

  before do
    allow_any_instance_of(Stripe::Client).to receive(:create_refund).and_return(stripe_refund)
  end

  describe 'when order is refundable' do
    it 'starts a full refund that waits for the webhook' do
      expect(res).to be_success

      expect(res.data[:record]).to have_attributes(status: 'completed', refund_reason: record_params[:refund_reason])
      expect(record.refunds.last).to have_attributes(status: 'pending', payment_transaction: payment, amount: -payment.amount)
    end
  end

  describe 'when order is not paid' do
    let(:record) { create(:order) }

    it 'returns failure' do
      expect(res).to be_validation_fail
    end
  end

  describe 'when Stripe rejects the refund' do
    before do
      allow_any_instance_of(Stripe::Client).to receive(:create_refund).and_raise(Stripe::Resource::Error, Faker::Lorem.sentence)
    end

    it 'fails the refund transaction and keeps the order completed' do
      expect(res).to be_failure

      expect(record.refunds.last).to be_failed
      expect(record.reload).to have_attributes(status: 'completed', refund_reason: nil)
    end
  end
end
