---
name: search-service
description: Scaffold or review a search/filter service for a Rails resource in this ABDI codebase (API-first — most projects are API-only). Use when asked to "add search", "add filters", "create a search service", "filter an index endpoint", or to make a resource's index/collection filterable. Prioritizes native action_scope (DB) filtering; Elasticsearch/Searchkick only for large full-text datasets. Also triggered by "Search::", "filterable index", "by_ scope".
tools: Read, Glob, Grep, Bash, Write, Edit
version: 1.0.0
updated: 2026-07-24
---

# Search Service — Scaffold & Review

Search services live in the **App** layer at `app/services/search/<resources_plural>.rb`
and subclass `BaseSearch` ([infrastructure/base_search.rb](../../../infrastructure/base_search.rb)).
They are the single place index/collection endpoints and analytics services filter collections
(CLAUDE.md: *"Always use search services to filter data in analytics services or index endpoints"*).

**API-first:** most projects are API-only, so a search service is normally just the service
class + controller wiring + spec. There is no HTML filters partial. (If a project does render
HTML, build the filter inputs directly in the view from `current_organization` — the service
never stores view helpers.)

## Two backends — always prefer native

| Backend | When | How BaseSearch picks it |
|---------|------|--------------------------|
| **Native (action_scope + `filter_collection`)** — DEFAULT | Almost always. Standard DB filtering, ranges, sorting, multi-column `LIKE`. | Used unless the model is a Searchkick model. |
| **Advanced (Elasticsearch / Searchkick)** — RARE | Only large datasets needing full-text relevance / misspellings. | `advanced?` → `Searchkick.models.include?(scope.klass)`. |

**Default to native.** Only reach for the advanced variant when the model already
`include Searchable` (Searchkick) or the user explicitly needs full-text search on a
huge table. Elasticsearch is opt-in per model and rarely used here.

## How native search works (the mechanics)

1. **Controller** (thin) calls the service and paginates:
   ```ruby
   search_results = Search::Worklogs.call(filter_params: params, scope: policy_scope(current_organization.worklogs))
   @pagy, @worklogs = pagy(apply_default_order(search_results))
   ```
2. **`BaseSearch#call`** removes blank params, returns `scope` untouched when no filter
   params are present, else runs `scope.filter_collection(permitted_filter_params.except(:order_by)).order(...)`.
3. **`permitted_filter_params`** slices `params` down to `PERMITTED_ATTRIBUTES` — this is
   the whitelist, so controllers do **not** permit filter params themselves.
4. **`filter_collection`** (`Readymade::Model::Filterable`, on `ApplicationRecord`) chains
   each present `key => value` as `scope.send(key, value)`. So **every filter param key
   must be the name of a scope on the model.**
5. **`action_scope` gem** auto-generates most of those scopes from the model's columns and
   associations — you rarely write them by hand.

## The action_scope gem (auto-generated scopes)

Declare it in the **Data** model. Put associations **inside** the `action_scope do ... end`
block so scopes are generated for them:

```ruby
class Worklog < ApplicationRecord
  include Filterable            # brings in filter_collection
  # ApplicationRecord already `include ActionScope`

  enum kind: { tracked: 0, planned: 10, required: 20 }

  action_scope do              # alias: action_scopes
    belongs_to :user
    belongs_to :organization
    belongs_to :project, optional: true
  end
end
```

Generated scopes (all chainable through `filter_collection`):

| Kind | Scope | Example |
|------|-------|---------|
| Basic (every column) | `by_<column>` | `by_status`, `by_kind` |
| Text match (string/text) | `by_<column>_match` | `by_name_match("john")` — `LIKE %john%` |
| Range (numeric/date/datetime) | `by_<col>_gt/gte/lt/lte` | `by_age_gte(18)` |
| Association (belongs_to / has_many / **HABTM**) | `by_<assoc_singularized>` | `by_user(id)`; `has_and_belongs_to_many :projects` → `by_project(id)` — keyed to the assoc primary key; appears in `options_for_search` as `"id"` |
| Multi-column search | `by_search_query` | `by_search_query("term")` across searchable columns |
| Sorting | `sort_by_<col>('asc'\|'desc')`, `sorted_by(col, dir)` | `sort_by_created_at('desc')` |

**Introspection:** `Model.options_for_search` (alias `action_scope_options`) returns a hash
of all generated scopes → types (enum columns return their keys; association scopes return
`"id"`). This is the base of every `FORM_OPTIONS` constant. Sort params (`sort_by_*`) are
included, flow through `filter_collection` as scope calls, and the controller's
`apply_default_order` skips the default order when any `sort_by_*` param is present.

**Rule (CLAUDE.md):** *Do not hand-write scopes for basic filtering (`by_status`, `by_user`, …)
— rely on action_scope.* This includes **association scopes**: when `action_scope` is declared
and the relation is inside the block, action_scope already generates `by_<assoc_singularized>`
(e.g. `by_project` for `has_and_belongs_to_many :projects`). **Never** hand-write a redundant
`scope :by_project, ->(id) { joins(:projects).where(projects: { id: id }) }` — it duplicates the
generated scope and is already present in `options_for_search`.

Only add a **custom scope** on the model when action_scope genuinely can't express it:
JSONB/`store_accessor` fields, joins with extra conditions, date strings that need parsing,
enum multi-select, `without_*` problem filters, etc. (See `Worklog#by_start_at_from`,
`Project#by_manager` for examples.)

## Mode 1 — Scaffold a native search service (default)

### Step 1 — Gather intent
Resource (model) name, and which filters/sorts the endpoint needs. If unclear, inspect the model.

### Step 2 — Inspect the model
```bash
cat data/<resource_singular>.rb        # columns, enums, associations, custom scopes
```
Confirm `action_scope`/`action_scopes` is declared with associations inside the block.
If the model lacks `include Filterable`, note it (it comes via `ApplicationRecord`).

### Step 3 — Add custom scopes only if needed
For filters action_scope can't generate (JSONB, parsed dates, joins, enum multi, `without_*`),
add plain scopes to the **Data** model. Keep them free of business logic. Do **not** add scopes
action_scope already generates (basic columns, associations — see the Rule above).

### Step 4 — Generate the service
Copy [templates/search_service.rb](templates/search_service.rb) to
`app/services/search/<resources_plural>.rb`. Replace `<Model>` / `<ResourcesPlural>`.
- `FORM_OPTIONS` = `<Model>.options_for_search` (merge extra keys only for **custom** scopes that
  `options_for_search` does not already include). Everything action_scope generates — including
  association scopes — is already present, so you rarely merge anything.
- `PERMITTED_ATTRIBUTES = FORM_OPTIONS.keys` (always) — this is the filter whitelist and the
  only thing the API path needs.
- **Never store a `Proc`/`->(org) { ... }` lambda as a `FORM_OPTIONS` value.** The constant is a
  static, serializable map — a lambda leaks a raw `Proc` when the constant is inspected, merged,
  or logged (e.g. `{ by_project: #<Proc:0x... (lambda)> }`). When you must add a key for a custom
  scope, use a static placeholder value matching how `options_for_search` represents that kind of
  scope: `'id'` for relation/association filters (e.g. `by_organization: "id"`), `'*'` for other
  free/dynamic filters.

### Step 5 — Wire the controller (thin)
Use [templates/controller_index_snippet.rb](templates/controller_index_snippet.rb). Do **not**
permit/filter in the controller — the service whitelists via `PERMITTED_ATTRIBUTES`. Rendering
(serializer / view) stays in the controller. Two shapes depending on the project:

- **API controller (API-only projects — the common case):** inherit from `Api::V<n>::BaseController`
  and render through `collection_response(..., root:, view:)`. Pass the base controller's
  `scoped_collection` (already policy-scoped) as `scope`, adding `.includes(...)` for the
  associations the `view` renders (avoids N+1s), and `filter_params: params.permit!`. The
  `params.permit!` is the API convention here — safe because the service still whitelists filter
  keys and no attribute assignment happens.

  ```ruby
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
  ```

- **HTML / pagy controller:** pass `filter_params: params` and a `policy_scope`d relation, then
  `pagy(apply_default_order(search_results))`.

### Step 6 — Spec
Copy [templates/search_service_spec.rb](templates/search_service_spec.rb) to
`spec/services/search/<resources_plural>_spec.rb`. One "no params returns scope" case + one
matching-filter case. Use FactoryBot, no hardcoded values.

### Step 7 — MetadataController
If a `MetadataController` exists (currently it does not in this repo), update it with the new
filters (CLAUDE.md requirement). Skip if absent.

## Mode 2 — Advanced (Elasticsearch) service — only when required

Prerequisites on the **Data** model (see `data/project.rb`): `include Searchable`, a
`SEARCH_PARAMS` constant, and a `search_fields` method listing indexed fields.

Then copy [templates/search_service_advanced.rb](templates/search_service_advanced.rb):
- `ADVANCED_SEARCH_FORM_OPTIONS` — filters that map to Elasticsearch `where:` (via
  `advanced_search_filter_params`, keyed by **indexed field names**, not SQL columns).
- `advanced_search_extra_params` — Searchkick options (e.g. `{ match: :text_middle }`).
- `query` filter param is the free-text query (defaults to `'*'`).
- Native SQL scopes in `FORM_OPTIONS` still apply — Searchkick narrows ids, then
  `scope_results` re-applies `filter_collection` on the DB relation.

## Mode 3 — Review an existing search service

Check: (1) native path used unless Searchkick is genuinely needed; (2) `PERMITTED_ATTRIBUTES
= FORM_OPTIONS.keys`; (3) no filtering/permit logic leaked into the controller; (4) filter
keys correspond to real model scopes (action_scope-generated or custom); (5) no hand-written
scopes that action_scope already provides (basic columns **or** associations); (6) any custom
scope lives in the Data model and carries no business logic; (7) **no `Proc`/`->(org)` lambda
values in `FORM_OPTIONS`** — any manually added key uses a static placeholder (`'id'` for
relation/association filters, `'*'` otherwise).

## Report
List every file created/edited with its path. Do not add files beyond what was asked, and do
not write documentation `.md` files.
