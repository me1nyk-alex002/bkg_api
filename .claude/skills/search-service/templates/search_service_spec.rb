# frozen_string_literal: true

require 'rails_helper'

describe Search::<ResourcesPlural> do
  subject(:res) { described_class.call(filter_params: filter_params, scope: scope) }

  let!(:organization) { create(:organization) }
  let(:scope) { organization.<resources_plural> }

  describe '.call' do
    context 'without filter params' do
      let(:filter_params) { {} }

      it 'returns the untouched scope' do
        expect(res).to eq(scope)
      end
    end

    context 'with a matching filter' do
      let!(:matching) { create(:<resource_singular>, organization: organization) }
      let!(:other) { create(:<resource_singular>, organization: organization) }
      let(:filter_params) { { by_id: matching.id } }

      it 'returns only matching records' do
        expect(res).to include(matching)
        expect(res).not_to include(other)
      end
    end
  end
end
