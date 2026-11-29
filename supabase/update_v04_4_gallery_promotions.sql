-- CLOMAR STORE V04.4
-- Galería de imágenes por producto y descuentos promocionales.
-- Ejecutar una sola vez (es idempotente) desde Supabase > SQL Editor.

alter table public.products
  add column if not exists image_urls text[] not null default '{}'::text[],
  add column if not exists catalog_original_price numeric(12,2),
  add column if not exists catalog_discount_percent numeric(5,2) not null default 0,
  add column if not exists catalog_discount_active boolean not null default false;

comment on column public.products.image_urls is
  'URLs públicas adicionales de imágenes del producto. image_url conserva la imagen principal.';
comment on column public.products.catalog_original_price is
  'Precio regular anterior cuando se activa una promoción. products.price conserva el precio efectivo de venta.';
comment on column public.products.catalog_discount_percent is
  'Porcentaje de descuento configurado para el producto.';
comment on column public.products.catalog_discount_active is
  'Indica si el producto tiene una promoción activa.';

-- La aplicación carga primero el catálogo público v31 y luego solicita estos
-- metadatos complementarios solo para los IDs ya publicados. Esta función no
-- devuelve costo, stock exacto ni información interna del ERP.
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

-- Normaliza registros existentes sin alterar el precio actual ni sus imágenes.
update public.products
set image_urls = '{}'::text[]
where image_urls is null;

update public.products
set catalog_discount_percent = 0,
    catalog_discount_active = false
where catalog_discount_percent is null;
