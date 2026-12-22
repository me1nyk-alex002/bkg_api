# frozen_string_literal: true

class OrderSerializer < ApplicationSerializer
  DEFAULT_FIELDS = %i[uuid status currency amount_due amount_paid amount_refunded paid_at metadata created_at updated_at].freeze

  fields(*DEFAULT_FIELDS)

  view :full do
    association :order_items, blueprint: OrderItemSerializer
  end
end
