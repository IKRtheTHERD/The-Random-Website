-- ============================================================
-- ByteForge Supabase Database Schema
-- Run this in your Supabase SQL Editor:
-- https://supabase.com/dashboard/project/<your-project>/sql
-- ============================================================

-- ============================================================
-- 1. PRODUCTS TABLE
-- Mirrors the TypeScript Product interface in data/products.ts
-- Seed this from the static data file, or manage via Supabase dashboard
-- ============================================================
create table if not exists public.products (
  id           text        primary key,
  name         text        not null,
  brand        text        not null,
  category     text        not null check (category in ('cpu','gpu','motherboard','ram','storage','psu','cooling','case')),
  price        numeric(10,2) not null,
  original_price numeric(10,2),
  rating       numeric(3,2) default 0 check (rating >= 0 and rating <= 5),
  reviews_count int         default 0,
  image        text        not null,
  badge        text        check (badge in ('NEW LAUNCH','HOT DEAL','BESTSELLER','LIMITED')),
  in_stock     boolean     default true,
  stock_count  int         default 0,
  description  text,
  specs        jsonb,
  builder_specs jsonb,
  created_at   timestamptz default now()
);

-- Enable Row Level Security (public read, no public write)
alter table public.products enable row level security;
create policy "Anyone can read products"
  on public.products for select using (true);

-- ============================================================
-- 2. ORDERS TABLE
-- ============================================================
create table if not exists public.orders (
  id             uuid        primary key default gen_random_uuid(),
  order_number   text        unique not null,
  full_name      text        not null,
  email          text        not null,
  address        text        not null,
  city           text        not null,
  state          text        not null,
  zip            text        not null,
  payment_method text        not null default 'card',
  subtotal       numeric(10,2) not null,
  discount_amount numeric(10,2) default 0,
  tax            numeric(10,2) not null,
  shipping       numeric(10,2) default 0,
  total          numeric(10,2) not null,
  promo_code     text,
  status         text        not null default 'processing'
                 check (status in ('processing','confirmed','shipped','delivered','cancelled')),
  created_at     timestamptz default now()
);

-- RLS: Only service role can insert/read orders (no public access)
alter table public.orders enable row level security;
-- No public policy needed — API routes use service role key

-- ============================================================
-- 3. ORDER ITEMS TABLE
-- ============================================================
create table if not exists public.order_items (
  id             uuid        primary key default gen_random_uuid(),
  order_id       uuid        not null references public.orders(id) on delete cascade,
  product_id     text        references public.products(id),
  product_name   text        not null,
  product_price  numeric(10,2) not null,
  quantity       int         not null check (quantity > 0),
  created_at     timestamptz default now()
);

alter table public.order_items enable row level security;
-- No public policy — accessed via service role only

-- ============================================================
-- 4. PROMO CODES TABLE
-- ============================================================
create table if not exists public.promo_codes (
  code             text        primary key,
  discount_percent int         not null check (discount_percent > 0 and discount_percent <= 100),
  active           boolean     default true,
  expires_at       timestamptz,
  description      text,
  created_at       timestamptz default now()
);

alter table public.promo_codes enable row level security;
-- No public policy — accessed via service role only

-- Seed initial promo codes
insert into public.promo_codes (code, discount_percent, active, description)
values
  ('BYTE10',   10,  true, '10% off — launch promo'),
  ('LAUNCH20', 20,  true, '20% off — limited time launch'),
  ('WELCOME5',  5,  true, '5% off — new customer welcome')
on conflict (code) do nothing;

-- ============================================================
-- 5. REVIEWS TABLE
-- ============================================================
create table if not exists public.reviews (
  id          uuid        primary key default gen_random_uuid(),
  product_id  text        references public.products(id) on delete set null,
  author      text        not null,
  rating      int         not null check (rating between 1 and 5),
  title       text,
  comment     text,
  verified    boolean     default false,
  rig_specs   text,
  created_at  timestamptz default now()
);

alter table public.reviews enable row level security;
-- Public can read verified reviews
create policy "Anyone can read reviews"
  on public.reviews for select using (true);

-- ============================================================
-- 6. HELPFUL INDEXES
-- ============================================================
create index if not exists idx_products_category on public.products(category);
create index if not exists idx_products_in_stock on public.products(in_stock);
create index if not exists idx_orders_email on public.orders(email);
create index if not exists idx_orders_created_at on public.orders(created_at desc);
create index if not exists idx_order_items_order_id on public.order_items(order_id);
create index if not exists idx_reviews_product_id on public.reviews(product_id);

-- ============================================================
-- Done! Your ByteForge schema is ready.
-- Next steps:
-- 1. Go to your Supabase project Settings > API
-- 2. Copy your Project URL and anon/public key into .env.local
-- 3. Copy the service role key into .env.local as SUPABASE_SERVICE_ROLE_KEY
-- ============================================================
