# frozen_string_literal: true

# ADVANCED (Elasticsearch / Searchkick) search service — use ONLY when the
# model is registered with Searchkick (`include Searchable`). Reserve this for
# large datasets that need full-text relevance/misspellings. Prefer the native
# action_scope service (search_service.rb) for everything else.
#
# BaseSearch#advanced? returns true automatically when Searchkick.models
# includes the scope class, so this file just supplies the Elasticsearch params.
#
# Replace:
#   <Model>            -> singular model constant (e.g. Project)
#   <ResourcesPlural>  -> plural service name    (e.g. Projects)
class Search::<ResourcesPlural> < BaseSearch
  # Filters that map to Elasticsearch `where` conditions rather than SQL scopes.
  # Store only a static placeholder value — never a ->(org) lambda (it leaks a raw
  # Proc when the constant is inspected/merged/logged). Use 'id' for relation/
  # association filters, '*' for other free/dynamic filters.
  ADVANCED_SEARCH_FORM_OPTIONS = {
    # by_all_technologies: 'id'
  }.freeze

  FORM_OPTIONS = <Model>.options_for_search.merge(ADVANCED_SEARCH_FORM_OPTIONS).merge({
    # Native SQL scopes still apply after ES narrows the ids (scope_results):
    # by_status: <Model>.statuses.keys,
    query: '*'
  }).freeze

  PERMITTED_ATTRIBUTES = FORM_OPTIONS.keys

  private

  # Passed straight into Searchkick.search (e.g. match strategy).
  def advanced_search_extra_params
    { match: :text_middle }
  end

  # Translated to the Elasticsearch `where:` clause. Keys are the indexed
  # fields from the model's `search_fields`, not SQL columns.
  def advanced_search_filter_params
    {
      # technology_ids: { all: Array.wrap(filter_params[:by_all_technologies]).select(&:present?) }
    }
  end
end
