# frozen_string_literal: true

class Products::Operations::Create < BaseOperation
  def call
    build_record
    mutate_record_call!
  end

  private

  def build_record
    @record = Product.new
  end
end
