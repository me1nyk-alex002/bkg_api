# frozen_string_literal: true

# Thin controller wiring. Keep the controller free of filtering logic — the
# search service owns it. Always pass a `policy_scope`d relation as `scope`.
#
# `filter_params: params` is intentional: BaseSearch permits/whitelists via
# PERMITTED_ATTRIBUTES, so you do not permit filter params in the controller.

# ── HTML / pagy path (view-rendered projects) ──────────────────────────────
class <ResourcesPlural>Controller < ResourcesController
  def index
    search_results = Search::<ResourcesPlural>.call(
      filter_params: params,
      scope: policy_scope(current_organization.<resources_plural>)
    )

    @pagy, @<resources_plural> = pagy(apply_default_order(search_results))
  end
end

# Nested / tab example (record association):
#   @pagy, @<resources_plural> = pagy(
#     Search::<ResourcesPlural>.call(
#       filter_params: params,
#       scope: policy_scope(record.<resources_plural>)
#     ).newest_first
#   )

# ── API path (API-only projects) ───────────────────────────────────────────
# API controllers inherit from Api::V<n>::BaseController and render through
# `collection_response`, which serializes the relation with the given view.
# `scoped_collection` is the base controller's policy-scoped relation; add
# `.includes(...)` to avoid N+1s for the associations the view renders.
#
# `filter_params: params.permit!` is the API convention here — the search
# service still whitelists filter keys via PERMITTED_ATTRIBUTES, so permitting
# everything at the controller is safe (no attribute assignment happens).
class Api::V1::<ResourcesPlural>Controller < Api::V1::BaseController
  def index
    collection_response(
      Search::<ResourcesPlural>.call(
        scope: scoped_collection.includes(:assoc_a, :assoc_b),
        filter_params: params.permit!
      ),
      root: :<resources_plural>,
      view: :index
    )
  end
end
