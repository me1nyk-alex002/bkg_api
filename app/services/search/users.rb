# frozen_string_literal: true

class Search::Users < BaseSearch
  FORM_OPTIONS = {
    by_id: '*',
    by_free_text: '*',
  }.freeze
  PERMITTED_ATTRIBUTES = FORM_OPTIONS.keys

  private

  def advanced_search_extra_params
    {
      match: :word_start
    }
  end
end
