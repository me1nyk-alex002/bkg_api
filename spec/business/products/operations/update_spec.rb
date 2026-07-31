# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Products::Operations::Update do
  subject(:res) { described_class.call(record: record, record_params:) }

  describe 'when record params is valid' do
    let(:record) { create(:product) }
    let(:record_params) { build(:product).attributes.symbolize_keys.slice(:name, :description, :price, :price_currency, :active, :metadata) }

    it 'returns success' do
      expect(res).to be_success

      expect(res.data[:record]).to have_attributes(record_params)
    end
  end

  describe 'when record params is invalid' do
    let(:record) { create(:product) }
    let(:record_params) { build(:product, price: -100).attributes.symbolize_keys.slice(:name, :description, :price, :price_currency, :active, :metadata) }

    it 'returns failure' do
      expect(res).to be_validation_fail

      expect(res.data[:errors]).to include(:price)
    end
  end
end
