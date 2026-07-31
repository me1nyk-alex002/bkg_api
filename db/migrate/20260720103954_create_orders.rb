# frozen_string_literal: true

class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :uuid, null: false
      t.integer :status, null: false, default: 0
      t.string :currency, null: false, default: 'USD'
      t.decimal :amount_due, null: false, default: 0.0
      t.decimal :amount_paid, null: false, default: 0.0
      t.string :stripe_payment_intent_id
      t.datetime :paid_at
      t.jsonb :metadata, null: false, default: {}

      t.timestamps
    end
  end
end
