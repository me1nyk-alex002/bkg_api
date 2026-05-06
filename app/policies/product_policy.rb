# frozen_string_literal: true

class ProductPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      Product.all
    end
  end
end
