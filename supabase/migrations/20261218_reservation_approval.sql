alter table public.restaurant_settings
  add column if not exists deposit_amount bigint not null default 5000000
    check (deposit_amount between 0 and 1000000000000),
  add column if not exists payment_info text not null default ''
    check (char_length(payment_info) <= 500);

alter table public.reservations
  alter column table_no drop not null,
  add column if not exists required_deposit bigint not null default 5000000
    check (required_deposit between 0 and 1000000000000),
  add column if not exists public_code text;

update public.reservations
set public_code = 'BV-' || upper(encode(extensions.gen_random_bytes(5), 'hex'))
where public_code is null;

alter table public.reservations
  alter column public_code set not null;

create unique index if not exists reservations_public_code_idx
  on public.reservations(public_code);

alter table public.reservations
  alter column public_code set default ('BV-' || upper(encode(extensions.gen_random_bytes(5), 'hex')));

alter table public.reservations drop constraint if exists reservations_status_check;
alter table public.reservations
  add constraint reservations_status_check
  check (status in ('pending', 'confirmed', 'reserved', 'busy', 'settled', 'rejected', 'cancelled'));

create or replace function public.create_reservation(
  p_name text,
  p_phone text,
  p_day date,
  p_start_minute integer,
  p_duration_minutes integer,
  p_guests integer
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  booking_id bigint;
  clean_name text := btrim(p_name);
  clean_phone text := regexp_replace(
    translate(btrim(p_phone), '۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩', '01234567890123456789'),
    '[^0-9+]', '', 'g'
  );
  tehran_today date := (now() at time zone 'Asia/Tehran')::date;
  deposit_value bigint;
begin
  if clean_name is null or char_length(clean_name) not between 2 and 80 then
    raise exception using message = 'نام را به‌درستی وارد کنید', errcode = '22023';
  end if;
  if clean_phone !~ '^[+]?[0-9]{8,15}$' then
    raise exception using message = 'شماره تماس را به‌درستی وارد کنید', errcode = '22023';
  end if;
  if p_day is null or p_day < tehran_today or p_day > tehran_today + 14 then
    raise exception using message = 'تاریخ رزرو باید از امروز تا دو هفته‌ی آینده باشد', errcode = '22023';
  end if;
  if p_start_minute is null or p_start_minute < 720 or p_start_minute > 1410
     or p_start_minute % 30 <> 0 then
    raise exception using message = 'ساعت رزرو معتبر نیست', errcode = '22023';
  end if;
  if p_duration_minutes is null or p_duration_minutes not in (60, 90, 120, 180)
     or p_start_minute + p_duration_minutes > 1440 then
    raise exception using message = 'مدت رزرو معتبر نیست', errcode = '22023';
  end if;
  if p_guests is null or p_guests not between 1 and 20 then
    raise exception using message = 'تعداد نفرات باید بین ۱ تا ۲۰ باشد', errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(7110900123456789);

  if (
    select count(*) from public.reservations
    where service_day = p_day and phone = clean_phone
      and status not in ('rejected', 'cancelled')
  ) >= 3 then
    raise exception using message = 'برای این شماره، سقف سه درخواست در روز تکمیل شده است', errcode = '22023';
  end if;

  select deposit_amount into deposit_value
  from public.restaurant_settings where singleton;
  deposit_value := coalesce(deposit_value, 5000000);

  insert into public.reservations
    (table_no, service_day, start_minute, duration_minutes, name, phone,
     guests, required_deposit, status, active, source)
  values
    (null, p_day, p_start_minute, p_duration_minutes, clean_name, clean_phone,
     p_guests, deposit_value, 'pending', true, 'online')
  returning id into booking_id;

  update public.reservations
  set source_id = 'online:' || booking_id::text
  where id = booking_id;

  return jsonb_build_object(
    'code', (select public_code from public.reservations where id = booking_id),
    'status', 'pending',
    'required_deposit', deposit_value
  );
end;
$$;

create or replace function public.reservation_status(p_code text, p_phone text)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  booking public.reservations%rowtype;
  clean_phone text := regexp_replace(
    translate(btrim(p_phone), '۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩', '01234567890123456789'),
    '[^0-9+]', '', 'g'
  );
begin
  if p_code !~* '^BV-[0-9A-F]{10}$' then
    raise exception using message = 'شماره پیگیری یا تلفن درست نیست', errcode = '22023';
  end if;
  select * into booking
  from public.reservations
  where public_code = upper(p_code) and phone = clean_phone and source = 'online';
  if not found then
    raise exception using message = 'رزروی با این شماره پیگیری و تلفن پیدا نشد', errcode = 'P0002';
  end if;
  return jsonb_build_object(
    'code', booking.public_code,
    'name', booking.name,
    'day', booking.service_day,
    'start_minute', booking.start_minute,
    'duration_minutes', booking.duration_minutes,
    'guests', booking.guests,
    'table_no', booking.table_no,
    'status', booking.status,
    'required_deposit', booking.required_deposit,
    'payment_info', case when booking.status in ('reserved', 'busy', 'settled')
      then coalesce((select payment_info from public.restaurant_settings where singleton), '')
      else '' end
  );
end;
$$;

create or replace function public.review_reservation(
  p_token text,
  p_id bigint,
  p_approve boolean
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  requested public.reservations%rowtype;
  selected_table public.restaurant_tables%rowtype;
begin
  if p_token is null or not exists (
    select 1 from public.integration_credentials
    where singleton
      and token_hash = encode(digest(convert_to(p_token, 'UTF8'), 'sha256'), 'hex')
  ) then
    raise exception using message = 'اعتبار همگام‌سازی نامعتبر است', errcode = '28000';
  end if;
  if p_id is null or p_approve is null then
    raise exception using message = 'درخواست بررسی نامعتبر است', errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(7110900123456789);

  select * into requested
  from public.reservations
  where id = p_id and source = 'online'
  for update;
  if not found or requested.status <> 'pending' then
    raise exception using message = 'این درخواست قبلاً بررسی شده یا پیدا نشد', errcode = 'P0002';
  end if;

  if not p_approve then
    update public.reservations
    set status = 'rejected', active = false
    where id = p_id;
    return jsonb_build_object('code', requested.public_code, 'status', 'rejected');
  end if;

  select t.* into selected_table
  from public.restaurant_tables t
  where t.active and t.seats >= requested.guests
    and not exists (
      select 1
      from public.reservations r
      where r.table_no = t.table_no
        and r.service_day = requested.service_day
        and r.active and r.status not in ('pending', 'rejected', 'cancelled')
        and r.start_minute < requested.start_minute + requested.duration_minutes
        and r.start_minute + r.duration_minutes > requested.start_minute
    )
  order by t.seats, t.table_no
  limit 1
  for update of t;

  if not found then
    raise exception using message = 'در چیدمان فعلی میز مناسبی خالی نیست؛ درخواست همچنان در انتظار بررسی است', errcode = 'P0001';
  end if;

  update public.reservations
  set table_no = selected_table.table_no, status = 'reserved', active = true
  where id = p_id;
  return jsonb_build_object(
    'code', requested.public_code,
    'status', 'reserved',
    'table_no', selected_table.table_no,
    'required_deposit', requested.required_deposit
  );
end;
$$;

create or replace function public.sync_restaurant_v2(
  p_token text,
  p_tables jsonb,
  p_bookings jsonb,
  p_settings jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  item record;
  existing_id bigint;
  online_rows jsonb;
  request_rows jsonb;
  deposit_value bigint;
  payment_value text;
begin
  if p_token is null or not exists (
    select 1 from public.integration_credentials
    where singleton
      and token_hash = encode(digest(convert_to(p_token, 'UTF8'), 'sha256'), 'hex')
  ) then
    raise exception using message = 'اعتبار همگام‌سازی نامعتبر است', errcode = '28000';
  end if;
  if p_tables is null or p_bookings is null or p_settings is null
     or jsonb_typeof(p_tables) <> 'array' or jsonb_array_length(p_tables) = 0
     or jsonb_typeof(p_bookings) <> 'array' or jsonb_typeof(p_settings) <> 'object' then
    raise exception using message = 'داده‌ی همگام‌سازی نامعتبر است', errcode = '22023';
  end if;

  deposit_value := (p_settings->>'deposit_amount')::bigint;
  payment_value := coalesce(p_settings->>'payment_info', '');
  if deposit_value not between 0 and 1000000000000 or char_length(payment_value) > 500 then
    raise exception using message = 'تنظیمات پرداخت نامعتبر است', errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(7110900123456789);

  for item in
    select * from jsonb_to_recordset(p_tables) as x(table_no integer, hall text, seats integer)
  loop
    if item.table_no not between 1 and 9999 or item.seats not between 1 and 20
       or btrim(coalesce(item.hall, '')) = '' then
      raise exception using message = 'اطلاعات میز نامعتبر است', errcode = '22023';
    end if;
    insert into public.restaurant_tables (table_no, hall, seats, active)
    values (item.table_no, btrim(item.hall), item.seats, true)
    on conflict (table_no) do update
      set hall = excluded.hall, seats = excluded.seats, active = true;
  end loop;

  for item in
    select distinct x.table_no, x.guests
    from jsonb_to_recordset(p_bookings) as x(table_no integer, guests integer)
  loop
    if item.table_no is not null and not exists (
      select 1 from public.restaurant_tables where table_no = item.table_no
    ) then
      insert into public.restaurant_tables (table_no, hall, seats, active)
      values (item.table_no, 'تاریخی', greatest(coalesce(item.guests, 1), 1), false);
    end if;
  end loop;

  update public.restaurant_tables t
  set active = false
  where not exists (
    select 1 from jsonb_to_recordset(p_tables) as x(table_no integer)
    where x.table_no = t.table_no
  );

  for item in
    select * from jsonb_to_recordset(p_bookings) as x(
      source_id text, table_no integer, service_day date, start_minute integer,
      duration_minutes integer, name text, phone text, guests integer,
      title text, occasion text, insta text, total bigint, deposit bigint,
      status text, active boolean
    )
  loop
    if item.source_id is null or item.source_id !~ '^(staff|online):[A-Za-z0-9_-]+$'
       or item.table_no is null or item.service_day is null or item.start_minute is null
       or item.duration_minutes is null or item.guests is null or item.name is null
       or item.status is null or item.status not in ('confirmed', 'reserved', 'busy', 'settled', 'cancelled')
       or item.start_minute not between 0 and 1439 or item.duration_minutes not between 1 and 1440
       or item.start_minute + item.duration_minutes > 1440 then
      raise exception using message = 'اطلاعات رزرو همگام‌سازی‌شده نامعتبر است', errcode = '22023';
    end if;

    select id into existing_id from public.reservations where source_id = item.source_id;
    if coalesce(item.active, true) and item.status <> 'cancelled' and exists (
      select 1 from public.reservations r
      where r.table_no = item.table_no and r.service_day = item.service_day
        and r.active and r.status not in ('pending', 'rejected', 'cancelled')
        and r.id <> coalesce(existing_id, -1)
        and r.start_minute < item.start_minute + item.duration_minutes
        and r.start_minute + r.duration_minutes > item.start_minute
    ) then
      raise exception using message = 'تداخل بین رزرو محلی و رزرو آنلاین وجود دارد', errcode = '23P01';
    end if;

    insert into public.reservations
      (table_no, service_day, start_minute, duration_minutes, name, phone, guests,
       title, occasion, insta, total, deposit, status, active, source, source_id)
    values
      (item.table_no, item.service_day, item.start_minute, item.duration_minutes,
       btrim(item.name), coalesce(item.phone, ''), item.guests,
       coalesce(item.title, ''), coalesce(item.occasion, ''), coalesce(item.insta, ''),
       coalesce(item.total, 0), coalesce(item.deposit, 0), item.status,
       coalesce(item.active, true), split_part(item.source_id, ':', 1), item.source_id)
    on conflict (source_id) do update
      set table_no = excluded.table_no, service_day = excluded.service_day,
          start_minute = excluded.start_minute, duration_minutes = excluded.duration_minutes,
          name = excluded.name, phone = excluded.phone, guests = excluded.guests,
          title = excluded.title, occasion = excluded.occasion, insta = excluded.insta,
          total = excluded.total, deposit = excluded.deposit,
          status = excluded.status, active = excluded.active, source = excluded.source;
  end loop;

  update public.restaurant_settings
  set sync_enabled = true, last_sync_at = now(),
      deposit_amount = deposit_value, payment_info = payment_value
  where singleton;

  select coalesce(jsonb_agg(to_jsonb(r) order by r.service_day, r.start_minute), '[]'::jsonb)
  into online_rows
  from public.reservations r
  where r.source = 'online' and r.status in ('reserved', 'busy', 'settled', 'cancelled')
    and r.service_day >= (now() at time zone 'Asia/Tehran')::date - 1;

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', r.id,
    'code', r.public_code,
    'name', r.name,
    'phone', r.phone,
    'service_day', r.service_day,
    'start_minute', r.start_minute,
    'duration_minutes', r.duration_minutes,
    'guests', r.guests,
    'required_deposit', r.required_deposit
  ) order by r.created_at), '[]'::jsonb)
  into request_rows
  from public.reservations r
  where r.source = 'online' and r.status = 'pending';

  return jsonb_build_object('reservations', online_rows, 'requests', request_rows);
end;
$$;

revoke all on function public.create_reservation(text, text, date, integer, integer, integer) from public;
grant execute on function public.create_reservation(text, text, date, integer, integer, integer) to anon, authenticated;

revoke all on function public.reservation_status(text, text) from public;
grant execute on function public.reservation_status(text, text) to anon, authenticated;

revoke all on function public.review_reservation(text, bigint, boolean) from public;
grant execute on function public.review_reservation(text, bigint, boolean) to anon, authenticated;

revoke all on function public.sync_restaurant_v2(text, jsonb, jsonb, jsonb) from public;
grant execute on function public.sync_restaurant_v2(text, jsonb, jsonb, jsonb) to anon, authenticated;

revoke all on function public.sync_restaurant(text, jsonb, jsonb) from public, anon, authenticated;
