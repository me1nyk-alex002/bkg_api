---
name: abdi
description: ABDI architecture tool for this Rails codebase. Use when the user asks to scaffold a new Operation, Action, or Form; or when reviewing code for layer violations (business logic in models/controllers/views, callbacks where they shouldn't be, etc.). Also triggered by "new operation", "abdi scaffold", "check architecture", "layer violation".
tools: Read, Glob, Grep, Bash, Write, Edit
version: 1.0.0
updated: 2026-07-23
---

# ABDI Architecture — Review & Scaffold

This codebase uses the ABDI 4-layer pattern: **App / Business / Data / Infrastructure**.

## Layer Rules (enforce strictly)

| Layer | Directory | Allowed | Forbidden |
|-------|-----------|---------|-----------|
| App | `app/controllers`, `app/views`, `app/decorators`, `app/serializers`, `app/mailers`, `app/components` | I/O, representation | Business logic |
| Business | `business/` | Operations, Actions, Forms, all business logic | Direct AR queries outside of Data layer |
| Data | `app/models/` | AR associations, persistence validations, scopes, cache callbacks | Business logic, business callbacks |
| Infrastructure | `infrastructure/` | Base classes, third-party clients, utilities | Business logic |

**Controllers must be thin** — call one Operation or Action, render result.
**Models have zero business logic** — no `before_save` for business rules, no complex methods.
**Operations are the entry point** — they call Forms (validation) then Actions (steps).
**Actions are reusable bricks** — called only from Operations, never from controllers directly.

## Mode 1: Review for violations

When asked to review code for ABDI compliance:

1. Read the file(s) in question
2. Identify violations by layer:
    - Business logic in a model, controller, view, serializer, mailer, or decorator
    - ActiveRecord callbacks used for business rules (not cache/normalization)
    - Controller calling Actions directly (should go through Operation)
    - Operation doing DB queries instead of delegating to a model scope/query object
    - Infrastructure class containing business rules
3. Report each violation with: file path, line number, what rule it breaks, and how to fix it
4. Suggest the correct ABDI location for the misplaced code

## Mode 2: Scaffold a new Operation

When asked to create a new Operation (and optionally its Form/Action):

**Naming pattern:** `<DomainPlural>::Operations::<Verb>` → file at `business/<domain>/operations/<verb>.rb`

### Step 1 — Gather intent
If $ARGUMENTS is blank, ask: domain name, verb (Create/Update/Cancel/etc.), what it does.

### Step 2 — Find existing patterns
```bash
ls business/<domain>/operations/ 2>/dev/null | head -10
cat business/<domain>/operations/<similar>.rb 2>/dev/null
```

### Step 3 — Generate files

**Operation** (`business/<domain>/operations/<verb>.rb`):
```ruby
# frozen_string_literal: true

class <Domain>::Operations::<Verb> < BaseOperation
  def call
    mutate_record_call!
  end
end
```

**Form** (`business/<domain>/forms/<verb>.rb`) — if validation needed:
```ruby
# frozen_string_literal: true

class <Domain>::Forms::<Verb> < BaseForm
  # attribute :field_name, :string
  # validates :field_name, presence: true
end
```

**Action** (`business/<domain>/actions/<verb>_<noun>.rb`) — if reusable step needed:
```ruby
# frozen_string_literal: true

class <Domain>::Actions::<VerbNoun> < BaseAction
  def call
    # ...
    response(:success)
  end

  private

  # attr_reader :param_name
end
```

### Step 4 — Generate the spec

Follow project spec conventions:
- `subject(:res) { described_class.call(...) }`
- One positive test + one negative test
- Negative expects only `expect(res).to be_validation_fail`
- Use FactoryBot, no hardcoded values

Place spec at `spec/business/<domain>/operations/<verb>_spec.rb`.

### Step 5 — Report

List all files created with their paths. Do not add extra files beyond what was asked.
