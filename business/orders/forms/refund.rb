# frozen_string_literal: true

class Orders::Forms::Refund < BaseForm
  REASONS = %w[requested_by_customer duplicate fraudulent].freeze

  PERMITTED_ATTRIBUTES = %i[refund_reason].freeze
  REQUIRED_ATTRIBUTES = %i[refund_reason].freeze

  validates :refund_reason, inclusion: { in: REASONS }, allow_blank: true
  validate :refundable_validation
  validate :payment_completed_validation
  validate :refund_not_in_progress_validation

  private

  def refundable_validation
    errors.add(:record, 'is not refundable') unless record.refundable?
  end

  def payment_completed_validation
    errors.add(:record, 'has no completed payment') if record.payments.completed.where.not(payment_provider_id: nil).none?
  end

  def refund_not_in_progress_validation
    errors.add(:record, 'already has a refund in progress') if record.refunds.pending.exists?
  end
end
