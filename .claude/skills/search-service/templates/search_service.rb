# frozen_string_literal: true

# NATIVE (action_scope) search service — DEFAULT choice.
# Filtering is delegated to `filter_collection`, which chains each present
# `filter_params` key as a scope call on the model. Most `by_*` / `sort_by_*`
# scopes are generated automatically by the action_scope gem and are already
# included in `options_for_search`, so this file usually just exposes them as
# the filter whitelist via PERMITTED_ATTRIBUTES.
#
# Replace:
#   <Model>            -> singular model constant (e.g. Worklog)
#   <ResourcesPlural>  -> plural service name    (e.g. Worklogs)
class Search::<ResourcesPlural> < BaseSearch
  # options_for_search already covers every action_scope-generated scope
  # (basic columns, matches, ranges, associations, sorts). Merge extra keys ONLY
  # for CUSTOM scopes it does not include.
  FORM_OPTIONS = <Model>.options_for_search.merge({
    # Custom scopes only (action_scope can't generate these):
    # by_status: <Model>.statuses.keys,   # enum multi-select handled by a custom scope
    # by_start_at_from: Date.current,     # parsed date-range custom scope
    #
    # Never store a ->(org) { ... } lambda as a value — it leaks a raw Proc when
    # the constant is inspected/merged/logged. Use a static placeholder that
    # matches options_for_search: 'id' for relation/association filters, '*' for
    # other free/dynamic filters.
    # by_custom_relation: 'id'
  }).freeze

  PERMITTED_ATTRIBUTES = FORM_OPTIONS.keys
end
