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

  post 'api/v1/orders/:id/refund' do
    let!(:order) { create(:order, :paid, user:) }
    let!(:headers) { auth_headers(create(:user, :admin)) }
    let(:params) { { order: { refund_reason: Orders::Forms::Refund::REASONS.sample } } }

    before do
      allow_any_instance_of(Stripe::Client).to receive(:create_refund)
        .and_return(Stripe::Refund.construct_from(id: "re_#{SecureRandom.hex(12)}", object: 'refund', status: 'pending'))
    end

    it 'POST order refund' do
      do_request(id: order.id)

      expect(response_status).to eq 200
    end

    context 'when user is a customer', document: false do
      let!(:headers) { auth_headers(user) }

      it 'POST order refund[forbidden]' do
        do_request(id: order.id)

        expect(response_status).to eq 403
      end
    end

    context 'when order is not paid', document: false do
      let!(:order) { create(:order, user:) }

      it 'POST order refund[not refundable]' do
        do_request(id: order.id)

        expect(response_status).to eq 400
      end
    end
  end

  let(:raw_post) { params.to_json }
end
