# frozen_string_literal: true

class Search::Products < BaseSearch
  PERMITTED_ATTRIBUTES = Product.options_for_search.keys.freeze
end
