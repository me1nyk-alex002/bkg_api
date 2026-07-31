# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

users = [
  { email: 'admin@bkg.test', role: :admin },
  { email: 'manager@bkg.test', role: :manager },
  { email: 'customer@bkg.test', role: :customer },
  { email: 'second_customer@bkg.test', role: :customer }
].map do |attributes|
  User.find_or_create_by!(email: attributes[:email]) do |user|
    user.password = 'password'
    user.role = attributes[:role]
  end
end

products = [
  { name: 'Wireless Mouse', description: 'Ergonomic wireless mouse with USB receiver.', price: 24.99 },
  { name: 'Mechanical Keyboard', description: 'RGB backlit mechanical keyboard.', price: 79.99 },
  { name: 'USB-C Hub', description: '7-in-1 USB-C hub with HDMI and card reader.', price: 39.99 },
  { name: 'Noise Cancelling Headphones', description: 'Over-ear headphones with active noise cancellation.', price: 149.99 },
  { name: 'Webcam 1080p', description: 'Full HD webcam with built-in microphone.', price: 49.99 },
  { name: '27" QHD Monitor', description: '27 inch QHD IPS monitor.', price: 249.99 }
].map do |attributes|
  Product.find_or_create_by!(name: attributes[:name]) do |product|
    product.description = attributes[:description]
    product.price = attributes[:price]
    product.price_currency = 'USD'
    product.active = true
  end
end

customers = users.select(&:customer?)

customers.each_with_index do |customer, index|
  next if Order.exists?(user: customer)

  Order.create!(
    user: customer,
    order_items_attributes: [
      { product: products[index % products.size], quantity: 1 },
      { product: products[(index + 1) % products.size], quantity: 2 }
    ]
  )
end

cancelled_order_customer = customers.second
cancelled_order = cancelled_order_customer&.orders&.pending&.first

if cancelled_order
  Orders::Operations::Cancel.call(
    record: cancelled_order,
    record_params: { customer_cancellation_reason: 'Seed data example of a cancelled order' }
  )
end
