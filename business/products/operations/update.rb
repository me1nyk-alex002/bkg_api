# frozen_string_literal: true

class Products::Operations::Update < BaseOperation
  def call
    mutate_record_call!
  end
end
