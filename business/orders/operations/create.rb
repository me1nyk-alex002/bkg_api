# frozen_string_literal: true

class Orders::Operations::Create < BaseOperation
  attr_reader :user

  def call
    build_record
    mutate_record_call! do
      recalculate_record
      success(record:)
    end
  end

  private

  def recalculate_record
    Orders::Actions::Recalculate.call(record:)
  end

  def build_record
    @record = Order.new(user: user)
  end

  def assign_attributes
    record_params[:order_items_attributes] = record_params.delete(:order_items)

    super
  end
end
