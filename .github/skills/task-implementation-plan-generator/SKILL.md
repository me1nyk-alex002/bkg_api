---
name: task-implementation-plan-generator
description: 'Generate a structured Task Implementation Plan following the ABDI architecture (App/Business/Data/Infrastructure) and project conventions. Use when asked to "create an implementation plan", "plan a task", "write a TIP", or "break down implementation steps".'
---

# Task Implementation Plan Generator

This skill generates a Task Implementation Plan (TIP) based on the project's ABDI architecture, coding conventions, database rules, and testing standards. It uses the bundled `task_implementation_plan_template.md` to produce a structured, developer-ready checklist.

## When to Use This Skill

- User asks to "create an implementation plan", "plan this task", "write a TIP", or "break down implementation steps".
- User provides a feature request or ticket and needs a concrete, ordered checklist before coding begins.
- User wants to ensure the implementation follows ABDI layer separation and project conventions.

## Bundled Resources

- `assets/task_implementation_plan_template.md`: The official template for Task Implementation Plans.

## Step-by-Step Workflow

1. **Understand the Request**: Analyze the feature or ticket. Identify affected ABDI layers, DB changes, external integrations, and async requirements.
2. **Read the Template**: Read `assets/task_implementation_plan_template.md` to get the required structure.
3. **Gather Context** (if needed): Read relevant existing files — models, operations, routes, specs — to understand what must be created vs. updated.
4. **Draft the Plan**:
   - **Pre-implementation checklist**: confirm DFA/ticket reference and open questions.
   - **Database / Migrations**: list every migration with correct naming conventions (step-10 enums, `_at`/`_id`/`_by_id` suffixes, encrypted fields).
   - **Data layer**: model fields, persistence validations, encrypted attributes — no business logic.
   - **Infrastructure layer**: third-party clients, base utilities.
   - **Business layer**: Forms (input validation) → Actions (single-responsibility steps) → Operations (orchestration), following the `Domain::Layer::Verb` namespace pattern.
   - **App layer**: thin controllers, serializers, route additions, async jobs.
   - **Tests**: factories, operation specs (`subject(:res) { described_class.call(...) }`, `be_validation_fail`), acceptance specs with `document: false` for negative cases.
   - **Code quality checklist**: rubocop, coverage, no secrets, webhook raw storage.
5. **Output**: Fill in the template with concrete class names, field names, and step descriptions specific to the task. The result must be actionable with no ambiguity.

## Key Conventions to Apply

- ABDI layer separation — no business logic in models, controllers, serializers, or mailers.
- Business namespace: `Domain::Operations|Actions|Forms::Verb` (e.g., `Orders::Operations::Create`).
- Enums: integer-backed, step of 10: `{ pending: 10, active: 20, archived: 30 }`.
- DB naming: `_id` (FK), `_at` (datetime), `_by_id` (user ref), `_count` (integer count).
- Credentials/tokens in DB must use `encrypts :field_name`.
- Use `datetime` fields over booleans where context matters (e.g., `deleted_at` not `deleted`).
- Tests: one positive + one negative per scenario, `subject(:res)` pattern, no hardcoded values, `document: false` on negative acceptance cases.
- Use async jobs for long-running tasks and all webhook handling.
- Store raw webhook payloads in a `jsonb` column.
- Every new gem version if any new have been added must have a defined version, notify user to check if the version is up to date at RubyGems.

## Usage Instructions

- Start by reading the template to ensure you have the latest structure:
`read_file .github/skills/task-implementation-plan-generator/assets/task_implementation_plan_template.md`
- Output the filled plan directly in chat for review and create a file at `tmp/implementation_plans/NNN_feature_name.md`.
- Do not start coding until the plan is finalized and approved.
- Do not add any gems or update existing ones without explicit instruction. If the plan requires a new gem or version update, notify the user to check RubyGems for the latest version and confirm before proceeding.
