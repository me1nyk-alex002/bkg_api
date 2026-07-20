# frozen_string_literal: true

require 'rails_helper'
require 'rspec_api_documentation/dsl'

resource 'v1 Products' do
  header 'Content-Type', 'application/json'

  let!(:user) { create(:user) }

  get '/api/v1/products' do
    let!(:products) { create_list(:product, 3) }
    let!(:headers) { auth_headers(user) }

    it 'GET products' do
      headers
      do_request

      expect(response_status).to eq 200
    end
  end

  get '/api/v1/products/:id' do
    let!(:product) { create(:product) }
    let!(:headers) { auth_headers(user) }

    it 'GET product' do
      headers
      do_request(id: product.id)

      expect(response_status).to eq 200
    end

    context 'when product is not found', document: false do
      it 'GET product[not found]' do
        headers
        do_request(id: 0)

        expect(response_status).to eq 404
      end
    end
  end

  post 'api/v1/products' do
    let!(:user) { create(:user, role: 'admin') }
    let!(:headers) { auth_headers(user) }
    let(:params) { { product: attributes_for(:product) } }

    it 'POST product' do
      do_request

      expect(response_status).to eq 200
    end

    context 'when user is not admin', document: false do
      let!(:user) { create(:user, role: 'customer') }
      let!(:headers) { auth_headers(user) }

      it 'POST product[forbidden]', document: false do
        do_request

        expect(response_status).to eq 403
      end
    end

    context 'when params are invalid', document: false do
      let(:params) { { product: attributes_for(:product, price_cents: -1) } }

      it 'POST product[invalid]' do
        do_request

        expect(response_status).to eq 400
      end
    end
  end

  patch 'api/v1/products/:id' do
    let!(:user) { create(:user, role: 'admin') }
    let!(:product) { create(:product) }
    let!(:headers) { auth_headers(user) }
    let(:params) { { product: attributes_for(:product) } }

    it 'PATCH product' do
      do_request(id: product.id)

      expect(response_status).to eq 200
    end

    context 'when product is not found', document: false do
      it 'PATCH product[not found]' do
        do_request(id: 0)

        expect(response_status).to eq 404
      end
    end

    context 'with invalid params', document: false do
      let(:params) { { product: attributes_for(:product, price_cents: -1) } }

      it 'PATCH product[invalid]' do
        do_request(id: product.id)

        expect(response_status).to eq 400
      end
    end

    context 'when user is not admin', document: false do
      let!(:user) { create(:user, role: 'customer') }
      let!(:headers) { auth_headers(user) }

      it 'PATCH product[forbidden]' do
        do_request(id: product.id)

        expect(response_status).to eq 403
      end
    end
  end

  delete 'api/v1/products/:id' do
    let!(:user) { create(:user, role: 'admin') }
    let!(:product) { create(:product) }
    let!(:headers) { auth_headers(user) }

    it 'DELETE product' do
      do_request(id: product.id)

      expect(response_status).to eq 200
    end

    context 'when product is not found', document: false do
      it 'DELETE product[not found]' do
        do_request(id: 0)

        expect(response_status).to eq 404
      end
    end

    context 'when user is not admin', document: false do
      let!(:user) { create(:user, role: 'customer') }
      let!(:headers) { auth_headers(user) }

      it 'DELETE product[forbidden]' do
        do_request(id: product.id)

        expect(response_status).to eq 403
      end
    end
  end

  let(:raw_post) { params.to_json }
end
