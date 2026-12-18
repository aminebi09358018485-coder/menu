alter table public.reservations
  add column if not exists cancel_token_hash text,
  add column if not exists payment_note text not null default ''
    check (char_length(payment_note) <= 300),
  add column if not exists payment_receipt_base64 text not null default ''
    check (char_length(payment_receipt_base64) <= 700000);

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
  cancel_token text := encode(extensions.gen_random_bytes(16), 'hex');
  booking_code text;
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
     guests, required_deposit, cancel_token_hash, status, active, source)
  values
    (null, p_day, p_start_minute, p_duration_minutes, clean_name, clean_phone,
     p_guests, deposit_value,
     encode(extensions.digest(convert_to(cancel_token, 'UTF8'), 'sha256'), 'hex'),
     'pending', true, 'online')
  returning id, public_code into booking_id, booking_code;

  update public.reservations
  set source_id = 'online:' || booking_id::text
  where id = booking_id;

  return jsonb_build_object(
    'code', booking_code,
    'status', 'pending',
    'required_deposit', deposit_value,
    'cancel_token', cancel_token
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
    'payment_info', coalesce((select payment_info from public.restaurant_settings where singleton), ''),
    'payment_note', booking.payment_note,
    'has_payment_receipt', booking.payment_receipt_base64 <> '',
    'has_cancel_secret', booking.cancel_token_hash is not null
  );
end;
$$;

create or replace function public.submit_reservation_payment(
  p_code text,
  p_phone text,
  p_cancel_token text,
  p_payment_note text,
  p_receipt_base64 text
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  booking public.reservations%rowtype;
  clean_phone text := regexp_replace(
    translate(btrim(p_phone), '۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩', '01234567890123456789'),
    '[^0-9+]', '', 'g'
  );
  clean_note text := btrim(coalesce(p_payment_note, ''));
  receipt text := coalesce(p_receipt_base64, '');
  receipt_bytes bytea;
begin
  if p_code is null or p_code !~* '^BV-[0-9A-F]{10}$'
     or p_cancel_token is null or p_cancel_token !~ '^[0-9a-f]{32}$'
     or char_length(clean_note) > 300 then
    raise exception using message = 'اطلاعات رسید معتبر نیست', errcode = '22023';
  end if;
  if receipt <> '' then
    if char_length(receipt) > 700000 or char_length(receipt) % 4 <> 0
       or receipt !~ '^[A-Za-z0-9+/]*={0,2}$' then
      raise exception using message = 'تصویر رسید معتبر یا کم‌حجم نیست', errcode = '22023';
    end if;
    begin
      receipt_bytes := decode(receipt, 'base64');
    exception when data_exception then
      raise exception using message = 'تصویر رسید معتبر نیست', errcode = '22023';
    end;
    if octet_length(receipt_bytes) > 524288 then
      raise exception using message = 'حجم تصویر رسید باید کمتر از ۵۰۰ کیلوبایت باشد', errcode = '22023';
    end if;
    if substring(receipt_bytes from 1 for 3) <> decode('ffd8ff', 'hex') then
      raise exception using message = 'قالب تصویر رسید معتبر نیست', errcode = '22023';
    end if;
  end if;
  if clean_note = '' and receipt = '' then
    raise exception using message = 'متن پیگیری واریز یا تصویر رسید را وارد کنید', errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(7110900123456789);
  select * into booking
  from public.reservations
  where public_code = upper(p_code) and phone = clean_phone and source = 'online'
  for update;
  if not found or booking.cancel_token_hash is null
     or booking.cancel_token_hash <>
       encode(extensions.digest(convert_to(p_cancel_token, 'UTF8'), 'sha256'), 'hex') then
    raise exception using message = 'کد پیگیری، تلفن یا کد محرمانه درست نیست', errcode = '28000';
  end if;
  if booking.status not in ('pending', 'reserved', 'busy', 'settled') then
    raise exception using message = 'برای این درخواست امکان ثبت رسید وجود ندارد', errcode = 'P0001';
  end if;

  update public.reservations
  set payment_note = clean_note, payment_receipt_base64 = receipt
  where id = booking.id;
  return jsonb_build_object('code', booking.public_code, 'saved', true);
end;
$$;

create or replace function public.cancel_reservation(
  p_code text,
  p_phone text,
  p_cancel_token text
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  booking public.reservations%rowtype;
  clean_phone text := regexp_replace(
    translate(btrim(p_phone), '۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩', '01234567890123456789'),
    '[^0-9+]', '', 'g'
  );
  booking_start timestamp;
  tehran_now timestamp := now() at time zone 'Asia/Tehran';
begin
  if p_code is null or p_code !~* '^BV-[0-9A-F]{10}$'
     or p_cancel_token is null or p_cancel_token !~ '^[0-9a-f]{32}$' then
    raise exception using message = 'کد لغو معتبر نیست', errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(7110900123456789);
  select * into booking
  from public.reservations
  where public_code = upper(p_code) and phone = clean_phone and source = 'online'
  for update;
  if not found or booking.cancel_token_hash is null
     or booking.cancel_token_hash <>
       encode(extensions.digest(convert_to(p_cancel_token, 'UTF8'), 'sha256'), 'hex') then
    raise exception using message = 'کد پیگیری، تلفن یا کد محرمانه درست نیست', errcode = '28000';
  end if;
  if booking.status not in ('pending', 'reserved', 'busy', 'settled') then
    raise exception using message = 'این رزرو قبلاً لغو یا رد شده است', errcode = 'P0001';
  end if;

  booking_start := booking.service_day + make_interval(mins => booking.start_minute);
  if booking_start <= tehran_now then
    raise exception using message = 'زمان شروع رزرو گذشته است و امکان لغو آنلاین وجود ندارد', errcode = 'P0001';
  end if;

  update public.reservations
  set status = 'cancelled', active = false
  where id = booking.id;
  return jsonb_build_object(
    'code', booking.public_code,
    'status', 'cancelled',
    'non_refundable', booking_start < tehran_now + interval '24 hours'
  );
end;
$$;

create or replace function public.sync_restaurant_v3(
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
  sync_result jsonb;
  request_rows jsonb;
begin
  sync_result := public.sync_restaurant_v2(p_token, p_tables, p_bookings, p_settings);

  select coalesce(jsonb_agg(
    request_data.item || jsonb_build_object(
      'payment_note', r.payment_note,
      'payment_receipt_base64', r.payment_receipt_base64
    ) order by r.created_at
  ), '[]'::jsonb)
  into request_rows
  from jsonb_array_elements(coalesce(sync_result->'requests', '[]'::jsonb)) as request_data(item)
  join public.reservations r on r.id = (request_data.item->>'id')::bigint;

  return jsonb_set(sync_result, '{requests}', request_rows, true);
end;
$$;

revoke all on function public.create_reservation(text, text, date, integer, integer, integer) from public;
grant execute on function public.create_reservation(text, text, date, integer, integer, integer) to anon, authenticated;

revoke all on function public.submit_reservation_payment(text, text, text, text, text) from public;
grant execute on function public.submit_reservation_payment(text, text, text, text, text) to anon, authenticated;

revoke all on function public.cancel_reservation(text, text, text) from public;
grant execute on function public.cancel_reservation(text, text, text) to anon, authenticated;

revoke all on function public.sync_restaurant_v3(text, jsonb, jsonb, jsonb) from public;
grant execute on function public.sync_restaurant_v3(text, jsonb, jsonb, jsonb) to anon, authenticated;
