-- CLOMAR STORE V04.5
-- Asegura las columnas del editor y evita que una columna opcional ausente
-- deje vacía la lista administrativa de productos.
-- Ejecutar una sola vez en Supabase > SQL Editor.

alter table public.products
  add column if not exists store_id uuid,
  add column if not exists active boolean default true,
  add column if not exists status text default 'Activo',
  add column if not exists barcode text default '',
  add column if not exists subcategory text default '',
  add column if not exists category_id uuid,
  add column if not exists subcategory_id uuid,
  add column if not exists brand text default '',
  add column if not exists size text default '',
  add column if not exists color text default '',
  add column if not exists description text default '',
  add column if not exists image_path text default '',
  add column if not exists image_urls text[] not null default '{}'::text[],
  add column if not exists catalog_description text default '',
  add column if not exists catalog_original_price numeric(12,2),
  add column if not exists catalog_discount_percent numeric(5,2) not null default 0,
  add column if not exists catalog_discount_active boolean not null default false,
  add column if not exists public_visible boolean not null default false,
  add column if not exists catalog_status text default 'Borrador',
  add column if not exists catalog_featured boolean not null default false,
  add column if not exists catalog_position integer not null default 999,
  add column if not exists catalog_updated_at timestamptz,
  add column if not exists price_status text default 'Pendiente',
  add column if not exists margin_target numeric(8,2) default 50,
  add column if not exists min_price numeric(12,2) default 0,
  add column if not exists price_notes text default '',
  add column if not exists price_updated_at timestamptz,
  add column if not exists price_updated_by uuid,
  add column if not exists stock_min numeric(12,2) default 2,
  add column if not exists created_by uuid;

-- Completa únicamente valores nulos; no modifica precios, nombres, imágenes ni stock.
update public.products
set active = case when lower(trim(coalesce(status, ''))) = 'inactivo' then false else true end
where active is null;

update public.products
set status = case when active = false then 'Inactivo' else 'Activo' end
where status is null or trim(status) = '';

update public.products
set image_urls = '{}'::text[]
where image_urls is null;

update public.products
set catalog_discount_percent = 0,
    catalog_discount_active = false
where catalog_discount_percent is null;

create index if not exists idx_products_store_status_v045
  on public.products(store_id, status, active);

-- Diagnóstico: compare el ID de tienda del perfil con los productos existentes.
-- Si los productos aparecen bajo otro store_id, no cambie ese valor sin confirmar
-- que corresponde a la tienda Clomar Store.
select
  store_id,
  count(*) as total_productos,
  count(*) filter (where coalesce(active, true) = true and lower(coalesce(status, 'Activo')) <> 'inactivo') as productos_activos,
  count(*) filter (where coalesce(public_visible, false) = true and coalesce(catalog_status, '') = 'Publicado') as publicados
from public.products
group by store_id
order by total_productos desc;
