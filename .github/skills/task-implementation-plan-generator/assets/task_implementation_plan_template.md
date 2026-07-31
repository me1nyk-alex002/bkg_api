# Task Implementation Plan — {Feature Name}

> **Ticket/DFA:** [link]
> **Estimated effort:** X days

---

## 0. Pre-implementation Checklist

- [ ] DFA reviewed and approved (if applicable)
- [ ] DB schema changes identified
- [ ] No ambiguous requirements (raise questions before starting)

---

## 1. Database / Migrations

> Follow database instructions: 4NF, business naming, `_at` / `_id` / `_by_id` / `_count` suffixes, enums as integer-backed hash with step 10, encrypted credentials fields.

- [ ] Create migration: `{migration_name}`
  ```ruby
  # Example:
  add_column :table_name, :column_name, :type, null: false
  add_index  :table_name, :column_name
  ```
- [ ] Update `db/schema.rb` (auto-generated, verify after `rails db:migrate`)

---

## 2. Data Layer (`data/`)

> Zero business logic. Only persistence validations, no scopes for basic filtering (by_status etc.).

- [ ] Create / update `data/{model}.rb`
  - Fields: `field_name:type`
  - Validations: presence, uniqueness, format (persistence only)
  - Encrypted fields: `encrypts :field_name` (for credentials/tokens)
  - Enum (integer-backed, step 10):
    ```ruby
    enum status: { pending: 10, active: 20, archived: 30 }
    ```
  - No callbacks with business logic (business logic lives in `business/`)

---

## 3. Infrastructure Layer (`infrastructure/`)

> Base classes, third-party API clients, non-business utilities.

- [ ] Create / update `infrastructure/{client_or_concern}.rb`
  - Responsibility: (e.g., wraps Faraday, handles auth headers)
  - Raises typed error on non-2xx: `{Client}::Error`

---

## 4. Business Layer (`business/`)

> Entry points: Operations. Building blocks: Actions. Input validation: Forms.
> Namespace pattern: `Domain::Operations|Actions|Forms::Verb`

### 4.1 Forms

- [ ] Create `{Domain}::Forms::{Verb}` (`infrastructure/base_form.rb`)
  - Validates: `field` (required/optional, type, range, format)

### 4.2 Actions

- [ ] Create `{Domain}::Actions::{Verb}` (`infrastructure/base_action.rb`)
  - Single responsibility; callable only from an Operation
  - No direct `save` / `update` outside of Data objects

### 4.3 Operations

- [ ] Create `{Domain}::Operations::{Verb}` (`infrastructure/base_operation.rb`)
  - Step 1: validate via `{Domain}::Forms::{Verb}`
  - Step 2: call Action(s) / Data layer
  - Step N: return result
  - Extract complex logic to private methods or new Actions; keep `call` readable

---

## 5. App Layer

### 5.1 Controllers (`app/controllers/api/`)

> Thin controllers: permit params, call operation, render serializer.

- [ ] Create / update `api/v{N}/{resource}_controller.rb`
  - Use `params.permit!` only when params are validated by a Form
  - Delegate all logic to Operations; no business logic here

### 5.2 Serializers (`app/serializers/`)

- [ ] Create / update `{resource}_serializer.rb`
  - Expose only fields needed by consumers

### 5.3 Routes (`config/routes.rb`)

- [ ] Add routes:
  ```ruby
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      # GET|POST|PATCH|DELETE resource
    end
  end
  ```

### 5.4 Background Jobs (`app/jobs/`)

> Use async processing for long-running tasks and all webhook handling.

- [ ] Create `{domain}/{verb}_job.rb` (if needed)

---

## 6. Tests (`spec/`)

> RSpec + FactoryBot. One positive + one negative per scenario. No hardcoded values.

### 6.1 Factories

- [ ] Add / update `spec/factories/{model}.rb`
  - Associations as commented-out code (not created by default)

### 6.2 Business Operation Specs

- [ ] `spec/business/{domain}/operations/{verb}_spec.rb`
  - `subject(:res) { described_class.call(...) }`
  - Positive: happy-path expectations
  - Negative: `expect(res).to be_validation_fail`

### 6.3 Acceptance / API Specs

- [ ] `spec/acceptance/api/v1/{resource}_spec.rb`
  - Cover all new endpoints
  - `document: false` for negative cases
  - Stub external HTTP calls (WebMock / VCR)

---

## 7. Code Quality Checklist

- [ ] No business logic in models, controllers, serializers, mailers
- [ ] No `params.permit!` without a backing Form
- [ ] Enum values are integer-backed with step-10 values
- [ ] Credentials/tokens stored encrypted
- [ ] No raw secrets in code
- [ ] Raw webhook payload stored in `jsonb` column (if applicable)
- [ ] `rails db:migrate` runs cleanly
- [ ] `bundle exec rspec` passes (no coverage regression)
- [ ] `bundle exec rubocop` passes
