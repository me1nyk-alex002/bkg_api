# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Webhooks::Stripe::VerifySignature do
  subject(:res) { described_class.call(payload:, signature:) }

  let(:webhook_secret) { "whsec_#{SecureRandom.hex(16)}" }
  let(:payload) { { id: 'evt_test', object: 'event', type: 'payment_intent.succeeded' }.to_json }
  let(:timestamp) { Time.current }
  let(:signature) do
    Stripe::Webhook::Signature.generate_header(
      timestamp,
      Stripe::Webhook::Signature.compute_signature(timestamp, payload, webhook_secret)
    )
  end

  before do
    allow(RCreds).to receive(:fetch).and_call_original
    allow(RCreds).to receive(:fetch).with(:stripe, :webhook_secret).and_return(webhook_secret)
  end

  describe 'when signature is valid' do
    it 'returns success with the event' do
      expect(res).to be_success

      expect(res.data[:event]).to have_attributes(id: 'evt_test', type: 'payment_intent.succeeded')
    end
  end

  describe 'when signature does not match' do
    let(:signature) { 't=1,v1=invalid' }

    it 'returns failure' do
      expect(res).to be_failure
    end
  end
end
