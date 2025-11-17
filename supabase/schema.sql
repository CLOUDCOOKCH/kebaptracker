-- kebi Tracker Supabase schema
-- Enforces Switzerland-only shops and structured reviews

-- Extensions
create extension if not exists "uuid-ossp";
create extension if not exists pgcrypto;

-- Utility trigger function for updated_at
create or replace function public.set_current_timestamp()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Static cantons table
create table if not exists public.cantons (
  code char(2) primary key,
  name text not null
);

-- User profiles (Auth users live in auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text unique,
  username text unique check (char_length(username) between 3 and 30),
  avatar_url text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create trigger set_profiles_updated_at
before update on public.profiles
for each row execute procedure public.set_current_timestamp();

-- Shops (Switzerland only)
create table if not exists public.shops (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  street text,
  zip varchar(4) not null check (zip ~ '^\\d{4}$'),
  city text not null,
  canton char(2) not null references public.cantons(code),
  country text not null default 'Switzerland' check (country = 'Switzerland'),
  lat numeric(8,5) not null check (lat between 45.80000 and 47.90000),
  lng numeric(8,5) not null check (lng between 5.90000 and 10.60000),
  website text,
  phone text,
  is_halal boolean default false,
  has_veggie boolean default false,
  has_delivery boolean default false,
  open_late boolean default false,
  avg_overall numeric(4,2) default 0,
  review_count integer default 0,
  created_by uuid references public.profiles(id),
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create trigger set_shops_updated_at
before update on public.shops
for each row execute procedure public.set_current_timestamp();

-- Reviews
create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  meat smallint not null check (meat between 1 and 10),
  bread smallint not null check (bread between 1 and 10),
  sauces smallint not null check (sauces between 1 and 10),
  veggies smallint not null check (veggies between 1 and 10),
  portion_value smallint not null check (portion_value between 1 and 10),
  overall smallint not null check (overall between 1 and 10),
  comment text,
  visit_type text not null check (visit_type in ('takeaway', 'eat-in', 'delivery')),
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  unique (shop_id, user_id)
);

create trigger set_reviews_updated_at
before update on public.reviews
for each row execute procedure public.set_current_timestamp();

-- Review photos
create table if not exists public.review_photos (
  id uuid primary key default gen_random_uuid(),
  review_id uuid not null references public.reviews(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  storage_path text not null,
  thumbnail_path text,
  width integer,
  height integer,
  size_bytes integer check (size_bytes <= 5 * 1024 * 1024),
  created_at timestamptz default now()
);

-- Optional tags for future filters
create table if not exists public.shop_tags (
  id uuid primary key default gen_random_uuid(),
  label text unique not null,
  created_at timestamptz default now()
);

create table if not exists public.shop_tag_links (
  shop_id uuid references public.shops(id) on delete cascade,
  tag_id uuid references public.shop_tags(id) on delete cascade,
  primary key (shop_id, tag_id)
);

-- Helper function to update shop aggregates
create or replace function public.update_shop_aggregates(p_shop_id uuid)
returns void
language plpgsql
as $$
  update public.shops s
  set avg_overall = coalesce(sub.avg_overall, 0),
      review_count = coalesce(sub.review_count, 0),
      updated_at = now()
  from (
    select shop_id, avg(overall)::numeric(4,2) as avg_overall, count(*) as review_count
    from public.reviews
    where shop_id = p_shop_id
    group by shop_id
  ) sub
  where s.id = p_shop_id;
$$;

-- Trigger to refresh aggregates after review changes
create or replace function public.refresh_shop_aggregates()
returns trigger
language plpgsql
as $$
begin
  perform public.update_shop_aggregates(coalesce(new.shop_id, old.shop_id));
  return null;
end;
$$;

create trigger reviews_after_change
after insert or update or delete on public.reviews
for each row execute procedure public.refresh_shop_aggregates();

-- Basic RLS policies (enforce Auth ownership and public read access)
alter table public.shops enable row level security;
alter table public.reviews enable row level security;
alter table public.review_photos enable row level security;
alter table public.profiles enable row level security;

create policy "Public read shops" on public.shops for select using (true);
create policy "Public read reviews" on public.reviews for select using (true);
create policy "Public read photos" on public.review_photos for select using (true);
create policy "Users can manage own profile" on public.profiles
  for all using (auth.uid() = id);
create policy "Users can insert shops" on public.shops
  for insert with check (auth.uid() = created_by);
create policy "Users can modify own shops" on public.shops
  for update using (auth.uid() = created_by);
create policy "Users can review" on public.reviews
  for insert with check (auth.uid() = user_id);
create policy "Users edit own reviews" on public.reviews
  for update using (auth.uid() = user_id);
create policy "Users delete own reviews" on public.reviews
  for delete using (auth.uid() = user_id);
create policy "Users add their photos" on public.review_photos
  for insert with check (auth.uid() = user_id);
create policy "Users manage own photos" on public.review_photos
  for update using (auth.uid() = user_id);

-- Seed Swiss cantons
insert into public.cantons (code, name) values
  ('AG','Aargau'), ('AI','Appenzell Innerrhoden'), ('AR','Appenzell Ausserrhoden'),
  ('BE','Bern'), ('BL','Basel-Landschaft'), ('BS','Basel-Stadt'), ('FR','Fribourg'),
  ('GE','Geneva'), ('GL','Glarus'), ('GR','Grisons'), ('JU','Jura'), ('LU','Lucerne'),
  ('NE','Neuchâtel'), ('NW','Nidwalden'), ('OW','Obwalden'), ('SG','St. Gallen'),
  ('SH','Schaffhausen'), ('SO','Solothurn'), ('SZ','Schwyz'), ('TG','Thurgau'),
  ('TI','Ticino'), ('UR','Uri'), ('VD','Vaud'), ('VS','Valais'), ('ZG','Zug'), ('ZH','Zurich')
on conflict (code) do nothing;
