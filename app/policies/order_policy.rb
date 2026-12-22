# frozen_string_literal: true

class OrderPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope if user.admin?

      scope.where(user: user)
    end
  end

  def cancel?
    user.can?(resource_name, :cancel) { scoped_record? }
  end

  def refund?
    user.can?(resource_name, :refund) { scoped_record? }
  end
end
