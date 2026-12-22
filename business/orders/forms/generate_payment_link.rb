# frozen_string_literal: true

class Orders::Forms::GeneratePaymentLink < BaseForm
  validate :status_validation

  private

  def status_validation
    return if record.payable?

    errors.add(:order, 'not payable')
  end
end
