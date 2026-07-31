# frozen_string_literal: true

class Search::Orders < BaseSearch
  PERMITTED_ATTRIBUTES = Order.options_for_search.keys.freeze
end
