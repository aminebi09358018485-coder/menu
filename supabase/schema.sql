create extension if not exists pgcrypto with schema extensions;

create table if not exists public.restaurant_tables (
  table_no integer primary key check (table_no between 1 and 9999),
  hall text not null,
  seats integer not null check (seats between 1 and 20),
  active boolean not null default true
);

insert into public.restaurant_tables (table_no, hall, seats)
values
  (1, 'سالن اصلی', 2),
  (2, 'سالن اصلی', 2),
  (3, 'سالن اصلی', 4),
  (4, 'سالن اصلی', 4),
  (5, 'سالن اصلی', 6),
  (6, 'سالن اصلی', 8),
  (7, 'تراس', 2),
  (8, 'تراس', 4),
  (9, 'تراس', 4),
  (10, 'VIP', 6),
  (11, 'VIP', 10)
on conflict (table_no) do nothing;

create table if not exists public.restaurant_settings (
  singleton boolean primary key default true check (singleton),
  sync_enabled boolean not null default false,
  last_sync_at timestamptz
);

create table if not exists public.integration_credentials (
  singleton boolean primary key default true check (singleton),
  token_hash text not null
);

insert into public.integration_credentials (singleton, token_hash)
values (true, '10b8dbda092d69d5b7896895af90f8fb5ab3e856e47fa83951af753cdb7a01a2')
on conflict (singleton) do nothing;

insert into public.restaurant_settings (singleton, sync_enabled)
values (true, false)
on conflict (singleton) do nothing;

create table if not exists public.reservations (
  id bigint generated always as identity primary key,
  table_no integer not null references public.restaurant_tables(table_no),
  service_day date not null,
  start_minute smallint not null check (start_minute between 0 and 1439),
  duration_minutes smallint not null check (duration_minutes between 1 and 1440),
  name text not null check (char_length(name) between 2 and 80),
  phone text not null default '' check (phone = '' or char_length(phone) between 8 and 16),
  guests smallint not null check (guests between 1 and 20),
  title text not null default '',
  occasion text not null default '',
  insta text not null default '',
  total bigint not null default 0 check (total >= 0),
  deposit bigint not null default 0 check (deposit >= 0),
  status text not null default 'confirmed' check (status in ('confirmed', 'reserved', 'busy', 'settled', 'cancelled')),
  active boolean not null default true,
  source text not null default 'online' check (source in ('online', 'staff')),
  source_id text unique,
  created_at timestamptz not null default now(),
  constraint reservation_day_start_valid check (start_minute + duration_minutes <= 1440)
);

alter table public.restaurant_tables enable row level security;
alter table public.restaurant_settings enable row level security;
alter table public.integration_credentials enable row level security;
alter table public.reservations enable row level security;

revoke all on table public.restaurant_tables from anon, authenticated;
revoke all on table public.restaurant_settings from anon, authenticated;
revoke all on table public.integration_credentials from anon, authenticated;
revoke all on table public.reservations from anon, authenticated;
revoke all on sequence public.reservations_id_seq from anon, authenticated;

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
  chosen_table public.restaurant_tables%rowtype;
  booking_id bigint;
  clean_name text := btrim(p_name);
  clean_phone text := regexp_replace(
    translate(btrim(p_phone), '۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩', '01234567890123456789'),
    '[^0-9+]', '', 'g'
  );
  tehran_today date := (now() at time zone 'Asia/Tehran')::date;
begin
  if not exists (
    select 1 from public.restaurant_settings
    where singleton and sync_enabled and last_sync_at > now() - interval '2 minutes'
  ) then
    raise exception using message = 'رزرو آنلاین موقتاً غیرفعال است؛ همگام‌سازی رستوران در دسترس نیست', errcode = 'P0001';
  end if;

  if clean_name is null or char_length(clean_name) not between 2 and 80 then
    raise exception using message = 'نام را به‌درستی وارد کنید', errcode = '22023';
  end if;
  if clean_phone !~ '^[+]?[0-9]{8,15}$' then
    raise exception using message = 'شماره تماس را به‌درستی وارد کنید', errcode = '22023';
  end if;
  if p_day is null or p_day < tehran_today or p_day > tehran_today + 90 then
    raise exception using message = 'تاریخ رزرو باید از امروز تا ۹۰ روز آینده باشد', errcode = '22023';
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

  if (select count(*) from public.reservations
      where service_day = p_day and phone = clean_phone and active and status <> 'cancelled') >= 3 then
    raise exception using message = 'برای این شماره، سقف رزرو روزانه تکمیل شده است', errcode = '22023';
  end if;

  select t.* into chosen_table
  from public.restaurant_tables t
  where t.active and t.seats >= p_guests
    and not exists (
      select 1
      from public.reservations r
      where r.table_no = t.table_no
        and r.service_day = p_day
        and r.active and r.status <> 'cancelled'
        and r.start_minute < p_start_minute + p_duration_minutes
        and r.start_minute + r.duration_minutes > p_start_minute
    )
  order by t.seats, t.table_no
  limit 1
  for update of t;

  if not found then
    raise exception using message = 'در این ساعت میز مناسبی خالی نیست؛ ساعت دیگری انتخاب کنید', errcode = 'P0001';
  end if;

  insert into public.reservations
    (table_no, service_day, start_minute, duration_minutes, name, phone, guests, source)
  values
    (chosen_table.table_no, p_day, p_start_minute, p_duration_minutes, clean_name, clean_phone, p_guests, 'online')
  returning id into booking_id;

  update public.reservations
  set source_id = 'online:' || booking_id::text
  where id = booking_id;

  return jsonb_build_object(
    'code', lpad(booking_id::text, 6, '0'),
    'table_no', chosen_table.table_no
  );
end;
$$;

revoke all on function public.create_reservation(text, text, date, integer, integer, integer) from public;
revoke all on function public.create_reservation(text, text, date, integer, integer, integer) from anon, authenticated;
grant execute on function public.create_reservation(text, text, date, integer, integer, integer) to anon, authenticated;

create or replace function public.sync_restaurant(
  p_token text,
  p_tables jsonb,
  p_bookings jsonb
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
begin
  if p_token is null or not exists (
    select 1
    from public.integration_credentials
    where singleton
      and token_hash = encode(digest(convert_to(p_token, 'UTF8'), 'sha256'), 'hex')
  ) then
    raise exception using message = 'اعتبار همگام‌سازی نامعتبر است', errcode = '28000';
  end if;
  if p_tables is null or p_bookings is null
     or jsonb_typeof(p_tables) <> 'array' or jsonb_array_length(p_tables) = 0
     or jsonb_typeof(p_bookings) <> 'array' then
    raise exception using message = 'داده‌ی همگام‌سازی نامعتبر است', errcode = '22023';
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
       or item.status is null
       or item.status not in ('confirmed', 'reserved', 'busy', 'settled', 'cancelled')
       or item.start_minute not between 0 and 1439
       or item.duration_minutes not between 1 and 1440
       or item.start_minute + item.duration_minutes > 1440 then
      raise exception using message = 'اطلاعات رزرو همگام‌سازی‌شده نامعتبر است', errcode = '22023';
    end if;

    select id into existing_id
    from public.reservations
    where source_id = item.source_id;

    if coalesce(item.active, true) and item.status <> 'cancelled' then
      if not exists (
        select 1 from public.restaurant_tables
        where table_no = item.table_no and active and seats >= item.guests
      ) then
        raise exception using message = 'میز رزرو با چیدمان فعلی سازگار نیست', errcode = '22023';
      end if;
      if exists (
        select 1 from public.reservations r
        where r.table_no = item.table_no and r.service_day = item.service_day
          and r.active and r.status <> 'cancelled' and r.id <> coalesce(existing_id, -1)
          and r.start_minute < item.start_minute + item.duration_minutes
          and r.start_minute + r.duration_minutes > item.start_minute
      ) then
        raise exception using message = 'تداخل با رزرو آنلاین یا رزرو دیگری وجود دارد', errcode = '23P01';
      end if;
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
  set sync_enabled = true, last_sync_at = now()
  where singleton;

  select coalesce(jsonb_agg(to_jsonb(r) order by r.service_day, r.start_minute), '[]'::jsonb)
  into online_rows
  from public.reservations r
  where r.source = 'online'
    and r.service_day >= (now() at time zone 'Asia/Tehran')::date - 1;

  return online_rows;
end;
$$;

revoke all on function public.sync_restaurant(text, jsonb, jsonb) from public;
grant execute on function public.sync_restaurant(text, jsonb, jsonb) to anon, authenticated;
