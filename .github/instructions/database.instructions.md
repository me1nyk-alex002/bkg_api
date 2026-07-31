---
applyTo: *
description: Instructions for database design and normalization in this project
---

# General

- Follow the 4 normal forms of database design to ensure data integrity and reduce redundancy.
- Document any deviations from these rules and justify them in the migration or schema file.

# Best Practices

## Define Project’s Glossary

Establish a clear glossary of terms to ensure consistency across the database. For example:

- Define terms like "user", "customer" or "client" to avoid ambiguity.
- Clarify the difference between "order" and "booking" if both exist in the system.
- Use defined consistent naming for relations and associations, e.g., `belongs_to :user`, `has_many :orders`.

## Use Business Terms

Name tables and fields using business-relevant terms to improve clarity. For example:
- Use `customer_orders` instead of `cust_ord`.
- Use `product_inventory` instead of `prod_inv`.

## Standardized Naming Conventions

Use consistent suffixes for fields. For example:
- `_id` for foreign keys, e.g., `user_id`, `order_id`.
- `_at` for datetime fields, e.g., `created_at`, `updated_at`.
- `_by_id` for fields referencing users or entities, e.g., `created_by_id`, `updated_by_id`.
- `_count` for integer fields representing counts, e.g., `item_count`, `order_count`.

## One Equals One, Two Equals Infinity

If there are multiple relationships or data associations, design them as if they are infinite. Avoid fields like `address_one`, `address_two`, `driver_one_id`, `driver_two_id`. Instead, use relational tables. For example:
- Create an `addresses` table with a foreign key to the `users` table.
- Create a `drivers` table with a foreign key to the `vehicles` table.
- Create a `user_roles` table to manage multiple roles for users.

## Avoid Specific Names

Avoid using specific names like `paypal_id`, `stripe_id`, `usd`, `celsius`. Use more generic structures. For example:
- `payment_provider_name` (e.g., "PayPal", "Stripe").
- `payment_provider_reference` (e.g., transaction ID).
- `temperature_units` (e.g., "Celsius", "Fahrenheit").
- `temperature_value` (e.g., 25, 77).
- `currency_code` (e.g., "USD", "EUR").
- `currency_amount` (e.g., 100.00, 85.50).

## Save Raw Data for Webhooks and External Integrations

Always store raw data from webhooks and external integrations. This makes debugging and reapplying changes much easier. For example:
- Store the full JSON payload from a webhook in a `webhook_logs` table.
- Include metadata such as timestamps and processing status.
- Use a `jsonb` column type in PostgreSQL to store structured data.

## Prefer datetime and enums instead of booleans if it does make sense (minor)

Recommendation to use more meaningful data types like `datetime` or enums to capture additional context. For example:
- Use `deleted_at:datetime` instead of `deleted: boolean` to track when a record was deleted.
- Use `activated_at:datetime` instead of `is_active: boolean` to track activation timestamps.
- Use `status:enum` with values like `[pending, in_progress, done]` instead of `done: boolean` to represent the state of a task.
Exceptions example: `required: true`, `bookable: true`, `shared_accommodation: true`
