-- ============================================================
-- Tiendas Digitales · esquema para Supabase
-- Ejecutá TODO este archivo en: Supabase > SQL Editor > New query
-- ============================================================

create extension if not exists pgcrypto;

-- ----------------------------
-- Tiendas
-- ----------------------------
create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  slug text not null,
  description text not null default '',
  category text not null default 'General',
  whatsapp text not null default '',
  address text not null default '',
  cover_url text,
  logo_url text,
  currency text not null default 'ARS',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ----------------------------
-- Productos
-- ----------------------------
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  name text not null,
  description text not null default '',
  price numeric(12, 2),
  image_url text,
  image_drive_id text,
  file_url text,
  file_name text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Columnas extra por si el proyecto se creó con una versión anterior
alter table public.stores add column if not exists logo_url text;
alter table public.stores add column if not exists currency text not null default 'ARS';
alter table public.stores add column if not exists updated_at timestamptz not null default now();
alter table public.products add column if not exists image_drive_id text;
alter table public.products add column if not exists file_url text;
alter table public.products add column if not exists file_name text;
alter table public.products add column if not exists updated_at timestamptz not null default now();

-- Una tienda por cuenta de usuario y enlaces únicos
create unique index if not exists stores_owner_id_key on public.stores (owner_id);
create unique index if not exists stores_slug_key on public.stores (slug);

-- ----------------------------
-- Actualización automática de updated_at
-- ----------------------------
create or replace function public.td_set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists td_stores_updated_at on public.stores;
create trigger td_stores_updated_at
before update on public.stores
for each row execute function public.td_set_updated_at();

drop trigger if exists td_products_updated_at on public.products;
create trigger td_products_updated_at
before update on public.products
for each row execute function public.td_set_updated_at();

-- ----------------------------
-- Seguridad (Row Level Security)
-- ----------------------------
alter table public.stores enable row level security;
alter table public.products enable row level security;

-- Tiendas: lectura pública de las activas; el dueño ve y edita la suya.
drop policy if exists "td_stores_public_read" on public.stores;
create policy "td_stores_public_read"
on public.stores for select
using (active = true or owner_id = auth.uid());

drop policy if exists "td_stores_owner_insert" on public.stores;
create policy "td_stores_owner_insert"
on public.stores for insert
to authenticated
with check (owner_id = auth.uid());

drop policy if exists "td_stores_owner_update" on public.stores;
create policy "td_stores_owner_update"
on public.stores for update
to authenticated
using (owner_id = auth.uid())
with check (owner_id = auth.uid());

drop policy if exists "td_stores_owner_delete" on public.stores;
create policy "td_stores_owner_delete"
on public.stores for delete
to authenticated
using (owner_id = auth.uid());

-- Productos: lectura pública solo de productos activos de tiendas activas.
-- El dueño de la tienda puede verlos y editarlos todos.
drop policy if exists "td_products_public_read" on public.products;
create policy "td_products_public_read"
on public.products for select
using (
  (
    active = true
    and exists (
      select 1 from public.stores s
      where s.id = products.store_id and s.active = true
    )
  )
  or exists (
    select 1 from public.stores s
    where s.id = products.store_id and s.owner_id = auth.uid()
  )
);

drop policy if exists "td_products_owner_insert" on public.products;
create policy "td_products_owner_insert"
on public.products for insert
to authenticated
with check (
  exists (
    select 1 from public.stores s
    where s.id = products.store_id and s.owner_id = auth.uid()
  )
);

drop policy if exists "td_products_owner_update" on public.products;
create policy "td_products_owner_update"
on public.products for update
to authenticated
using (
  exists (
    select 1 from public.stores s
    where s.id = products.store_id and s.owner_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.stores s
    where s.id = products.store_id and s.owner_id = auth.uid()
  )
);

drop policy if exists "td_products_owner_delete" on public.products;
create policy "td_products_owner_delete"
on public.products for delete
to authenticated
using (
  exists (
    select 1 from public.stores s
    where s.id = products.store_id and s.owner_id = auth.uid()
  )
);

-- ----------------------------
-- Permisos
-- ----------------------------
grant usage on schema public to anon, authenticated;
grant select on public.stores, public.products to anon;
grant select, insert, update, delete on public.stores, public.products to authenticated;
