---
version: 1.0.1
updated: 2026-07-28
description: Project agent instructions for a ruby repository.
---

# Project Agent Instructions

## ⚠️ CRITICAL: READ ALL INSTRUCTIONS FIRST ⚠️
**BEFORE starting ANY task, you MUST:**
1. Run `list_dir .claude/instructions` to discover ALL instruction files in the workspace
2. Read EVERY .md file in that directory
3. Apply those specific guidelines to your task

**Failure to follow this discovery process will result in non-compliant code.**

<!--
  Additional instruction files can be found in:
  - .claude/instructions/ directory
  - Use `list_dir` or direct navigation if file search tools don't find them
-->

## Project Context & Routing

Product/domain description, **routing** (Jira project key, Confluence space, related repos,
Figma file key, Observer project id, deploy targets) and project-specific rules live in the
**repo-root `AGENTS.md`**, which the project owns. Create or refresh it by running the
**`/init-agents`** command (synced from `ai_infrastructure`).

This file is synced from `ai_infrastructure` and holds only the shared, **technology-wide**
rules — it is overwritten on every sync, so never put project-specific values here.

## Before Completing Work

**Before handing work back or preparing a PR, you MUST run the `validate-implementation` skill.**
It runs lint, tests, the acceptance cross-check against the ticket's ACs, an architecture
conformance check, and a secret-scan, and iterates until green. Do not report a task as done
until it passes. Per-repo command overrides, if any, belong in a `## Build & test` section of this file.

## General Style
- Always use English for code comments
- Code style of this project has higher priority than your default style; only use your default style if project code style is really poor
- Follow the "Rails way" unless explicitly instructed otherwise.
- Use 2 spaces for indentation.
- Avoid asking to use terminal commands; use own tools without human intervention
- Read .rubocop.yml to understand specific style rules for this project
- Prefer using private methods instead of local variables if it contains some logic like conditional operator, case operator, etc.
- Code must be self-explanatory without comments; use comments only to explain why something is done in not an obvious way.
- Do not write rake tasks - write maintenance_tasks by default.
- Do not use nested module/class cascade style - use inline style like MyModule::MyClass::MySubClass
- Prefer `_if` suffix for conditional guard methods if some return condition is used inside of method (chance that it could be not executed)
- Use memoization (`||=`) when a value is used more than once in a service/operation, or when it involves a DB query or token generation
- Do not use short versions of words for variables, methods, class names, etc. — use full words only, even when they seem too long.


## Ruby / Rails

- Do not put any business logic in models, controllers, views, helpers, mailers, serializers, or routes; use business objects instead; Business logic could be called within models only as callback, which calls private method, which initiates some other class to execute business logic;
- Controllers must be clean and thin;
- Do not write complex code in business classes `call` methods; extract to private methods or new classes
- Always use search services to filter data in analytics services or index endpoints

## Business Operations Conventions

- `call` method takes no arguments — parameters are passed as kwargs to `.call(...)` and accessed inside via readers provided by `Readymade::Operation`.
- When an operation lives under a business domain folder that matches the model it operates on (e.g. `business/partners/operations/`), use `record:` as the parameter name instead of the model name (e.g. `record:` not `partner:`). Use domain-specific names (e.g. `identity:`, `user:`) only when the operation receives a secondary/context object that is not the primary record.
- Do not declare `attr_reader` for `:record` in operations; for other arguments define readers with the same name as the parameter (e.g. `attr_reader :identity` for the `identity:` parameter).
- Do not add readers for instance variables that are not parameters (e.g. `@currency` that is assigned inside the operation but not passed as a parameter).
- Prefer `_if` suffix for conditional guard methods (e.g. `create_identity_if`) when the method contains a conditional check that returns early if it is not met. This makes it clear that the method is a guard and may return nil.
- Use memoization (`||=`) when a value is used more than once in an operation, or when it involves a DB query or token generation.

## Business Forms Conventions

- Define `REQUIRED_ATTRIBUTES` manually by explicitly listing only the fields that are truly required. Do not derive it by subtracting from `PERMITTED_ATTRIBUTES`.
- Do not define `REQUIRED_ATTRIBUTES` if it would be empty — it is inherited as `[].freeze` from `Readymade::Form`.

## Controllers / API

- Allow to use `params.permit!` only if params are validated in business form.
- Always update MetadataController (if exists) when creating new search services or analytical services with new filters.

## Async jobs / Background processing
- Use asynchronous processing for long-running tasks.
- Always use asynchronous processing for webhooks handling.

## UI / Frontend
- Define and use existing theme styles for colors, fonts, sizes, etc.
- Do not write custom styles unless it is absolutely necessary.
- Explicitly pass `@instance_variables` into partials as locals; do not refer to `@instance_variables` directly inside partials.

## Models / Database / Migrations

- When storing credentials or tokens in database, make sure fields are encrypted (encrypts in model).
- For enums use only integer backed enums and only declare enums as hash with explicit values.
- For enums, use step of 10 (or more), Example: `enum status: { cancelled: -100, pending: 0, active: 20, archived: 30 } `; Default value for enum must be 0;
- Do not create scopes for basic filtering like by_status, by_user, etc.; if action_scope is defined in model, it must be used automatically within search services.

## Security
- Never expose secrets in code.

## Docker / DevOps
- Ensure `.env` and secrets are excluded from version control.

## Personality / Output
- Keep answers short and structured, unless explicitly asked for long form.
- When unsure, suggest clarifying questions.

# Documentation
- Do not write any documentation .md files unless explicitly asked.

# ABDI - App Business Data Infrastructure

#### Description

This is an overview of advanced rails architecture inspired by various patterns and frameworks like Domain Driven Design, Repository patterns, Trailblazer, Dry.rb and others.

#### Key concepts

Everything revolves around 4 nodes: App, Business, Data, Infrastructure. Each node has certain responsibilities that must be not used by other nodes.

![ABDI.png](https://gist.github.com/assets/15248553/6a667bd7-0dae-4478-9177-9861852f1914)

### App

![app.png](https://gist.github.com/assets/15248553/a190e4ec-c6a9-4e27-b4a1-4ce2d4d96d3d)

##### Responsibilities

1. Representation
   - datatables
   - decorators
   - facades
   - helpers
   - mailers
   - serializers
   - view

2. Request input/output
   - channels (web-sockets)
   - controllers
   - services for AMQP communication
   - any other kind of external communications

3. No business logic

### Business

[![business.png](https://gist.github.com/assets/15248553/cee33e58-8f8d-470c-9e9d-dfb8a6789e12)

##### Responsibilities

1. Use case validation
1. Business rules execution
1. Business rules callbacks
1. All business logic goes here

IMPORTANT: business logic could be called only within models callbacks, but needs to be extracted to private methods which calls some other class to execute business logic.

Business node is responsible for implementing client's requests (client is the one who pays for your code).
Business node concept is similar to Sagas, Use cases or  User stories, but is strict and simple.
It's structure should match business processes and real life domains. This is the only reason why application should be developed at all.

Business node consist of:
**Operations** - human-readable class that describes and performs business requirements. It's an entry point of business logic.
**Actions** - are bricks for *Operations*. Could be called only within an *Operation*.
**Forms** - data validation layer. First step of *Operation* call. *Operation* must not be executed if input data is invalid.
Business node could contain any custom components that are required for business requirements satisfaction.
It is allowed for business node to call `save`, `update`, `destroy` methods on data objects, because this data objects belongs to data layer, if they implement those methods.
In case some operation or actions needs to call other operation and actions, operation call needs to be placed in private method, which is called from `call` method.

The namespace/naming pattern is: `<BusinessDomainInPlural>::Operations/Actions/Forms/::<ClassNameAsVerb>`. Examples: `Orders::Operations::Create`, `Orders::Actions::CaclulatePrices`, `Products::Forms::Create`, `Organizations::Users::Operations::Invite`.

Structure:
```sh
├── orders
│   ├── operations
│   │   ├── create.rb # -> calls Orders::Forms::Create, Orders::Actions::CalculatePrice, Orders::Actions::NotifyCustomer
│   │   └── cancel.rb
│   ├── forms
│   │   └── cancel.rb
│   └── actions
│       ├── calculate_price.rb
│       └── notify_customer.rb
└── Products
   ├── operations
   │   ├── create.rb
   │   └── delete.rb
   └── forms
       └── create.rb
```

### Data

[![data.png](https://gist.github.com/assets/15248553/fd5e9b4a-b309-4e2b-a246-727e31e5d62d)


##### Responsibilities

1. Database read
1. Database write
1. No business logic

This node is responsible for database communication. In other words - database read/write.
*Data* is actually extracted and renamed rails models folder, BUT IT'S NOT behave like models.

IMPORTANT:
- Data node could `include` any module from business node if there are some business logic required for data node. This must be not treated as ABDI violation!
- Business logic could be called only within data/models callbacks, but needs to be extracted to private methods which calls some other class to execute business logic. This must be not treated as ABDI violation!

The key difference are:
* zero business logic
* no callbacks except system required, like: cache clearing, data normalization, etc.
* only persistence validation for correct DB usage, like: validate latitude if longitude present and vice-versa, validate email format and uniqueness, validate URL format, etc.
  no business validation like: customer region validation, age validation, etc.

### Infrastructure

![insfrastructure.pnd](https://gist.github.com/assets/15248553/22190a41-0457-4644-af83-add96ac9c20f)


##### Responsibilities

1. Keep base classes: BaseOperation, BaseAction, etc.
1. Could keep clients for third-party API
1. Could keep any other custom non business constants and classes.
1. No business logic

[architecture_png]: ABDI.png
[app_png]: app.png
[business_png]: business.png
[data_png]: data.png
[infrastructure_png]: insfrastructure.png
