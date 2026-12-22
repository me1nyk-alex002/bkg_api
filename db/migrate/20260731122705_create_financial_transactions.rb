# frozen_string_literal: true

class CreateFinancialTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :financial_transactions do |t|
      t.references :order, null: false, foreign_key: true
      t.references :financial_transaction, foreign_key: { to_table: :financial_transactions }
      t.integer :status, null: false, default: 0
      t.integer :kind, null: false

      t.string :payment_provider_id, null: false
      t.integer :payment_provider, null: false

      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :currency_code, null: false

      t.jsonb :payload, null: false, default: {}

      t.timestamps
    end

    add_index :financial_transactions, :payment_provider_id, unique: true
  end
end
