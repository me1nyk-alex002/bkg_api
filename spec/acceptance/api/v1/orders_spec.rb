# frozen_string_literal: true

require 'rails_helper'
require 'rspec_api_documentation/dsl'

resource 'v1 Orders' do
  header 'Content-Type', 'application/json'

  let!(:user) { create(:user) }

  get '/api/v1/orders' do
    let!(:orders) { create_list(:order, 3, user:) }
    let!(:headers) { auth_headers(user) }

    it 'GET orders' do
      do_request

      expect(response_status).to eq 200
    end

    context 'when orders belong to another user', document: false do
      let!(:orders) { create_list(:order, 3) }

      it 'GET orders[scoped to current user]' do
        do_request

        expect(response_status).to eq 200
        expect(response_json['orders']).to be_empty
      end
    end
  end

  get '/api/v1/orders/:id' do
    let!(:order) { create(:order, user:) }
    let!(:headers) { auth_headers(user) }
    let(:params) { { id: order.id } }

    it 'GET order' do
      do_request(id: order.id)

      expect(response_status).to eq 200
    end

    context 'when order is not found', document: false do
      it 'GET order[not found]' do
        do_request(id: 0)

        expect(response_status).to eq 404
      end
    end

    context 'when order belongs to another user', document: false do
      let!(:order) { create(:order) }
      let(:params) { { id: order.id } }

      it 'GET order[not found]' do
        do_request(id: order.id)

        expect(response_status).to eq 404
      end
    end
  end

  post 'api/v1/orders' do
    let!(:product) { create(:product) }
    let!(:headers) { auth_headers(user) }
    let(:params) { { order: { order_items: [{ product_id: product.id, quantity: 2 }] } } }

    it 'POST order' do
      do_request

      expect(response_status).to eq 200
    end

    context 'when params are invalid', document: false do
      let(:params) { { order: { order_items: [{ product_id: product.id, quantity: 0 }] } } }

      it 'POST order[invalid]' do
        do_request

        expect(response_status).to eq 400
      end
    end
  end

  patch 'api/v1/orders/:id/cancel' do
    let!(:order) { create(:order, user:) }
    let!(:headers) { auth_headers(user) }
    let(:params) { { order: { customer_cancellation_reason: 'changed my mind' } } }

    it 'PATCH order cancel' do
      do_request(id: order.id)

      expect(response_status).to eq 200
    end

    context 'when order is not found', document: false do
      it 'PATCH order cancel[not found]' do
        do_request(id: 0)

        expect(response_status).to eq 404
      end
    end

    context 'when order belongs to another user', document: false do
      let!(:order) { create(:order) }

      it 'PATCH order cancel[not found]' do
        do_request(id: order.id)

        expect(response_status).to eq 404
      end
    end

    context 'with invalid params', document: false do
      let(:params) { { order: { customer_cancellation_reason: '' } } }

      it 'PATCH order cancel[invalid]' do
        do_request(id: order.id)

        expect(response_status).to eq 400
      end
    end
  end

  let(:raw_post) { params.to_json }
end
