# frozen_string_literal: true

class Orders::Actions::Recalculate < BaseAction
  attr_reader :record

  def call
    record.assign_attributes(amount_due:, amount_paid:, status:, amount_refunded:)
    record.save! if record.changed?

    response(:success, record:)
  end

  private

  def total_amount
    record.order_items.joins(:product).sum('order_items.quantity * products.price')
  end

  def amount_paid
    @amount_paid ||= record.payments.completed.sum(:amount)
  end

  def amount_refunded
    @amount_refunded ||= record.refunds.completed.sum(:amount).abs
  end

  def amount_due
    @amount_due ||= total_amount - amount_paid
  end

  def status
    return record.status if record.cancelled?

    if fully_refunded?
      :refunded
    elsif fully_paid?
      :completed
    else
      :pending
    end
  end

  def fully_refunded?
    amount_paid.positive? && amount_refunded >= amount_paid
  end

  def fully_paid?
    amount_paid.positive? && !amount_due.positive?
  end
end
