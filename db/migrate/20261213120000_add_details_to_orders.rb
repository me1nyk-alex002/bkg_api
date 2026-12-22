# frozen_string_literal: true

class AddDetailsToOrders < ActiveRecord::Migration[8.0]
  def change
    add_column :orders, :details, :jsonb, null: false, default: {}
  end
end
