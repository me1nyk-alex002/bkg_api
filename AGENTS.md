# bkg_api — Agent Instructions

## Project & domain

bkg_api is a simple e-commerce backend: a store with products, a cart, and orders. It exists as a
Professional Development Plan (PDP) project, so scope is intentionally minimal — it is not a
production storefront. The two end-to-end learning goals for this project are:

1. Hands-on Stripe integration: payments, webhooks, and refunds.
2. OpenGraph integration: generating social preview links for products.

Architecture follows the ABDI pattern (App / Business / Data / Infrastructure) via the `readymade`
gem — see business domains under `business/` (`orders`, `order_items`, `products`, `users`).

## Routing

```yml
jira: TODO(jira)
confluence: TODO(confluence)
figma: TODO(figma)
observer: TODO(observer)
frontend_repo: TODO(frontend_repo)
backend_repo: TODO(backend_repo)
staging: TODO(staging)
production: TODO(production)
```

## Build & test

No overrides — use the `validate-implementation` skill defaults (rubocop, rspec for touched
modules, acceptance/ABDI/secret checks).

## Project-specific rules

- Stripe integration (payments, webhooks, refunds) is a primary learning objective of this
  project — implement it thoroughly rather than stubbing it out, but keep all keys/secrets out of
  code (see Boundaries).
- OpenGraph tags/links for products are a primary learning objective — implement real metadata
  generation, not placeholders.
- The current README.md content is placeholder/example text carried over from a template; do not
  treat it as authoritative about the domain — this file is.

## Boundaries

- Never commit or hardcode Stripe API keys, webhook signing secrets, or any other payment
  credentials; they must come from Rails credentials/ENV only.
- Do not implement logic that bypasses Stripe webhook signature verification.
- No production deploys, server access, or auto-opened PRs — enforced project-wide already via
  `.claude/instructions/workflow.md` (hard limits §E); this project has no additional exceptions.
- Payment and order state transitions (e.g. refund flows) must go through business Operations —
  never mutate order/payment status directly from controllers or models.

## DoD / quality bar

- Stripe webhook handlers must be idempotent and verify signatures before processing.
- Payment/refund code paths must have spec coverage for both success and failure (declined,
  webhook signature mismatch, refund failure) cases.
- OpenGraph metadata must degrade gracefully (no broken/empty tags) when product data is
  incomplete.
- Otherwise, follow the DoD already defined by the `validate-implementation` skill.

## Shared technology rules

Technology-wide rules (Ruby/Rails conventions, ABDI layering, business operation conventions,
etc.) are synced from `ai_infrastructure` into `.claude/CLAUDE.md` and regenerated on every sync —
do not duplicate them here. They are imported automatically via the root `CLAUDE.md`.
