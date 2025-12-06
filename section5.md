# Stripe Checkout Integration for Application Fee

To implement Stripe Checkout for an application fee:

1.  **Create Session**: On the backend (Edge Function), create a Stripe Checkout Session with `mode: 'payment'`, `line_items`, and `metadata` containing the `application_id`. Return the `session.url` to the client.
2.  **Store Request**: Before returning, insert a record into a `payments` table (or update `applications`) with `status: 'pending'` and the `stripe_session_id` to track the attempt.
3.  **Webhook**: Set up a webhook endpoint to listen for `checkout.session.completed`. Verify the signature to ensure authenticity.
4.  **Update Status**: In the webhook handler, retrieve the `application_id` from `metadata`. Update the `payments` record status to `succeeded`.
5.  **Update Stage**: Concurrently, update the `applications` table to move the stage to `paid` or `review` and trigger any downstream workflows (e.g., notifying the team).
