# frozen_string_literal: true

class Orders::Actions::GeneratePaymentLink < BaseOperation
  def call
    return validation_fail unless form_valid?

    create_payment_transaction!
    generate_payment_link
    success(payment_link: @payment_url)
  rescue Stripe::Resource::Error => e
    response(:failure, errors: { stripe: [e.message] })
  end

  private

  def create_payment_transaction!
    @transaction = FinancialTransactions::Operations::Create.call!(
      record_params: {
        order_id: record.id,
        amount: record.amount_due,
        currency_code: 'USD',
        kind: :payment,
        status: :pending,
        payment_provider: :stripe
      }
    ).data[:record]
  end

  def form_class
    Orders::Forms::GeneratePaymentLink
  end

  def client
    @client = Stripe::Client.new
  end

  def build_line_items
    record.order_items.includes(:product).find_each.map do |order_item|
      {
        price_data: {
          currency: 'USD',
          product_data: {
            name: order_item.product.name
          },
          unit_amount: (order_item.product.price * 100).to_i
        },
        quantity: order_item.quantity
      }
    end
  end

  def generate_payment_link
    @payment_url = client.checkout_session(line_items: build_line_items, success_url: 'http://localhost:3000', metadata: build_metadata).url
  end

  def build_metadata
    {
      order_id: record.id,
      transaction_id: @transaction.id
    }
  end
end
