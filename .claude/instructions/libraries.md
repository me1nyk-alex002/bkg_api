---
applyTo:
  - "Gemfile"
  - "Gemfile.lock"
  - "*.gemspec"
  - "**/*.rb"
description: Recommended gems and tools for Ruby / Rails projects, including the gem families that require CTO approval before use
version: 1.0.1
updated: 2026-07-28
---

## Recommended Libraries & Tools

When selecting gems for a project, prefer the following options unless there is a specific reason to
choose otherwise.

### Base

- [Readymade](https://github.com/OrestF/readymade/) — basic components for following the [ABDI architecture](https://github.com/OrestF/OrestF/blob/master/abdi/ABDI_architecture.md); see also the `abdi` skill
- [Bullet](https://github.com/flyerhzm/bullet) — DB query optimisation (N+1 detection)
- [sidekiq](https://github.com/mperham/sidekiq) — background processing
- [redis](https://github.com/redis/redis-rb) — fast, in-memory, key/value NoSQL database
- [r_creds](https://github.com/coaxsoft/r_creds) — easy credentials management in Rails 5.2 and above
- [active_storage_validations](https://github.com/igorkasyanchuk/active_storage_validations) — validations for ActiveStorage attachments (content type, size, dimensions)

### Authorization / authentication

- [Devise](https://github.com/plataformatec/devise) — authentication
- [devise_invitable](https://github.com/scambra/devise_invitable) — email invitation flow for Devise
- [Pundit](https://github.com/varvet/pundit) — authorization management using policies
- [Passpartu](https://github.com/coaxsoft/passpartu) — policy management keeping all rules in one file, `passpartu.yml`

### User interface

- [pagy](https://github.com/ddnexus/pagy) — fastest paginator
- [noticed](https://github.com/excid3/noticed) — notifications

### Admin panel

- [motor-admin](https://github.com/motor-admin/motor-admin-rails) — advanced admin panel with dashboards and custom forms

### API

- [devise-jwt](https://github.com/waiting-for-dev/devise-jwt) — JWT-based authentication for Devise
- [oj](https://github.com/ohler55/oj) — fastest JSON parser
- [blueprinter](https://github.com/procore/blueprinter) — fast, customizable, template-oriented serializer
- [api-pagination](https://github.com/davidcelis/api-pagination) — pagination headers for APIs; pairs well with Pagy
- [pagy](https://github.com/ddnexus/pagy) — fastest paginator
- [rspec-api-documentation](https://github.com/zipmark/rspec_api_documentation) — API tests that double as instant API docs

### Testing / linters

- [rspec-rails](https://github.com/rspec/rspec-rails) — testing framework
- [simplecov](https://github.com/simplecov-ruby/simplecov) — code coverage
- [Rubocop](https://github.com/bbatsov/rubocop) — linter
- [factory_bot_rails](https://github.com/thoughtbot/factory_bot_rails) — build/create model instances
- [faker](https://github.com/stympy/faker) — generate fake data such as names, addresses, and phone numbers
- [database_cleaner](https://github.com/DatabaseCleaner/database_cleaner) — clean up DB state between examples
- [fakeredis](https://github.com/guilleiguaran/fakeredis) — stubbed Redis for tests
- [rspec-sidekiq](https://github.com/philostler/rspec-sidekiq) — test background jobs
- [webmock](https://github.com/bblimke/webmock) — stub third-party HTTP requests
- [vcr](https://github.com/vcr/vcr) — record and replay real HTTP requests
- [rspec-api-documentation](https://github.com/zipmark/rspec_api_documentation) — API tests that double as instant API docs
- [rubycritic](https://github.com/whitesmith/rubycritic) — analyze code for syntax, logic and DRY problems

See `instructions/test.md` for how to write the tests themselves.

### Development

- [letter_opener](https://github.com/ryanb/letter_opener) — preview mail in the browser instead of sending it

### Security

- [brakeman](https://github.com/presidentbeef/brakeman) — static analysis for security holes
- [bundler-audit](https://github.com/rubysec/bundler-audit) — check `Gemfile.lock` for vulnerable gems (run via `bundle audit`)

Both are run by the `validate-implementation` skill; `vulnerability-fixer` handles remediating what
`bundle audit` reports.
