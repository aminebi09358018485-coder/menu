# Updating an existing Beverly Supabase project

The project already has the initial schema from `supabase/schema.sql`. To enable
manager-approved reservations, run `20261218_reservation_approval.sql` once in
the Supabase SQL Editor. To enable owner-only cancellation and payment receipt
submission, run `20261219_reservation_cancellation_and_receipts.sql` after it.

The customer page then queues requests even while the restaurant computer is
offline. The desktop app must be running to sync current tables, show requests
to the manager, and send optional Telegram notifications. The manager approves
or rejects each request from the desktop app.

Customers may provide a transfer reference or a compressed receipt image with
their request. Receipt text and images are returned only through the
token-protected desktop sync RPC. A separate random cancellation secret is
issued at request time; status lookup alone cannot cancel a reservation.

The initial deposit is 500,000 toman per reservation. In the desktop app, open
**درخواست‌های آنلاین** to change the deposit and payment instructions for future
requests, or to configure the Telegram bot token and manager chat ID locally.
Bot credentials are stored in the desktop app's local database, never on the
public website. The cancellation secret is shown only when the request is
created, so customers should save it securely.
