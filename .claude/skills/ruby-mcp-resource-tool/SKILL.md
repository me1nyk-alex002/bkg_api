---
name: ruby-mcp-resource-tool
description: >-
  End-to-end skill for setting up a Model Context Protocol (MCP) HTTP server with OAuth 2.1
  authentication on any Ruby on Rails project (ABDI architecture), and for creating/reviewing
  MCP tools. Ships copy-paste templates for bin/mcp-http-server, the app/mcp server, transport,
  middleware, auth, tool base classes, and a hand-rolled OAuth authorization server (no external
  OAuth gem): data models, migration, business operations/forms/actions, controllers, views,
  routes, plus deploy templates (systemd, Capistrano, nginx). Also covers list, entity, and
  analytics tool shapes with safe serialization and policy/search-service usage.
version: 1.0.0
updated: 2026-07-24
---

# Ruby MCP Resource Tool & Server Skill

This skill does two things:

1. **Stand up an MCP HTTP server with OAuth 2.1** on a Rails project from scratch — the Rack server, the `app/mcp` runtime, and a hand-rolled OAuth authorization server (no Doorkeeper / no external OAuth gem). Users authenticate **in the browser** and clients connect with just a URL.
2. **Author MCP tools** — list, entity, and analytics shapes — with safe serialization and correct Pundit/search-service usage.

All file templates live in `templates/` next to this file. Paths under `templates/` mirror where each file goes in the project (e.g. `templates/app/mcp/mcp.rb` → `app/mcp/mcp.rb`). OAuth files are grouped under `templates/oauth/` and deploy files under `templates/deploy/`.

> **When to use:** "set up MCP on this project", "add an MCP server", "add OAuth to the MCP server", "connect Claude to our MCP", or "add/review an MCP tool".

---

## Placeholders to replace in every template

| Placeholder | Meaning | Example |
|---|---|---|
| `APP_NAME` | MCP server name (server.rb, systemd, banner) | `observer` |
| `YOUR_DOMAIN` | public production host | `sirko.chervona-ruta.xyz` |
| `User` / `Current` / `organization` | your user model, `CurrentAttributes` class, and org association | adapt to the app |

The MCP resource URL is `https://YOUR_DOMAIN/mcp`; the authorization server is the Rails app at `https://YOUR_DOMAIN`.

---

## Architecture (how the pieces fit)

- **Resource Server (RS):** `bin/mcp-http-server` — a standalone Rack app (default port 9393) that boots the full Rails env, routes via `Mcp::Transports::StandardHttpTransport`, validates the OAuth bearer token in `authenticate`, and serves Protected Resource Metadata.
- **Authorization Server (AS):** the Rails web app — hand-rolled `/oauth/*` endpoints + `/.well-known/oauth-authorization-server`. Reuses the app's existing browser login (e.g. Devise/Google) for the consent step.
- **Same origin in production:** nginx serves the Rails app and proxies `/mcp` → `127.0.0.1:9393`. One TLS cert, no cross-origin CORS.
- **Standards:** OAuth 2.1 + PKCE (S256), RFC 7591 Dynamic Client Registration, RFC 8707 resource/audience binding, RFC 9728 Protected Resource Metadata, RFC 8414 Authorization Server Metadata.

Flow: client `POST /mcp` with no token → `401` + `WWW-Authenticate` → client reads PRM → reads AS metadata → registers (DCR) → browser login + consent → PKCE code → token → `POST /mcp` with `Authorization: Bearer …`.

---

## Prerequisites

- **Gems:** `mcp`, `rack-cors`, `rackup` (RS); `readymade` if using ABDI operations/forms/actions; `blueprinter` (or similar) for serializers; a browser auth solution (e.g. `devise`) and `pundit` for tool authorization.
- **`Current`** — an `ActiveSupport::CurrentAttributes` class with `user` and `organization` (the templates read/write `Current.user` / `Current.organization`).
- **A `User` model** with an `organization` association (adapt names as needed).
- **Rails encryption configured** (`config.active_record.encryption` / `RAILS_MASTER_KEY`) — used by `encrypts :secret` on `OauthClient`.
- **Per model exposed as a tool:** a Pundit policy (`<Model>Policy` + `Policy::Scope`), a Blueprinter serializer, and (for list/analytics) a search service `Search::<Plural>` exposing `FORM_OPTIONS` and `.call(scope:, filter_params:)`.

ABDI note: templates use `BaseOperation`/`BaseForm`/`BaseAction` (Readymade). On a non-ABDI app, either add thin equivalents or inline the logic in the controllers — the OAuth flow itself is framework-agnostic.

**API-only note:** the OAuth templates assume a view/session/browser-login surface for the consent step. If this is an **API-only** Rails app (no views/session), that one surface must be hand-built — **confirm with the developer** and follow "API-only Rails projects" in Part B.

---

## Part A — Stand up the MCP server

1. **Gems:** add `mcp`, `rack-cors`, `rackup` to the Gemfile; `bundle install`.
2. **Copy the runtime** (from `templates/`, replace `APP_NAME`):
   - `bin/mcp-http-server` → `chmod +x bin/mcp-http-server`
   - `config/initializers/mcp.rb` (Zeitwerk ignores `app/mcp`, then requires it)
   - `app/mcp/mcp.rb` (namespace, `Mcp::Configuration`, thread-local context)
   - `app/mcp/server.rb` (`Mcp::Server < MCP::Server`; register tools in `build_tools`)
   - `app/mcp/transports/standard_http_transport.rb`
   - `app/mcp/middleware/connection_management.rb`
   - `app/mcp/auth/permission_checker.rb`
   - `app/mcp/errors/base_error.rb`
   - `app/mcp/tools/{base_tool,base_entity,base_resource,base_analytic}.rb`
3. **`Current`** — ensure a `Current` `CurrentAttributes` class exists with `user`/`organization` (and set `organization` from `user=` if that's your convention).
4. **Config paths** — if `app/mcp` isn't eager-loaded, add it (the initializer handles autoload-ignore + manual require; also add to `config.eager_load_paths` if your app eager loads).
5. `.env` — copy vars from `templates/.env.mcp.example`.

At this point the server boots but **every MCP call needs a token** — set up OAuth next.

---

## Part B — Add the OAuth authorization server (hand-rolled, no gem)

1. **Data models** (`templates/oauth/data/*` → `data/` or `app/models/`): `oauth_client.rb`, `oauth_grant.rb`, `oauth_access_token.rb`.
2. **Migration:** copy `templates/oauth/migrate/xxxxxxxxxxxxxx_create_oauth_tables.rb` → `db/migrate/<timestamp>_create_oauth_tables.rb`, then `rails db:migrate`.
3. **Business layer** (`templates/oauth/business/oauth/*` → `business/oauth/`):
   - `token_generator.rb`
   - `forms/{register_client,authorize,exchange_token,refresh_token}.rb`
   - `operations/{register_client,authorize,exchange_token,refresh_token,validate_access_token,revoke_token}.rb`
   - `actions/{build_authorization_server_metadata,build_protected_resource_metadata}.rb`
4. **Controllers** (`templates/oauth/app/controllers/*` → `app/controllers/`): `oauth/{api,tokens,clients,revocations,authorizations}_controller.rb` and `well_known/authorization_server_metadata_controller.rb`.
   - `Oauth::AuthorizationsController` inherits `ApplicationController` to reuse your login — adjust the parent / `authenticate_user!` to your auth.
5. **Views** (`templates/oauth/app/views/*`): `layouts/oauth.html.slim`, `oauth/authorizations/{new,error}.html.slim`. Restyle to your design system.
6. **Routes:** merge `templates/oauth/routes.oauth.rb` into `config/routes.rb`.
7. **Env:** set `MCP_CANONICAL_URI`, `MCP_AUTHORIZATION_SERVER_URL`, `MCP_ALLOW_LEGACY_TOKEN` (see `.env.mcp.example`).
8. The RS already enforces OAuth: `bin/mcp-http-server#authenticate` calls `Oauth::Operations::ValidateAccessToken`, and the transport returns `401`/`403` with `WWW-Authenticate`, and serves PRM.

**Security invariants baked into the templates (keep them):** PKCE S256 only; single-use auth codes with ≤60s TTL; exact `redirect_uri` match; HTTPS-or-loopback redirect URIs; tokens stored as SHA-256 digests; constant-time comparison; audience (`resource`) binding with trailing-slash normalization; `iss` in the authorization response.

### API-only Rails projects — build the browser consent frontend yourself

**First, confirm with the developer whether this is an API-only Rails app** (`config.api_only = true`, controllers inherit `ActionController::API`, no view layer, no cookie/session middleware, browser login often absent). Ask explicitly before proceeding — do not assume. The rest of this note applies **only** if they confirm API-only.

OAuth 2.1's authorization-code flow requires a **browser page** where a human logs in and approves consent (`GET/POST /oauth/authorize`). Every MCP client (Claude Code/Desktop/mobile) drives this browser step — there is no way around it. An API-only app cannot render that page out of the box (no views, no session, no browser login), so **the developer must build this one frontend surface themselves.** Everything else in this skill is reused unchanged.

**Reuse as-is (no UI needed — these are already JSON/machine layers):**
- The MCP resource server (`bin/mcp-http-server`) and the whole `app/mcp` runtime.
- Discovery (`/.well-known/*`), `/oauth/token`, `/oauth/register`, `/oauth/revoke` — switch `Oauth::ApiController` from `ActionController::Base` to `ActionController::API` if preferred.
- The entire business layer: models, migration, `Oauth::TokenGenerator`, all forms, all operations, and both metadata actions. **`Oauth::Operations::Authorize` is UI-agnostic** — it takes `user:`, `params:`, `issuer:` and returns the redirect URL + single-use code, with all PKCE / redirect-uri / resource / single-use checks inside it.

**What the developer builds (the only new part):** a browser-facing authorize endpoint whose sole added responsibilities are **(1) authenticate the human in the browser** and **(2) render a consent page**. Once it has a `current_user`, it hands off to the reused `Oauth::Operations::Authorize` exactly like the template controller does. Recommended shape (the "minimal, stateless" Option 1):

- Render a **self-contained HTML form** (plain ERB is fine — no Slim/asset pipeline required) that shows consent and collects credentials, with the OAuth params (`client_id`, `redirect_uri`, `response_type`, `scope`, `state`, `code_challenge`, `code_challenge_method`, `resource`) as hidden fields.
- On POST, authenticate **inline** — verify `User.find_by(email:)&.valid_password?(...)` (works with `has_secure_password` or Devise `database_authenticatable`), or bounce through OmniAuth (Google) and return. No session/cookie middleware is needed if login + consent happen in one POST; `skip_forgery_protection` is acceptable there since credentials are entered fresh each time.
- On success, call `Oauth::Operations::Authorize.call(user:, params:, issuer: request.base_url)` and `redirect_to operation.data[:redirect_uri], allow_other_host: true`.

**Do not reimplement the security logic** — PKCE, single-use codes, redirect/resource validation, and code issuance all stay in `Oauth::Operations::Authorize`. The developer only adds human-authentication + HTML around it.

**UX caveat to communicate:** with no ambient web session, the user enters credentials (or uses Google) **each time they authorize a new MCP client**. The issued token is still long-lived, so it's a once-per-client cost, not per-request. If they want a one-click "already logged in" experience, they must add back cookie/session middleware and a real login — a larger web surface and a policy decision for them to make.

---

## Part C — Author MCP tools

Three shapes. After creating a tool, register it in `Mcp::Server#build_tools`.

### 1. Research the model
- Model in `data/<model>.rb`; columns in `db/schema.rb`; search service in `app/services/search/<plural>.rb`; associations to eager-load.
- **Analytics only:** find the controller that already renders this view. Copy its `authorize`/`policy_scope` action, the relation it scopes before filtering, its search service, and its `Analytics::*` service. Don't invent a new strategy.

### 2. Create the tool
- **Entity** → `app/mcp/tools/get_<singular>_tool.rb` < `Mcp::Tools::BaseEntity` (template: `templates/examples/tools/get_user_tool.rb`)
- **List** → `app/mcp/tools/list_<plural>_tool.rb` < `Mcp::Tools::BaseResource` (template: `templates/examples/tools/list_users_tool.rb`)
- **Analytics** → `app/mcp/tools/get_<name>_analytics_tool.rb` < `Mcp::Tools::BaseAnalytic` (template: `templates/examples/tools/get_tech_debt_analytics_tool.rb`)
- Always call `init_mcp_input_schema`.

### 3. Serializers (list/entity only)
- Base: `app/serializers/<singular>_serializer.rb` — safe fields only (template: `templates/examples/serializers/user_serializer_base.rb`).
- MCP: `app/mcp/serializers/<singular>_serializer.rb` < base serializer (template: `templates/examples/serializers/user_serializer_mcp.rb`).
- Analytics tools need **no serializer** — the response is the analytics service's hash.

### The BaseAnalytic pattern
`Mcp::Tools::BaseAnalytic` authorizes → filters → aggregates (like an analytics controller), instead of serializing records. Inside `call`:
1. `permission_checker.can?(record_class, policy_action)` — class-level authorization (default `:read_stats`)
2. `search_class.call(scope: base_scope, filter_params: ...)` — same search filtering as the list tool/controller
3. `analytics_class.call(records: ...).to_h` — return the hash via `success_response`

`base_scope` defaults to `permission_checker.scoped_records(record_class)`. Override it when the controller narrows the relation **before** the policy scope, going through `permission_checker.policy_scope(relation)` (not `scoped_records`, which only accepts a bare class):

```ruby
def base_scope
  permission_checker.policy_scope(record_class.tech_debt.where(project: organization.projects))
end
```

### Field inclusion rules
| Column | Include? | Reason |
|---|---|---|
| id, business data, timestamps, enums, FK ids | ✅ | safe |
| tokens / passwords / secrets | ❌ | sensitive |
| external ids (github_id, …) | ❌ | leakage |
| internal jsonb configs (`details`) | ❌ | sensitive |

---

## Part D — Run locally

Two processes (no nginx locally):

| Role | Process | URL |
|---|---|---|
| Authorization server (login/consent, `/oauth/*`) | `rails s -p 3000` | `http://localhost:3000` |
| MCP resource server | `bin/mcp-http-server` | `http://localhost:9393` |

Defaults already point `MCP_CANONICAL_URI=http://localhost:9393` and `MCP_AUTHORIZATION_SERVER_URL=http://localhost:3000`. Loopback HTTP redirect URIs are accepted, so OAuth works over plain HTTP. Point the client at `http://localhost:9393`.

---

## Part E — Deploy to production

1. **Migration** runs via `deploy:migrate` (ensure `capistrano/rails` + `migration_role` are set).
2. **systemd:** copy `templates/deploy/lib/capistrano/{tasks/mcp.rake,templates/mcp-http-server.service.erb}` (replace `APP_NAME`, `YOUR_DOMAIN`). Run `cap production mcp:setup_systemd` then `cap production mcp:start`. Hook `restart_mcp` `after :finishing` in `config/deploy.rb` so deploys restart the RS.
   - **Env changes** to the unit require re-rendering: `cap production mcp:setup_systemd && cap production mcp:restart` (a plain deploy's `restart_mcp` reuses the old unit file).
3. **nginx:** merge `templates/deploy/nginx.mcp.conf` into the site's `server {}`. Three additions:
   - `location /mcp` → `127.0.0.1:9393` (trailing slash strips the prefix; also serves PRM).
   - `location = /.well-known/oauth-authorization-server` → Rails. **Critical gotcha:** an existing `location ^~ /.well-known/` (ACME) will otherwise shadow it and return a bare nginx 404, breaking discovery. Exact `=` outranks `^~`, so ACME is unaffected.
   - `location ^~ /oauth/` → Rails, **public** (remote clients like claude.ai/mobile aren't on any office allowlist). Omit to keep OAuth restricted to whatever `location /` allows.
   - `sudo nginx -t && sudo systemctl reload nginx`.

### Verify (prod or local)
```bash
curl -i -X POST https://YOUR_DOMAIN/mcp -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'      # → 401 + WWW-Authenticate
curl https://YOUR_DOMAIN/mcp/.well-known/oauth-protected-resource        # → JSON
curl https://YOUR_DOMAIN/.well-known/oauth-authorization-server          # → JSON (NOT nginx 404 HTML)
```

---

## Part F — Connect a client

- **Claude Code:** `claude mcp add --transport http APP_NAME https://YOUR_DOMAIN/mcp`, then `/mcp → APP_NAME → Authenticate`.
- **Claude Desktop:** Settings → Connectors → Add custom connector → `https://YOUR_DOMAIN/mcp` → Connect (needs paid plan + HTTPS). Fallback: `mcp-remote` in `claude_desktop_config.json`.
- **claude.ai / mobile:** add as an **account-level** connector in claude.ai settings (syncs to all devices; requires the public URL and `/oauth/*` reachable — see nginx step).
- **Any MCP client:** just the URL, if it supports OAuth 2.1 + PKCE + RFC 9728 discovery + DCR.

---

## Checklists

### Server + OAuth setup
- [ ] Gems added (`mcp`, `rack-cors`, `rackup`; readymade/blueprinter/pundit as needed)
- [ ] `bin/mcp-http-server` copied + executable; `config/initializers/mcp.rb` added
- [ ] `app/mcp` runtime + tool base classes copied; `Mcp::Server` names your app
- [ ] `Current` has `user`/`organization`
- [ ] OAuth models + migration applied; Rails encryption configured
- [ ] `business/oauth` operations/forms/actions + controllers + views + routes added
- [ ] `MCP_CANONICAL_URI` / `MCP_AUTHORIZATION_SERVER_URL` set and identical to the public URL
- [ ] `curl` checks return JSON (401 on `/mcp`, JSON on both discovery docs)

### Per tool
- [ ] Correct base class + `record_class`; `init_mcp_input_schema` called
- [ ] List: `filter_records_includes` + correct plural response key; search service exists
- [ ] Analytics: `record_class`/`search_class`/`analytics_class` set; `policy_action` + `base_scope` overridden if the controller differs; no serializer
- [ ] Serializer exposes only safe fields (list/entity)
- [ ] Registered in `Mcp::Server#build_tools`
- [ ] Tested (filters / id / no-args); permission-denied path checked

---

## Common issues & solutions

| Issue | Solution |
|---|---|
| `HTTP 404 … Unrecognized token '<'` during auth (HTML body) | An OAuth endpoint returns HTML. Check **which**: if `/.well-known/oauth-authorization-server` is an **nginx** 404, an `^~ /.well-known/` block shadows it — add the exact-match location (Part E). If it's a **Rails** 404, the route/code isn't deployed. |
| Token works then "rejected on reconnect" (403) | Audience mismatch. `MCP_CANONICAL_URI` must equal the URL the client connects to; templates normalize a trailing slash, but the host/scheme must match exactly. |
| `/mcp` POST 404s | nginx isn't stripping the prefix — use `proxy_pass http://mcp_http_server/;` (trailing slash). The transport also accepts `/mcp` as a fallback. |
| Remote clients (mobile/claude.ai) fail but office works | `/oauth/*` is behind an IP allowlist — make `location ^~ /oauth/` public (Part E). |
| `MCP_HTTP_HOST` ignored | Ensure `mcp.rb` reads `ENV.fetch('MCP_HTTP_HOST', 'localhost')` (not a stray key). |
| RS runs old code after deploy | The Rack server loads code at boot — restart it (`cap … mcp:restart` / hook `restart_mcp`). |
| Env var change not applied | Re-render the unit: `cap … mcp:setup_systemd && cap … mcp:restart`. |
| Tool not appearing | Register in `Mcp::Server#build_tools`. |
| Sensitive data exposed | Remove fields from the serializer. |
| Analytics tool wrong scope | Override `base_scope` via `permission_checker.policy_scope(relation)`. |

---

## Example prompts
- "Set up an MCP server with OAuth on this Rails app using the ruby-mcp-resource-tool templates."
- "Add the OAuth authorization server to our existing MCP server."
- "Create an MCP list and entity tool for the `technology` model."
- "Create an MCP analytics tool for tech debt, mirroring TechDebtController."
- "Fix the nginx config so OAuth discovery works in production."

---

This skill ships battle-tested templates plus the workflow to wire them up. Use it to bootstrap MCP + OAuth on a new Rails project, extend an existing MCP server, or add/review individual tools.
