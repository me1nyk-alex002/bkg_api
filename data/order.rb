# frozen_string_literal: true

class Order < ApplicationRecord
  action_scope

  enum :status, { cancelled: -10, pending: 0, completed: 10 }

  before_validation :assign_uuid, on: :create

  belongs_to :user

  has_many :order_items
  has_many :products, through: :order_items

  accepts_nested_attributes_for :order_items

  private

  def assign_uuid
    self.uuid ||= SecureRandom.uuid
  end
end
