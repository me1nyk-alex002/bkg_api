---
applyTo: '*'
description: Instructions for database design and normalization in this project
version: 1.0.1
updated: 2026-07-28
---

# General

- Follow the 4 normal forms of database design to ensure data integrity and reduce redundancy.
- Document any deviation from these rules and justify it in the migration or schema file.

# Best Practices

## Define Project's Glossary

Establish a clear glossary of terms so naming stays consistent across the database:

- Define terms like "user", "customer" or "client" to avoid ambiguity.
- Clarify the difference between "order" and "booking" where both exist.
- Use consistent naming for relations and associations, e.g. `belongs_to :user`, `has_many :orders`.

## Use Business Terms

Name tables and fields with business-relevant terms: `customer_orders` not `cust_ord`; `product_inventory` not `prod_inv`.

## Standardized Naming Conventions

Consistent field suffixes:
- `_id` — foreign keys, e.g. `user_id`, `order_id`.
- `_at` — datetimes, e.g. `created_at`, `updated_at`.
- `_by_id` — references to users or entities, e.g. `created_by_id`, `updated_by_id`.
- `_count` — integer counts, e.g. `item_count`, `order_count`.

## One Equals One, Two Equals Infinity

Design multiple relationships or data associations as if they are infinite. Avoid fields like `address_one`, `address_two`, `driver_one_id`, `driver_two_id`; use relational tables instead — an `addresses` table with a foreign key to `users`, a `drivers` table with a foreign key to `vehicles`, a `user_roles` table for multiple roles per user.

## Avoid Specific Names

Avoid names like `paypal_id`, `stripe_id`, `usd`, `celsius`. Use generic structures:
- `payment_provider_name` (e.g. "PayPal", "Stripe") + `payment_provider_reference` (e.g. transaction ID).
- `temperature_units` (e.g. "Celsius", "Fahrenheit") + `temperature_value` (e.g. 25, 77).
- `currency_code` (e.g. "USD", "EUR") + `currency_amount` (e.g. 100.00, 85.50).

## Save Raw Data for Webhooks and External Integrations

Always store the raw data from webhooks and external integrations — it makes debugging and reapplying changes far easier:
- Store the full JSON payload in a `webhook_logs` table.
- Include metadata such as timestamps and processing status.
- Use a `jsonb` column in PostgreSQL for structured data.

## Prefer datetime and enums instead of booleans where it makes sense (minor)

Use more meaningful data types to capture additional context:
- `deleted_at:datetime` instead of `deleted:boolean` — records *when* it was deleted.
- `activated_at:datetime` instead of `is_active:boolean`.
- `status:enum` with `[pending, in_progress, done]` instead of `done:boolean`.

Exceptions: `required: true`, `bookable: true`, `shared_accommodation: true`.
