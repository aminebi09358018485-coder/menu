create table if not exists public.reservation_menu_catalog (
  item_name text not null,
  category text not null,
  unit_price_toman bigint not null check (unit_price_toman > 0),
  primary key (item_name, category)
);

insert into public.reservation_menu_catalog (item_name, category, unit_price_toman) values
  ('پیتزا مخصوص بورلی', 'پیتزاها', 1450000),
  ('پیتزا چیکن باربیکیو', 'پیتزاها', 1100000),
  ('پیتزا چانو', 'پیتزاها', 1400000),
  ('پیتزا سیر و استیک', 'پیتزاها', 1400000),
  ('پیتزا رست بیف', 'پیتزاها', 1300000),
  ('پیتزا پپرونی', 'پیتزاها', 1050000),
  ('پیتزا چیکن پستو', 'پیتزاها', 1250000),
  ('دیس شاهانه بورلی (۵ نفره)', 'غذای ایرانی', 7200000),
  ('دیس مخصوص (۳ نفره)', 'غذای ایرانی', 5400000),
  ('چلو برگ مخصوص', 'غذای ایرانی', 2050000),
  ('چلو ماهیچه گوسفندی', 'غذای ایرانی', 2300000),
  ('چلو پس‌گردنی گوسفندی', 'غذای ایرانی', 2300000),
  ('چلو کباب بختیاری', 'غذای ایرانی', 1700000),
  ('چلو کوبیده مخصوص', 'غذای ایرانی', 1150000),
  ('چلو جوجه‌کباب مخصوص', 'غذای ایرانی', 950000),
  ('خوراک کوبیده', 'غذای ایرانی', 900000),
  ('خوراک جوجه', 'غذای ایرانی', 750000),
  ('بال و ماهیچه', 'غذای ایرانی', 700000),
  ('برنج ایرانی', 'غذای ایرانی', 250000),
  ('پاستا چیکن آلفردو', 'غذای فرنگی', 850000),
  ('پاستا بیف آلفردو', 'غذای فرنگی', 950000),
  ('سالاد سزار گریل', 'غذای فرنگی', 790000),
  ('سالاد سزار سوخاری', 'غذای فرنگی', 890000),
  ('استیک چیکن', 'استیک، سوخاری و کالزونه', 1150000),
  ('سوخاری ۲ تکه', 'استیک، سوخاری و کالزونه', 720000),
  ('سوخاری ۳ تکه', 'استیک، سوخاری و کالزونه', 870000),
  ('کالزونه (پیده) چیکن', 'استیک، سوخاری و کالزونه', 1100000),
  ('کالزونه (پیده) رست بیف', 'استیک، سوخاری و کالزونه', 1350000),
  ('برگر مخصوص بورلی', 'برگر', 1050000),
  ('ماشروم برگر', 'برگر', 950000),
  ('چیز برگر', 'برگر', 880000),
  ('کلاسیک برگر', 'برگر', 850000),
  ('چیکن برگر', 'برگر', 730000),
  ('سیب‌زمینی قارچ و بیکن', 'پیش غذا', 590000),
  ('سیب‌زمینی پنیری', 'پیش غذا', 490000),
  ('سیب‌زمینی کلاسیک', 'پیش غذا', 330000),
  ('سوپ خامه‌ای', 'پیش غذا', 200000),
  ('سالاد فصل', 'پیش غذا', 190000),
  ('سالاد کلم', 'پیش غذا', 250000),
  ('ماست و خیار', 'پیش غذا', 150000),
  ('زیتون سبز', 'پیش غذا', 200000),
  ('زیتون پرورده', 'پیش غذا', 280000),
  ('قهوه ترک', 'نوشیدنی گرم', 280000),
  ('اسپرسو اسپشیال', 'نوشیدنی گرم', 250000),
  ('لاته', 'نوشیدنی گرم', 320000),
  ('کاپوچینو', 'نوشیدنی گرم', 270000),
  ('آمریکانو اسپشیال', 'نوشیدنی گرم', 230000),
  ('موکا', 'نوشیدنی گرم', 280000),
  ('هات چاکلت', 'نوشیدنی گرم', 310000),
  ('وایت چاکلت', 'نوشیدنی گرم', 310000),
  ('کارامل ماکیاتو', 'نوشیدنی گرم', 290000),
  ('چای ماسالا', 'نوشیدنی گرم', 260000),
  ('آیس آمریکانو اسپشیال', 'نوشیدنی سرد', 260000),
  ('آیس لاته', 'نوشیدنی سرد', 270000),
  ('آیس موکا', 'نوشیدنی سرد', 270000),
  ('آفوگاتو', 'نوشیدنی سرد', 285000),
  ('بلک بری', 'نوشیدنی سرد', 260000),
  ('آیس کارامل ماکیاتو', 'نوشیدنی سرد', 275000),
  ('آب پرتقال', 'نوشیدنی طبیعی', 270000),
  ('آب آناناس', 'نوشیدنی طبیعی', 310000),
  ('آب هندوانه', 'نوشیدنی طبیعی', 175000),
  ('آب طالبی', 'نوشیدنی طبیعی', 240000),
  ('شیرموز', 'نوشیدنی طبیعی', 290000),
  ('آب انبه', 'نوشیدنی طبیعی', 330000),
  ('شیک توت‌فرنگی', 'شیک‌ها', 340000),
  ('شیک نوتلا', 'شیک‌ها', 390000),
  ('شیک کارامل', 'شیک‌ها', 340000),
  ('شیک کره بادام‌زمینی', 'شیک‌ها', 360000),
  ('لوتوس', 'شیک‌ها', 370000),
  ('شیک انبه', 'شیک‌ها', 340000),
  ('شیک شکلاتی موز', 'شیک‌ها', 380000),
  ('شیک اسپرسو', 'شیک‌ها', 330000),
  ('معجون', 'شیک‌ها', 480000),
  ('بستنی مخصوص بورلی', 'شیک‌ها', 450000),
  ('توت‌فرنگی آناناس', 'اسموتی‌ها', 340000),
  ('پرتقال انبه', 'اسموتی‌ها', 320000),
  ('پرتقال آناناس', 'اسموتی‌ها', 290000),
  ('استوایی', 'اسموتی‌ها', 370000),
  ('موز ملون', 'اسموتی‌ها', 330000),
  ('بلوهاوایی', 'موکتل‌ها', 310000),
  ('موهیتو', 'موکتل‌ها', 280000),
  ('لیموناد', 'موکتل‌ها', 260000),
  ('انبه', 'موکتل‌ها', 300000),
  ('بلوبری', 'موکتل‌ها', 310000),
  ('استوایی', 'موکتل‌ها', 350000),
  ('تیرامیسو', 'دسرها', 280000),
  ('کیک خیس شکلاتی', 'دسرها', 290000),
  ('چیزکیک نوتلا', 'دسرها', 310000),
  ('کیک پسته‌ای', 'دسرها', 320000),
  ('نوشابه فلزی', 'نوشیدنی', 100000),
  ('دلستر فلزی', 'نوشیدنی', 140000),
  ('دوغ فلزی', 'نوشیدنی', 110000),
  ('آب معدنی', 'نوشیدنی', 50000),
  ('آب معدنی شیشه‌ای', 'نوشیدنی', 70000),
  ('سرویس معمولی', 'چایخانه', 575000),
  ('سرویس VIP', 'چایخانه', 745000),
  ('چای قوری', 'چایخانه', 250000),
  ('میکس زعفرانی', 'دمنوش و چای', 350000),
  ('چای بابونه', 'دمنوش و چای', 170000),
  ('گل‌گاوزبان', 'دمنوش و چای', 180000),
  ('قلیان سرویس معمولی', 'قلیان', 1150000),
  ('قلیان سرویس VIP', 'قلیان', 1490000)
on conflict (item_name, category) do update
set unit_price_toman = excluded.unit_price_toman;

create sequence if not exists public.reservation_invoice_number_seq;

create table if not exists public.reservation_invoices (
  id bigint generated always as identity primary key,
  reservation_id bigint not null unique references public.reservations(id) on delete restrict,
  invoice_number text not null unique,
  revision integer not null check (revision > 0),
  status text not null check (status in ('issued', 'voided')),
  items jsonb not null check (jsonb_typeof(items) = 'array'),
  food_total_toman bigint not null check (food_total_toman >= 0),
  deposit_toman bigint not null check (deposit_toman >= 0),
  total_toman bigint not null check (total_toman >= 0),
  paid_toman bigint not null check (paid_toman >= 0),
  receipt_data bytea,
  receipt_mime text,
  receipt_filename text,
  receipt_sha256 text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint reservation_invoice_balance_check check (total_toman = food_total_toman + deposit_toman),
  constraint reservation_invoice_receipt_check check (
    (receipt_data is null and receipt_mime is null and receipt_filename is null and receipt_sha256 is null)
    or (receipt_data is not null and receipt_mime is not null and receipt_filename is not null and receipt_sha256 is not null)
  )
);

create table if not exists public.reservation_invoice_events (
  id bigint generated always as identity primary key,
  invoice_id bigint not null references public.reservation_invoices(id) on delete restrict,
  reservation_id bigint not null references public.reservations(id) on delete restrict,
  invoice_number text not null,
  revision integer not null,
  event_type text not null check (event_type in ('new', 'amended', 'voided')),
  payload jsonb not null,
  receipt_data bytea,
  receipt_mime text,
  receipt_filename text,
  created_at timestamptz not null default now(),
  acknowledged_at timestamptz,
  constraint reservation_invoice_event_receipt_check check (
    (receipt_data is null and receipt_mime is null and receipt_filename is null)
    or (receipt_data is not null and receipt_mime is not null and receipt_filename is not null)
  )
);

create index if not exists reservation_invoice_events_pending_idx
  on public.reservation_invoice_events(id) where acknowledged_at is null;

alter table public.reservation_invoices enable row level security;
alter table public.reservation_invoice_events enable row level security;
revoke all on public.reservation_invoices, public.reservation_invoice_events
  from public, anon, authenticated;
alter table public.reservation_menu_catalog enable row level security;
revoke all on public.reservation_menu_catalog from public, anon, authenticated;
revoke all on sequence public.reservation_invoice_number_seq,
  public.reservation_invoices_id_seq, public.reservation_invoice_events_id_seq
  from public, anon, authenticated;

create or replace function public.save_reservation_invoice(
  p_code text,
  p_phone text,
  p_items jsonb,
  p_paid_toman bigint,
  p_receipt_base64 text,
  p_receipt_mime text,
  p_receipt_filename text,
  p_action text default 'save'
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  booking public.reservations%rowtype;
  current_invoice public.reservation_invoices%rowtype;
  invoice_id bigint;
  new_invoice_number text;
  normalized_items jsonb;
  food_total bigint;
  deposit_value bigint;
  total_value bigint;
  paid_value bigint;
  receipt_value bytea;
  receipt_hash text;
  receipt_mime_value text;
  receipt_filename_value text;
  next_revision integer;
  change_type text;
  event_payload jsonb;
  order_line record;
  has_invoice boolean;
  normalized_phone text := regexp_replace(
    translate(btrim(p_phone), '۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩', '01234567890123456789'),
    '[^0-9+]', '', 'g'
  );
  deadline timestamptz;
begin
  if p_code is null or p_code !~* '^BV-[0-9A-F]{10}$'
     or normalized_phone !~ '^[+]?[0-9]{8,15}$' then
    raise exception using message = 'شماره پیگیری یا تلفن درست نیست', errcode = '22023';
  end if;

  select * into booking
  from public.reservations
  where public_code = upper(p_code) and phone = normalized_phone and source = 'online'
  for update;
  if not found then
    raise exception using message = 'رزروی با این شماره پیگیری و تلفن پیدا نشد', errcode = 'P0002';
  end if;
  if booking.status not in ('reserved', 'busy', 'settled') then
    raise exception using message = 'برای رزرو تأییدنشده امکان ثبت فاکتور وجود ندارد', errcode = 'P0001';
  end if;

  deadline := ((booking.service_day + time '00:00') at time zone 'Asia/Tehran')
    + booking.start_minute * interval '1 minute' - interval '3 hours';
  if now() >= deadline then
    raise exception using message = 'مهلت ویرایش فاکتور، سه ساعت پیش از رزرو، تمام شده است', errcode = 'P0001';
  end if;
  if p_action is null or p_action not in ('save', 'void') then
    raise exception using message = 'درخواست فاکتور نامعتبر است', errcode = '22023';
  end if;

  select * into current_invoice
  from public.reservation_invoices
  where reservation_id = booking.id
  for update;
  has_invoice := found;

  if p_action = 'void' then
    if not has_invoice or current_invoice.status = 'voided' then
      raise exception using message = 'فاکتور فعالی برای ابطال وجود ندارد', errcode = 'P0002';
    end if;
    next_revision := current_invoice.revision + 1;
    update public.reservation_invoices
    set status = 'voided', revision = next_revision, updated_at = now()
    where id = current_invoice.id;
    event_payload := jsonb_build_object(
      'code', booking.public_code, 'name', booking.name, 'phone', booking.phone,
      'service_day', booking.service_day, 'start_minute', booking.start_minute,
      'invoice_number', current_invoice.invoice_number, 'revision', next_revision,
      'event_type', 'voided', 'status', 'voided',
      'items', current_invoice.items, 'food_total_toman', current_invoice.food_total_toman,
      'deposit_toman', current_invoice.deposit_toman, 'total_toman', current_invoice.total_toman,
      'paid_toman', current_invoice.paid_toman,
      'balance_toman', current_invoice.total_toman - current_invoice.paid_toman
    );
    insert into public.reservation_invoice_events
      (invoice_id, reservation_id, invoice_number, revision, event_type, payload)
    values
      (current_invoice.id, booking.id, current_invoice.invoice_number, next_revision, 'voided', event_payload);
    return jsonb_build_object(
      'invoice_number', current_invoice.invoice_number, 'revision', next_revision,
      'event_type', 'voided', 'status', 'voided'
    );
  end if;

  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) > 80 then
    raise exception using message = 'اقلام فاکتور معتبر نیست', errcode = '22023';
  end if;
  if p_paid_toman is null or p_paid_toman < 0 or p_paid_toman > 1000000000 then
    raise exception using message = 'مبلغ واریزی معتبر نیست', errcode = '22023';
  end if;
  if p_receipt_base64 is null then
    receipt_value := case when has_invoice then current_invoice.receipt_data else null end;
    receipt_mime_value := case when has_invoice then current_invoice.receipt_mime else null end;
    receipt_filename_value := case when has_invoice then current_invoice.receipt_filename else null end;
  else
    if length(p_receipt_base64) < 4 or length(p_receipt_base64) > 2800000
       or length(p_receipt_base64) % 4 <> 0
       or p_receipt_base64 !~ '^[A-Za-z0-9+/]*={0,2}$'
       or p_receipt_mime is null
       or p_receipt_mime not in ('image/jpeg', 'image/png', 'image/webp', 'application/pdf')
       or p_receipt_filename is null or p_receipt_filename !~ '^[A-Za-z0-9._-]{1,120}$' then
      raise exception using message = 'فایل رسید نامعتبر است یا حجم آن بیش از حد مجاز است', errcode = '22023';
    end if;
    receipt_value := decode(p_receipt_base64, 'base64');
    receipt_mime_value := p_receipt_mime;
    receipt_filename_value := p_receipt_filename;
    if octet_length(receipt_value) > 2097152 then
      raise exception using message = 'حجم رسید باید حداکثر ۲ مگابایت باشد', errcode = '22023';
    end if;
  end if;
  if p_paid_toman > 0 and receipt_value is null then
    raise exception using message = 'برای ثبت مبلغ واریزی، تصویر رسید لازم است', errcode = '22023';
  end if;

  select
    coalesce(jsonb_agg(jsonb_build_object(
      'name', btrim(x.name),
      'category', btrim(x.category),
      'quantity', x.quantity,
      'unit_price_toman', x.unit_price_toman,
      'line_total_toman', x.quantity::bigint * x.unit_price_toman
    ) order by x.ordinality), '[]'::jsonb),
    coalesce(sum(x.quantity::bigint * x.unit_price_toman), 0)
  into normalized_items, food_total
  from jsonb_to_recordset(p_items) with ordinality
    as x(name text, category text, quantity integer, unit_price_toman bigint, ordinality bigint)
  where true;

  for order_line in
    select * from jsonb_to_recordset(p_items)
      as x(name text, category text, quantity integer, unit_price_toman bigint)
  loop
    if order_line.name is null or char_length(btrim(order_line.name)) not between 1 and 100
       or order_line.category is null or char_length(btrim(order_line.category)) not between 1 and 80
       or order_line.quantity is null or order_line.quantity not between 1 and 20
       or order_line.unit_price_toman is null or order_line.unit_price_toman not between 1 and 100000000
       or not exists (
         select 1 from public.reservation_menu_catalog item
         where item.item_name = btrim(order_line.name)
           and item.category = btrim(order_line.category)
           and item.unit_price_toman = order_line.unit_price_toman
       ) and not (
         has_invoice and current_invoice.status = 'issued'
         and exists (
           select 1
           from jsonb_to_recordset(current_invoice.items)
             as saved(name text, category text, unit_price_toman bigint)
           where saved.name = btrim(order_line.name)
             and saved.category = btrim(order_line.category)
             and saved.unit_price_toman = order_line.unit_price_toman
         )
       ) then
      raise exception using message = 'یکی از اقلام سفارش معتبر نیست', errcode = '22023';
    end if;
  end loop;

  if food_total > 100000000000 then
    raise exception using message = 'مبلغ فاکتور بیش از حد مجاز است', errcode = '22023';
  end if;
  deposit_value := round(booking.required_deposit::numeric / 10)::bigint;
  total_value := food_total + deposit_value;
  paid_value := p_paid_toman;
  receipt_hash := case when receipt_value is null then null
    else encode(digest(receipt_value, 'sha256'), 'hex') end;

  if has_invoice and current_invoice.status = 'issued'
     and current_invoice.items = normalized_items
     and current_invoice.paid_toman = paid_value
     and current_invoice.receipt_sha256 is not distinct from receipt_hash
     and current_invoice.receipt_mime is not distinct from receipt_mime_value
     and current_invoice.receipt_filename is not distinct from receipt_filename_value then
    return jsonb_build_object(
      'invoice_number', current_invoice.invoice_number, 'revision', current_invoice.revision,
      'event_type', 'unchanged', 'status', current_invoice.status,
      'food_total_toman', current_invoice.food_total_toman,
      'deposit_toman', current_invoice.deposit_toman, 'total_toman', current_invoice.total_toman,
      'paid_toman', current_invoice.paid_toman,
      'balance_toman', current_invoice.total_toman - current_invoice.paid_toman
    );
  end if;

  if not has_invoice or current_invoice.status = 'voided' then
    new_invoice_number := 'BVF-' || to_char(now() at time zone 'Asia/Tehran', 'YY')
      || '-' || lpad(nextval('public.reservation_invoice_number_seq')::text, 7, '0');
    next_revision := 1;
    change_type := 'new';
    insert into public.reservation_invoices (
      reservation_id, invoice_number, revision, status, items, food_total_toman,
      deposit_toman, total_toman, paid_toman, receipt_data, receipt_mime,
      receipt_filename, receipt_sha256
    ) values (
      booking.id, new_invoice_number, next_revision, 'issued', normalized_items,
      food_total, deposit_value, total_value, paid_value, receipt_value,
      receipt_mime_value, receipt_filename_value,
      receipt_hash
    )
    on conflict (reservation_id) do update
      set invoice_number = excluded.invoice_number, revision = excluded.revision,
          status = excluded.status, items = excluded.items,
          food_total_toman = excluded.food_total_toman, deposit_toman = excluded.deposit_toman,
          total_toman = excluded.total_toman, paid_toman = excluded.paid_toman,
          receipt_data = excluded.receipt_data, receipt_mime = excluded.receipt_mime,
          receipt_filename = excluded.receipt_filename, receipt_sha256 = excluded.receipt_sha256,
          updated_at = now()
    returning id into invoice_id;
  else
    new_invoice_number := current_invoice.invoice_number;
    next_revision := current_invoice.revision + 1;
    change_type := 'amended';
    invoice_id := current_invoice.id;
    update public.reservation_invoices
    set revision = next_revision, status = 'issued', items = normalized_items,
        food_total_toman = food_total, deposit_toman = deposit_value,
        total_toman = total_value, paid_toman = paid_value,
        receipt_data = receipt_value,
        receipt_mime = receipt_mime_value,
        receipt_filename = receipt_filename_value,
        receipt_sha256 = receipt_hash, updated_at = now()
    where id = invoice_id;
  end if;

  event_payload := jsonb_build_object(
    'code', booking.public_code, 'name', booking.name, 'phone', booking.phone,
    'service_day', booking.service_day, 'start_minute', booking.start_minute,
    'invoice_number', new_invoice_number, 'revision', next_revision,
    'event_type', change_type, 'status', 'issued',
    'items', normalized_items, 'food_total_toman', food_total,
    'deposit_toman', deposit_value, 'total_toman', total_value,
    'paid_toman', paid_value, 'balance_toman', total_value - paid_value,
    'receipt_filename', receipt_filename_value,
    'receipt_mime', receipt_mime_value
  );
  insert into public.reservation_invoice_events (
    invoice_id, reservation_id, invoice_number, revision, event_type, payload,
    receipt_data, receipt_mime, receipt_filename
  ) values (
    invoice_id, booking.id, new_invoice_number, next_revision, change_type, event_payload,
    receipt_value, receipt_mime_value, receipt_filename_value
  );

  return jsonb_build_object(
    'invoice_number', new_invoice_number, 'revision', next_revision,
    'event_type', change_type, 'status', 'issued',
    'food_total_toman', food_total, 'deposit_toman', deposit_value,
    'total_toman', total_value, 'paid_toman', paid_value,
    'balance_toman', total_value - paid_value
  );
end;
$$;

create or replace function public.reservation_invoice_status(p_code text, p_phone text)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  booking public.reservations%rowtype;
  invoice public.reservation_invoices%rowtype;
  deadline timestamptz;
begin
  select * into booking from public.reservations
  where public_code = upper(p_code) and phone = regexp_replace(
    translate(btrim(p_phone), '۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩', '01234567890123456789'),
    '[^0-9+]', '', 'g'
  ) and source = 'online';
  if not found then
    raise exception using message = 'رزروی با این شماره پیگیری و تلفن پیدا نشد', errcode = 'P0002';
  end if;
  select * into invoice from public.reservation_invoices where reservation_id = booking.id;
  if not found then
    deadline := ((booking.service_day + time '00:00') at time zone 'Asia/Tehran')
      + booking.start_minute * interval '1 minute' - interval '3 hours';
    return jsonb_build_object(
      'status', 'not_created', 'editable_until', deadline, 'editable', now() < deadline
    );
  end if;
  deadline := ((booking.service_day + time '00:00') at time zone 'Asia/Tehran')
    + booking.start_minute * interval '1 minute' - interval '3 hours';
  return jsonb_build_object(
    'invoice_number', invoice.invoice_number, 'revision', invoice.revision,
    'status', invoice.status, 'items', invoice.items,
    'food_total_toman', invoice.food_total_toman, 'deposit_toman', invoice.deposit_toman,
    'total_toman', invoice.total_toman, 'paid_toman', invoice.paid_toman,
    'balance_toman', invoice.total_toman - invoice.paid_toman,
    'receipt_filename', invoice.receipt_filename,
    'editable_until', deadline, 'editable', now() < deadline
  );
end;
$$;

create or replace function public.pending_reservation_invoice_events(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
begin
  if p_token is null or not exists (
    select 1 from public.integration_credentials
    where singleton
      and token_hash = encode(digest(convert_to(p_token, 'UTF8'), 'sha256'), 'hex')
  ) then
    raise exception using message = 'اعتبار همگام‌سازی نامعتبر است', errcode = '28000';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
      'event_id', e.id, 'invoice_number', e.invoice_number,
      'revision', e.revision, 'event_type', e.event_type,
      'created_at', e.created_at, 'payload', e.payload
    ) order by e.id)
    from (
      select * from public.reservation_invoice_events
      where acknowledged_at is null order by id limit 100
    ) e
  ), '[]'::jsonb);
end;
$$;

create or replace function public.reservation_invoice_event_receipt(p_token text, p_event_id bigint)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  receipt public.reservation_invoice_events%rowtype;
begin
  if p_token is null or not exists (
    select 1 from public.integration_credentials
    where singleton
      and token_hash = encode(digest(convert_to(p_token, 'UTF8'), 'sha256'), 'hex')
  ) then
    raise exception using message = 'اعتبار همگام‌سازی نامعتبر است', errcode = '28000';
  end if;
  select * into receipt from public.reservation_invoice_events where id = p_event_id;
  if not found then
    raise exception using message = 'رویداد فاکتور پیدا نشد', errcode = 'P0002';
  end if;
  return jsonb_build_object(
    'filename', receipt.receipt_filename, 'mime', receipt.receipt_mime,
    'base64', case when receipt.receipt_data is null then null else encode(receipt.receipt_data, 'base64') end
  );
end;
$$;

create or replace function public.acknowledge_reservation_invoice_event(p_token text, p_event_id bigint)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
begin
  if p_token is null or not exists (
    select 1 from public.integration_credentials
    where singleton
      and token_hash = encode(digest(convert_to(p_token, 'UTF8'), 'sha256'), 'hex')
  ) then
    raise exception using message = 'اعتبار همگام‌سازی نامعتبر است', errcode = '28000';
  end if;
  update public.reservation_invoice_events
  set acknowledged_at = now()
  where id = p_event_id and acknowledged_at is null;
  if not found then
    raise exception using message = 'رویداد فاکتور قبلاً دریافت شده یا پیدا نشد', errcode = 'P0002';
  end if;
  return jsonb_build_object('event_id', p_event_id, 'acknowledged', true);
end;
$$;

revoke all on function public.save_reservation_invoice(text, text, jsonb, bigint, text, text, text, text)
  from public;
grant execute on function public.save_reservation_invoice(text, text, jsonb, bigint, text, text, text, text)
  to anon, authenticated;
revoke all on function public.reservation_invoice_status(text, text) from public;
grant execute on function public.reservation_invoice_status(text, text) to anon, authenticated;
revoke all on function public.pending_reservation_invoice_events(text) from public;
grant execute on function public.pending_reservation_invoice_events(text) to anon, authenticated;
revoke all on function public.reservation_invoice_event_receipt(text, bigint) from public;
grant execute on function public.reservation_invoice_event_receipt(text, bigint) to anon, authenticated;
revoke all on function public.acknowledge_reservation_invoice_event(text, bigint) from public;
grant execute on function public.acknowledge_reservation_invoice_event(text, bigint) to anon, authenticated;
