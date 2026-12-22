# frozen_string_literal: true

class Order < ApplicationRecord
  action_scope

  after_touch :recalculate!

  PAYABLE_STATUSES = %w[pending].freeze
  REFUNDABLE_STATUSES = %w[completed].freeze

  enum :status, { cancelled: -10, pending: 0, completed: 10, refunded: 20 }

  store_accessor :details, :refund_reason

  before_validation :assign_uuid, on: :create

  belongs_to :user

  has_many :order_items
  has_many :products, through: :order_items

  has_many :payments, -> { payment }, class_name: 'FinancialTransaction'
  has_many :refunds, -> { refund }, class_name: 'FinancialTransaction'

  accepts_nested_attributes_for :order_items

  def payable?
    status.in?(PAYABLE_STATUSES)
  end

  def refundable?
    status.in?(REFUNDABLE_STATUSES)
  end

  private

  def recalculate!
    Orders::Actions::Recalculate.call(record: self)
  end

  def assign_uuid
    self.uuid ||= SecureRandom.uuid
  end
end
