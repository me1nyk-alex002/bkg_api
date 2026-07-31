---
applyTo:
  - spec/**
description: Instructions for writing tests in this project
version: 1.0.0
updated: 2026-07-23
---

## Test Framework
- Use RSpec for all Ruby tests
- All test files are located in `spec` folder
- Use FactoryBot for test data creation
- Use traits for variations
- Follow the project's existing test patterns
- Do not use hardcoded values in tests. Use factories and Faker where possible
- Use `attributes_for` to generate test data params instead of hardcoding them
- Do not use doubles in tests, use allow...to receive or allow_any_instance_of...to receive instead
- Do not write useless tests like: if mailer receives exactly XXX params

## Test Structure
- Use `describe`, `context`, and `it` blocks consistently
- Prefer `let` and `subject` over instance variables
- Group related tests in logical contexts
- Use descriptive test names that explain the expected behavior
- Do not write multiple test examples if it necessary to validate multiple expectations; do this within same example!
- By default, write only one positive and one negative test case for each scenario
- When comparing expected attributes with params hash, reuse existing variables instead of hardcoding values
- Never remove existing tests when adding new functionality; add new context cases instead
- Do not write any other expectations in negative test case except `expect(res).to be_validation_fail, expect(res[:errors].count).to eq(2) and expect(res.errors[:license]).to contain_exactly(...)`

## Model Tests
- Do not write model tests by default
- Write model tests only if there is complex logic in the model

## FactoryBot
- When create new factory for model with association, add all associations as commented code. It is not needed to create associated objects by default.


## Controller Tests
- Do not write tests for controllers by default
- Write controller tests only for complex actions or custom logic
- Use acceptance testing with rspec_api_documentation for API documentation and testing
- For acceptance tests, set `document: false` for negative test cases to avoid unnecessary documentation
- For acceptance tests, use different it example titles to generate correct documentation
- Name `it` examples in acceptance tests as endpoint method + path e.g., `it 'GET /api/v1/referral_codes`
- Keep only one success endpoint for documentation. Mark other as `document: false`
- Controller helper method `record_params` uses the current model name to extract params, for example `ReferralCodesController` will use `referral_code` key from params; in acceptance tests to describe `parameter` in documentation with correct namespace, it must be placed inside `with_options scope: :referral_code do; parameter :some_param; end`
- use `response_json` helper method to parse JSON response body

## Business classes Tests
- Write tests for each operation class in business directory
- Do not write separate tests for forms in business directory, use operation class tests instead
- When generating test cases for business operations, review forms objects to identify expectations and edge cases
- Test only public methods
- Write only two test cases for operation classes: one positive and one negative
- Focus only on main logic and validations; do not write expectations for nested classes calls
- Always use `subject(:res) { described_class.call(....) }` pattern
- Do not write expectations for "change count" unless it is absolutely necessary
- Do not write any other expectations in negative test case except `expect(res).to be_validation_fail`

## Running Tests
- Run full suite: `bundle exec rspec`
- Run specific file: `bundle exec rspec spec/path/to/file_spec.rb`
