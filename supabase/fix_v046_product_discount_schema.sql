-- CLOMAR STORE V04.6.1 — HOTFIX DE SUPABASE
-- Corrige PGRST204: Could not find the 'catalog_discount_active' column
-- of 'products' in the schema cache.
-- Seguro para ejecutar más de una vez. No modifica precios, stock ni productos existentes.

begin;

alter table public.products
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

-- No se agrega ni se reasigna store_id: debe conservar el identificador real de la tienda.

update public.products
set image_urls = '{}'::text[]
where image_urls is null;

update public.products
set catalog_discount_percent = 0
where catalog_discount_percent is null;

update public.products
set catalog_discount_active = false
where catalog_discount_active is null;

comment on column public.products.image_urls is
  'URLs públicas adicionales de imágenes del producto. image_url conserva la imagen principal.';
comment on column public.products.catalog_original_price is
  'Precio regular anterior cuando se activa una promoción. products.price conserva el precio efectivo de venta.';
comment on column public.products.catalog_discount_percent is
  'Porcentaje de descuento configurado para el producto.';
comment on column public.products.catalog_discount_active is
  'Indica si el producto tiene una promoción activa.';

-- Metadatos públicos para que el catálogo muestre galería y descuentos sin exponer costo ni stock.
create or replace function public.clomar_public_catalog_product_extras_v44(
  p_store_id uuid,
  p_product_ids uuid[]
)
returns table (
  id uuid,
  image_urls text[],
  catalog_original_price numeric,
  catalog_discount_percent numeric,
  catalog_discount_active boolean
)
language sql
stable
security definer
set search_path = public
as $$
  select
    p.id,
    coalesce(p.image_urls, '{}'::text[]) as image_urls,
    p.catalog_original_price,
    coalesce(p.catalog_discount_percent, 0) as catalog_discount_percent,
    coalesce(p.catalog_discount_active, false) as catalog_discount_active
  from public.products p
  where p.store_id = p_store_id
    and p.id = any(coalesce(p_product_ids, '{}'::uuid[]))
    and coalesce(p.public_visible, false) = true
    and coalesce(p.catalog_status, '') = 'Publicado';
$$;

revoke all on function public.clomar_public_catalog_product_extras_v44(uuid, uuid[]) from public;
grant execute on function public.clomar_public_catalog_product_extras_v44(uuid, uuid[]) to anon, authenticated;

-- Pide a PostgREST que vuelva a leer el esquema después del ALTER TABLE.
notify pgrst, 'reload schema';

commit;

-- VERIFICACIÓN: deben aparecer las cuatro columnas.
select column_name, data_type, is_nullable, column_default
from information_schema.columns
where table_schema = 'public'
  and table_name = 'products'
  and column_name in (
    'image_urls',
    'catalog_original_price',
    'catalog_discount_percent',
    'catalog_discount_active'
  )
order by column_name;
