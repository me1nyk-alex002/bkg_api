# frozen_string_literal: true

RSpec.describe Products::Operations::Destroy do
  subject(:res) { described_class.call(record:) }

  describe 'when record exists' do
    let!(:record) { create(:product) }

    it 'returns success' do
      expect(res).to be_success

      expect(Product).not_to exist(record.id)
    end
  end

  describe 'when record does not exist' do
    let(:record) { nil }

    it 'returns failure' do
      expect(res).to be_validation_fail
    end
  end
end
