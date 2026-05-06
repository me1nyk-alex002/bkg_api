# Online Store API Tasks

## Goal

Build a small online store API in this project, with the main objective of trying Stripe payment APIs in a way that matches the existing project structure.

## Project Rules To Follow

- Keep write-side business logic in `business/.../operations`.
- Keep validation and permitted params in `business/.../forms`.
- Use `BaseOperation` and `BaseForm` for new write flows.
- Each form should define `PERMITTED_ATTRIBUTES` and `REQUIRED_ATTRIBUTES`.
- Keep API endpoints under `app/controllers/api/v1`.
- Use serializers for response shape.
- Use Pundit policies for authorization.
- Add acceptance specs for API behavior and request documentation.
- Reuse the existing Stripe customer integration on `User#customer_id` instead of creating a second customer mapping.

## Recommended MVP Scope

Keep the first version narrow so Stripe can be tested quickly.

- Catalog: products can be listed and fetched.
- Checkout: create an order from selected products.
- Payment: create and confirm a Stripe `PaymentIntent` for the order.
- Webhooks: process Stripe payment status updates.
- History: fetch order details and payment state.

Do not start with carts, discounts, shipping providers, or refunds unless the payment flow is already stable.

## Suggested Domain Model

### Product

Purpose: sellable item exposed by the API.

Suggested attributes:

- `name:string`
- `slug:string`
- `description:text`
- `sku:string`
- `price_cents:integer`
- `currency:string`
- `stock_quantity:integer`
- `active:boolean`
- `stripe_price_id:string`
- `metadata:jsonb`

Notes:

- Add unique indexes for `slug` and `sku`.
- Store money in integer cents.
- Keep `stripe_price_id` optional for now if the first flow uses Stripe `PaymentIntent` with an amount created from local order totals.

### Order

Purpose: snapshot of what the buyer intends to pay for.

Suggested attributes:

- `user_id:bigint`
- `number:string`
- `status:string`
- `currency:string`
- `subtotal_cents:integer`
- `tax_cents:integer`
- `shipping_cents:integer`
- `discount_cents:integer`
- `total_cents:integer`
- `stripe_customer_id:string`
- `stripe_payment_intent_id:string`
- `paid_at:datetime`
- `metadata:jsonb`

Suggested status values:

- `draft`
- `pending_payment`
- `paid`
- `payment_failed`
- `cancelled`

Notes:

- `number` should be unique and human-readable.
- Copy `stripe_customer_id` from `user.customer_id` when present.
- Totals should be persisted on the order, not recomputed only from product prices.

### OrderItem

Purpose: immutable line-item snapshot for an order.

Suggested attributes:

- `order_id:bigint`
- `product_id:bigint`
- `product_name:string`
- `product_sku:string`
- `quantity:integer`
- `unit_price_cents:integer`
- `total_price_cents:integer`
- `currency:string`
- `metadata:jsonb`

Notes:

- Snapshot product fields that matter for historical accuracy.
- Do not rely on current product price after payment is complete.

### Payment

Purpose: local payment record that tracks Stripe state and audit data.

Suggested attributes:

- `order_id:bigint`
- `provider:string`
- `status:string`
- `amount_cents:integer`
- `currency:string`
- `payment_method_type:string`
- `stripe_payment_intent_id:string`
- `stripe_charge_id:string`
- `stripe_client_secret:string`
- `failure_code:string`
- `failure_message:text`
- `paid_at:datetime`
- `raw_response:jsonb`

Suggested status values:

- `requires_payment_method`
- `requires_confirmation`
- `processing`
- `succeeded`
- `failed`
- `cancelled`

Notes:

- Keep Stripe identifiers here even if some are duplicated on `Order`; duplication is acceptable when it simplifies querying and reconciliation.
- `raw_response` is useful during Stripe exploration.

### StripeWebhookEvent

Purpose: idempotent storage for webhook processing and debugging.

Suggested attributes:

- `provider:string`
- `event_id:string`
- `event_type:string`
- `api_version:string`
- `livemode:boolean`
- `status:string`
- `payload:jsonb`
- `processed_at:datetime`
- `error_message:text`

Notes:

- Add a unique index on `event_id`.
- This model is important for replay safety and debugging webhook failures.

## API Task Breakdown

### Phase 1: Products

- Create `Product` model, migration, indexes, and seed data.
- Add `ProductPolicy`.
- Add `ProductSerializer`.
- Add read endpoints:
  - `GET /api/v1/products`
  - `GET /api/v1/products/:id`
- Add acceptance specs for list and detail.

Done criteria:

- A client can fetch active products with prices and stock state.

### Phase 2: Order Creation

- Create `Order` and `OrderItem` models and migrations.
- Add order number generation.
- Add `Orders::Forms::Create` with permitted attributes for line items.
- Add `Orders::Operations::Create` to:
  - validate requested products
  - snapshot product prices into order items
  - calculate subtotal and total
  - set initial order status to `draft`
- Add `OrderPolicy`.
- Add `OrderSerializer` with nested items.
- Add endpoint:
  - `POST /api/v1/orders`
- Add endpoint:
  - `GET /api/v1/orders/:id`
- Add acceptance specs for successful create and invalid product input.

Recommended request shape:

```json
{
  "items": [
    { "product_id": 1, "quantity": 2 },
    { "product_id": 4, "quantity": 1 }
  ]
}
```

Done criteria:

- The API can build a draft order with persisted totals and order items.

### Phase 3: Stripe PaymentIntent Flow

- Create `Payment` model and migration.
- Add `Payments::Forms::Create`.
- Add `Payments::Operations::Create` to:
  - verify the order belongs to the current user
  - ensure the order is payable
  - create a Stripe `PaymentIntent`
  - persist local payment data
  - patch the order with `stripe_payment_intent_id`
  - move order status to `pending_payment`
- Reuse `user.customer_id`; if missing, create it through the existing Stripe customer operation before creating the payment intent.
- Add endpoint:
  - `POST /api/v1/orders/:id/payments`
- Return enough payment data for the client to continue the Stripe flow:
  - payment id
  - status
  - `client_secret`
  - amount
  - currency
- Add acceptance specs with Stripe client stubs.

Done criteria:

- The API creates a Stripe `PaymentIntent` for a draft order and stores the Stripe identifiers locally.

### Phase 4: Webhooks

- Create `StripeWebhookEvent` model and migration.
- Add endpoint:
  - `POST /api/v1/stripe/webhooks`
- Verify Stripe webhook signatures.
- Persist raw webhook payload before processing.
- Handle at least these events:
  - `payment_intent.succeeded`
  - `payment_intent.payment_failed`
  - `payment_intent.canceled`
- Update `Payment` and `Order` state based on the webhook event.
- Make webhook processing idempotent by `event_id`.
- Add request specs for valid signature, invalid signature, duplicate event, and success/failure transitions.

Done criteria:

- Stripe webhook delivery updates local payment and order state safely and repeatably.

### Phase 5: Operational Hardening

- Add database constraints for required foreign keys and non-negative money values.
- Add model or form validation for positive quantity and stock availability.
- Add logging around Stripe request ids and webhook event ids.
- Filter sensitive Stripe fields from logs if needed.
- Add admin or developer endpoint/page only if it helps inspect orders and payments during testing.
- Update API docs in `doc/api` if that is part of the normal project workflow.

Done criteria:

- The payment flow is debuggable and protected against basic data corruption.

## Concrete File Plan

### Data layer

- `data/product.rb`
- `data/order.rb`
- `data/order_item.rb`
- `data/payment.rb`
- `data/stripe_webhook_event.rb`
- migrations for each model

### Business layer

- `business/orders/forms/create.rb`
- `business/orders/operations/create.rb`
- `business/payments/forms/create.rb`
- `business/payments/operations/create.rb`
- optionally `business/stripe_webhook_events/operations/process.rb`

### API layer

- `app/controllers/api/v1/products_controller.rb`
- `app/controllers/api/v1/orders_controller.rb`
- `app/controllers/api/v1/payments_controller.rb` or nested payment action inside orders controller
- `app/controllers/api/v1/stripe/webhooks_controller.rb`

### Presentation and authorization

- `app/serializers/product_serializer.rb`
- `app/serializers/order_serializer.rb`
- `app/serializers/payment_serializer.rb`
- `app/policies/product_policy.rb`
- `app/policies/order_policy.rb`
- `app/policies/payment_policy.rb`

### Specs

- acceptance specs for products, orders, payments, and webhooks
- factories for all new models
- Stripe API stubs and webhook fixture payloads

## Form Design Notes

Follow the existing project style and keep forms explicit.

Example attribute sets to define in forms:

### `Orders::Forms::Create`

- `PERMITTED_ATTRIBUTES = %i[items].freeze`
- `REQUIRED_ATTRIBUTES = %i[items].freeze`

Validation rules:

- `record` must be present when required by operation style.
- `items` must be present.
- each item must include `product_id` and `quantity`.
- quantity must be greater than zero.

### `Payments::Forms::Create`

- `PERMITTED_ATTRIBUTES = %i[payment_method_type].freeze`
- `REQUIRED_ATTRIBUTES = %i[].freeze`

Validation rules:

- order must be in `draft` or other explicitly payable state.
- order total must be greater than zero.
- order must belong to current user unless admin access is intended.

## Stripe Exploration Checklist

- Test Stripe customer creation for a newly registered user.
- Test `PaymentIntent.create` with local order totals.
- Test client secret handling in API response.
- Test Stripe CLI webhook forwarding locally.
- Test successful payment transition.
- Test failed payment transition.
- Test duplicate webhook delivery.
- Test mismatch between local total and Stripe amount handling.

## Nice-To-Have After MVP

- cart endpoints
- coupon or promotion support
- shipping address and shipping calculation
- refund flow
- Stripe Checkout Session spike for comparison with PaymentIntent
- inventory reservation and release logic

## Recommended Build Order

1. Products read API
2. Order creation and totals
3. Stripe `PaymentIntent` creation
4. Stripe webhook processing
5. Hardening, docs, and edge cases

## Final Reminder

If the goal is to learn Stripe APIs quickly, prefer a thin but correct order and payment flow over a full commerce platform. The smallest useful path in this codebase is:

- create products
- create draft order
- create Stripe payment intent
- receive webhook
- mark order as paid

Everything else can be added after that flow is stable.