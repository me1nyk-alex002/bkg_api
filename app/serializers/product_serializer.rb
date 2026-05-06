# frozen_string_literal: true

class ProductSerializer < ApplicationSerializer
  DEFAULT_FIELDS = %i[name description price_cents price_currency active metadata created_at updated_at].freeze

  fields(*DEFAULT_FIELDS)

  view :full do
    # add fields later
  end
end
