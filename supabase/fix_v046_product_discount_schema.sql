-- CLOMAR STORE V04.6.2
-- Migración consolidada para registrar productos, galerías y descuentos.
-- Ejecutar UNA VEZ (puede repetirse) en Supabase > SQL Editor.
-- No elimina productos, imágenes, precios, stock ni ventas existentes.

begin;

do $$
begin
  if to_regclass('public.products') is null then
    raise exception 'No existe public.products. Ejecuta primero el esquema base de Clomar Store.';
  end if;
end $$;

-- 1. Campos base y campos que envía el formulario de Productos.
-- ADD COLUMN IF NOT EXISTS permite actualizar instalaciones con esquemas parciales.
alter table public.products
  add column if not exists store_id uuid,
  add column if not exists code text default '',
  add column if not exists barcode text default '',
  add column if not exists name text default '',
  add column if not exists category text default 'General',
  add column if not exists subcategory text default '',
  add column if not exists category_id uuid,
  add column if not exists subcategory_id uuid,
  add column if not exists brand text default '',
  add column if not exists size text default '',
  add column if not exists color text default '',
  add column if not exists description text default '',
  add column if not exists price numeric(12,2) default 0,
  add column if not exists cost numeric(12,2) default 0,
  add column if not exists stock numeric(12,2) default 0,
  add column if not exists stock_min numeric(12,2) default 2,
  add column if not exists image_url text default '',
  add column if not exists image_path text default '',
  add column if not exists image_urls text[] not null default '{}'::text[],
  add column if not exists catalog_description text default '',
  add column if not exists catalog_original_price numeric(12,2),
  add column if not exists catalog_discount_percent numeric(5,2) not null default 0,
  add column if not exists catalog_discount_active boolean not null default false,
  add column if not exists public_visible boolean not null default false,
  add column if not exists catalog_status text not null default 'Borrador',
  add column if not exists catalog_featured boolean not null default false,
  add column if not exists catalog_position integer not null default 999,
  add column if not exists catalog_updated_at timestamptz,
  add column if not exists price_status text not null default 'Pendiente',
  add column if not exists margin_target numeric(8,2) default 50,
  add column if not exists min_price numeric(12,2) default 0,
  add column if not exists price_notes text default '',
  add column if not exists price_updated_at timestamptz,
  add column if not exists price_updated_by uuid,
  add column if not exists active boolean not null default true,
  add column if not exists status text not null default 'Activo',
  add column if not exists created_by uuid,
  add column if not exists created_at timestamptz default now(),
  add column if not exists updated_at timestamptz default now();

-- 2. Normalización no destructiva de valores nulos y códigos vacíos.
update public.products
set image_urls = '{}'::text[]
where image_urls is null;

update public.products
set catalog_discount_percent = 0
where catalog_discount_percent is null;

update public.products
set catalog_discount_active = false
where catalog_discount_active is null;

update public.products
set public_visible = false
where public_visible is null;

update public.products
set catalog_status = 'Borrador'
where catalog_status is null or btrim(catalog_status) = '';

update public.products
set catalog_featured = false
where catalog_featured is null;

update public.products
set catalog_position = 999
where catalog_position is null;

update public.products
set active = case when lower(btrim(coalesce(status, ''))) = 'inactivo' then false else true end
where active is null;

update public.products
set status = case when active = false then 'Inactivo' else 'Activo' end
where status is null or btrim(status) = '';

-- El código es obligatorio en el esquema inicial. Los registros antiguos sin código
-- reciben un código basado en su UUID; no se cambia ningún código existente.
update public.products
set code = 'CLM-' || upper(substr(replace(id::text, '-', ''), 1, 10))
where code is null or btrim(code) = '';

-- 3. Índices para la consulta administrativa por tienda y código.
create index if not exists idx_products_store_code_v0462
  on public.products(store_id, code);

create index if not exists idx_products_store_public_v0462
  on public.products(store_id, public_visible, catalog_status);

-- 4. Galería y promociones para la vitrina pública.
comment on column public.products.image_urls is
  'URLs públicas adicionales de imágenes del producto. image_url conserva la imagen principal.';
comment on column public.products.catalog_original_price is
  'Precio regular anterior cuando se activa una promoción. products.price conserva el precio efectivo de venta.';
comment on column public.products.catalog_discount_percent is
  'Porcentaje de descuento configurado para el producto.';
comment on column public.products.catalog_discount_active is
  'Indica si el producto tiene una promoción activa.';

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

-- 5. Permisos de tabla. Los GRANT no sustituyen las políticas RLS.
grant select, insert, update, delete on table public.products to authenticated;

-- Si existe profiles, asegurar acceso solo a usuarios activos de su propia tienda.
-- Dueño, administrador y almacén pueden crear/editar productos; los demás roles
-- activos pueden leerlos para las operaciones autorizadas por la interfaz.
do $$
begin
  if to_regclass('public.profiles') is not null then
    alter table public.products enable row level security;

    if not exists (
      select 1 from pg_policies
      where schemaname = 'public' and tablename = 'products'
        and policyname = 'clomar_products_read_v0462'
    ) then
      execute $policy$
        create policy clomar_products_read_v0462
        on public.products for select to authenticated
        using (
          exists (
            select 1 from public.profiles pr
            where pr.id = auth.uid()
              and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
              and (
                pr.store_id = products.store_id
                or (lower(coalesce(pr.role::text, '')) = 'dueno' and products.store_id = '00000000-0000-0000-0000-000000000001'::uuid)
              )
          )
        )
      $policy$;
    end if;

    if not exists (
      select 1 from pg_policies
      where schemaname = 'public' and tablename = 'products'
        and policyname = 'clomar_products_insert_v0462'
    ) then
      execute $policy$
        create policy clomar_products_insert_v0462
        on public.products for insert to authenticated
        with check (
          exists (
            select 1 from public.profiles pr
            where pr.id = auth.uid()
              and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
              and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
              and (
                pr.store_id = products.store_id
                or (lower(coalesce(pr.role::text, '')) = 'dueno' and products.store_id = '00000000-0000-0000-0000-000000000001'::uuid)
              )
          )
        )
      $policy$;
    end if;

    if not exists (
      select 1 from pg_policies
      where schemaname = 'public' and tablename = 'products'
        and policyname = 'clomar_products_update_v0462'
    ) then
      execute $policy$
        create policy clomar_products_update_v0462
        on public.products for update to authenticated
        using (
          exists (
            select 1 from public.profiles pr
            where pr.id = auth.uid()
              and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
              and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
              and (
                pr.store_id = products.store_id
                or (lower(coalesce(pr.role::text, '')) = 'dueno' and products.store_id = '00000000-0000-0000-0000-000000000001'::uuid)
              )
          )
        )
        with check (
          exists (
            select 1 from public.profiles pr
            where pr.id = auth.uid()
              and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
              and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
              and (
                pr.store_id = products.store_id
                or (lower(coalesce(pr.role::text, '')) = 'dueno' and products.store_id = '00000000-0000-0000-0000-000000000001'::uuid)
              )
          )
        )
      $policy$;
    end if;

    if not exists (
      select 1 from pg_policies
      where schemaname = 'public' and tablename = 'products'
        and policyname = 'clomar_products_delete_v0462'
    ) then
      execute $policy$
        create policy clomar_products_delete_v0462
        on public.products for delete to authenticated
        using (
          exists (
            select 1 from public.profiles pr
            where pr.id = auth.uid()
              and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
              and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin')
              and (
                pr.store_id = products.store_id
                or (lower(coalesce(pr.role::text, '')) = 'dueno' and products.store_id = '00000000-0000-0000-0000-000000000001'::uuid)
              )
          )
        )
      $policy$;
    end if;

    -- Retira la política genérica del esquema inicial, que permitía a cualquier
    -- usuario autenticado operar sobre productos de cualquier tienda.
    execute 'drop policy if exists "authenticated products" on public.products';
  else
    raise notice 'No se encontró public.profiles; se conservaron las políticas RLS existentes de products.';
  end if;
end $$;

-- 6. Bucket para imágenes. La lectura pública solo afecta a imágenes del catálogo.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'product-images',
  'product-images',
  true,
  5242880,
  array['image/png','image/jpeg','image/jpg','image/webp']
)
on conflict (id) do update set
  public = true,
  file_size_limit = 5242880,
  allowed_mime_types = array['image/png','image/jpeg','image/jpg','image/webp'];

do $$
begin
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='clomar_product_images_public_read_v0462') then
    execute $policy$
      create policy clomar_product_images_public_read_v0462
      on storage.objects for select to anon, authenticated
      using (bucket_id = 'product-images')
    $policy$;
  end if;
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='clomar_product_images_insert_v0462') then
    execute $policy$
      create policy clomar_product_images_insert_v0462
      on storage.objects for insert to authenticated
      with check (bucket_id = 'product-images')
    $policy$;
  end if;
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='clomar_product_images_update_v0462') then
    execute $policy$
      create policy clomar_product_images_update_v0462
      on storage.objects for update to authenticated
      using (bucket_id = 'product-images')
      with check (bucket_id = 'product-images')
    $policy$;
  end if;
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='clomar_product_images_delete_v0462') then
    execute $policy$
      create policy clomar_product_images_delete_v0462
      on storage.objects for delete to authenticated
      using (bucket_id = 'product-images')
    $policy$;
  end if;
end $$;

-- 7. Actualizar caché de PostgREST después de crear las columnas y RPC.
notify pgrst, 'reload schema';

commit;

-- 8. VERIFICACIÓN: debe devolver las columnas de promociones y galería.
select column_name, data_type
from information_schema.columns
where table_schema = 'public'
  and table_name = 'products'
  and column_name in (
    'store_id', 'image_urls', 'catalog_original_price',
    'catalog_discount_percent', 'catalog_discount_active',
    'public_visible', 'catalog_status', 'price_status'
  )
order by column_name;

-- Diagnóstico de productos por tienda: comprueba que el perfil y los productos
-- usen el mismo store_id. Este script NO reasigna automáticamente tiendas.
select store_id, count(*) as total_productos,
       count(*) filter (where coalesce(public_visible,false) and catalog_status='Publicado') as publicados
from public.products
group by store_id
order by total_productos desc;

-- Políticas activas de products para revisar los permisos aplicados.
select policyname, cmd, roles
from pg_policies
where schemaname='public' and tablename='products'
order by policyname;
