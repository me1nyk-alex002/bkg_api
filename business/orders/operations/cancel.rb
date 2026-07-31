# frozen_string_literal: true

class Orders::Operations::Cancel < BaseOperation
  def call
    patch_params
    mutate_record_call!
  end

  private

  def patch_params
    record_params[:status] = :cancelled
  end

  def assign_attributes
    record_params[:metadata] = record.metadata.merge(
      customer_cancellation_reason: record_params.delete(:customer_cancellation_reason)
    )

    super
  end
end
