# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Orders::Operations::Create do
  subject(:res) { described_class.call(user:, record_params:) }

  let(:user) { create(:user) }
  let(:product) { create(:product) }

  describe 'when record params is valid' do
    let(:record_params) { { order_items: [{ product_id: product.id, quantity: 2 }] } }

    it 'returns success' do
      expect(res).to be_success

      expect(res.data[:record]).to have_attributes(user:, status: 'pending', amount_due: product.price * 2, amount_paid: 0)
      expect(res.data[:record].order_items.first).to have_attributes(product_id: product.id, quantity: 2)
    end
  end

  describe 'when record params is invalid' do
    let(:record_params) { { order_items: [{ product_id: product.id, quantity: 0 }] } }

    it 'returns failure' do
      expect(res).to be_validation_fail

      expect(res.data[:errors]).to include(:'order_items.quantity')
    end
  end
end
