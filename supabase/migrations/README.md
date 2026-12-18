# Updating an existing Beverly Supabase project

The project already has the initial schema from `supabase/schema.sql`. To enable
manager-approved reservations, run `20261218_reservation_approval.sql` once in
the Supabase SQL Editor.

The customer page then queues requests even while the restaurant computer is
offline. The desktop app must be running to sync current tables, show requests
to the manager, and send optional Telegram notifications. The manager approves
or rejects each request from the desktop app.

The initial deposit is 500,000 toman per reservation. In the desktop app, open
**درخواست‌های آنلاین** to change the deposit and payment instructions for future
requests, or to configure the Telegram bot token and manager chat ID locally.
Bot credentials are stored in the desktop app's local database, never on the
public website.
