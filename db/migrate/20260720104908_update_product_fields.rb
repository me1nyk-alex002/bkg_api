# frozen_string_literal: true

class UpdateProductFields < ActiveRecord::Migration[8.0]
  def up
    change_column :products, :price, :decimal, precision: 10, scale: 2
    rename_column :products, :price, :price

    add_column :products, :deactivated_at, :datetime
  end

  def down
    change_column :products, :price, :integer
    rename_column :products, :price, :price

    remove_column :products, :deactivated_at
  end
end
