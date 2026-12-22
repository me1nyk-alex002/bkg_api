# frozen_string_literal: true

class AddAmountsRefundedToOrders < ActiveRecord::Migration[8.0]
  def change
    add_column :orders, :amount_refunded, :decimal, precision: 10, scale: 2, default: 0.0, null: false
  end
end
