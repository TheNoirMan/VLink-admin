# Backend Issues

## Suspected contract mismatch

`apps/mobile/lib/features/customer_payment/data/payment_repository.dart` invokes an Edge Function named `verify-payment`. The supplied backend spec lists `create-payment-order`, `razorpay-webhook`, and `send-push`, and requires server/webhook-authoritative payment status. This is not confirmed as a live backend defect because the dev project was not contacted. Confirm the deployed function contract before changing client code.
