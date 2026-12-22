# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FinancialTransactions::Operations::UpdateStatus do
  subject(:res) { described_class.call(record:, record_params:) }

  let(:record) { create(:financial_transaction) }

  describe 'when record params is valid' do
    let(:payment_provider_id) { "pi_#{SecureRandom.hex(12)}" }
    let(:record_params) { { status: :completed, payment_provider_id: } }

    it 'returns success' do
      expect(res).to be_success

      expect(res.data[:record]).to have_attributes(status: 'completed', payment_provider_id:)
    end
  end

  describe 'when record params is invalid' do
    let(:record_params) { { status: '' } }

    it 'returns failure' do
      expect(res).to be_validation_fail
    end
  end

  describe 'when transition is not allowed' do
    let(:record) { create(:financial_transaction, :completed) }
    let(:record_params) { { status: :failed } }

    it 'skips the update' do
      expect(res).to be_skipped
      expect(res).to be_consider_success

      expect(record.reload).to be_completed
    end
  end
end
