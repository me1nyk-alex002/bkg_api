# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Orders::Operations::Cancel do
  subject(:res) { described_class.call(record:, record_params:) }

  let(:record) { create(:order) }

  describe 'when record params is valid' do
    let(:record_params) { { customer_cancellation_reason: 'changed my mind' } }

    it 'returns success' do
      expect(res).to be_success

      expect(res.data[:record]).to have_attributes(status: 'cancelled')
      expect(res.data[:record].metadata).to include('customer_cancellation_reason' => 'changed my mind')
    end
  end

  describe 'when record params is invalid' do
    let(:record_params) { { customer_cancellation_reason: '' } }

    it 'returns failure' do
      expect(res).to be_validation_fail

      expect(res.data[:errors]).to include(:customer_cancellation_reason)
    end
  end
end
