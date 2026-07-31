# frozen_string_literal: true

class Orders::Operations::Create < BaseOperation
  attr_reader :user

  def call
    build_record
    mutate_record_call!
  end

  private

  def build_record
    @record = Order.new(user: user)
  end

  def assign_attributes
    record_params[:order_items_attributes] = record_params.delete(:order_items)

    super
  end
end
