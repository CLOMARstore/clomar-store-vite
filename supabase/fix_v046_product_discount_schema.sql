-- ARCHIVO DE COMPATIBILIDAD CLOMAR STORE V04.6.3
-- Este nombre pertenecía a una migración anterior. Su contenido fue actualizado
-- para que las instrucciones antiguas ejecuten la corrección vigente V04.6.3.
-- CLOMAR STORE V04.6.3
-- Reparación idempotente del esquema para productos, variantes, galería y descuentos.
-- Ejecutar TODO el archivo en Supabase > SQL Editor del proyecto clomar-store-pro.
-- No elimina productos, precios, stock, imágenes ni ventas.

begin;

-- 0. Validar la tabla base.
do $$
begin
  if to_regclass('public.products') is null then
    raise exception
      'No existe public.products. Primero debe estar instalado el esquema base de Clomar Store.';
  end if;
end $$;

-- 1. Asegurar todas las columnas que utiliza el formulario de productos.
-- Se usa ADD COLUMN IF NOT EXISTS para admitir esquemas parciales y reejecuciones.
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

-- 2. Defaults y normalización no destructiva.
alter table public.products
  alter column image_urls set default '{}'::text[],
  alter column catalog_discount_percent set default 0,
  alter column catalog_discount_active set default false,
  alter column public_visible set default false,
  alter column catalog_status set default 'Borrador',
  alter column catalog_featured set default false,
  alter column catalog_position set default 999,
  alter column price_status set default 'Pendiente',
  alter column active set default true,
  alter column status set default 'Activo';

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
set price_status = 'Pendiente'
where price_status is null or btrim(price_status) = '';

update public.products
set active = case
  when lower(btrim(coalesce(status::text, ''))) = 'inactivo' then false
  else true
end
where active is null;

update public.products
set status = case when active = false then 'Inactivo' else 'Activo' end
where status is null or btrim(status) = '';

-- El código interno vacío se completa usando el UUID del producto.
-- Los códigos existentes no se modifican.
update public.products
set code = 'CLM-' || upper(substr(replace(id::text, '-', ''), 1, 10))
where code is null or btrim(code) = '';

-- 3. Índices usados por el inventario y el catálogo.
create index if not exists idx_products_store_code_v0463
  on public.products(store_id, code);

create index if not exists idx_products_store_public_v0463
  on public.products(store_id, public_visible, catalog_status);

-- 4. Metadatos públicos de galería y promociones.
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
as $function$
  select
    p.id,
    coalesce(p.image_urls, '{}'::text[]) as image_urls,
    p.catalog_original_price,
    coalesce(p.catalog_discount_percent, 0) as catalog_discount_percent,
    coalesce(p.catalog_discount_active, false) as catalog_discount_active
  from public.products p
  where p.store_id::text = p_store_id::text
    and p.id = any(coalesce(p_product_ids, '{}'::uuid[]))
    and coalesce(p.public_visible, false) = true
    and coalesce(p.catalog_status, '') = 'Publicado';
$function$;

revoke all on function public.clomar_public_catalog_product_extras_v44(uuid, uuid[]) from public;
grant execute on function public.clomar_public_catalog_product_extras_v44(uuid, uuid[]) to anon, authenticated;

-- 5. Permisos de inventario. Las políticas se crean solo si profiles tiene
-- las cuatro columnas requeridas. Si no las tiene, no se elimina la política
-- anterior ni se bloquea el acceso: se informa en el resultado de la migración.
do $$
declare
  v_profiles_ready boolean := false;
begin
  select count(*) = 4
    into v_profiles_ready
  from information_schema.columns
  where table_schema = 'public'
    and table_name = 'profiles'
    and column_name in ('id', 'store_id', 'role', 'status');

  if v_profiles_ready then
    alter table public.products enable row level security;

    drop policy if exists clomar_products_read_v0462 on public.products;
    drop policy if exists clomar_products_insert_v0462 on public.products;
    drop policy if exists clomar_products_update_v0462 on public.products;
    drop policy if exists clomar_products_delete_v0462 on public.products;
    drop policy if exists clomar_products_read_v0463 on public.products;
    drop policy if exists clomar_products_insert_v0463 on public.products;
    drop policy if exists clomar_products_update_v0463 on public.products;
    drop policy if exists clomar_products_delete_v0463 on public.products;

    execute $policy$
      create policy clomar_products_read_v0463
      on public.products for select to authenticated
      using (
        exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and (
              pr.store_id::text = products.store_id::text
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and products.store_id::text = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
    $policy$;

    execute $policy$
      create policy clomar_products_insert_v0463
      on public.products for insert to authenticated
      with check (
        exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
            and (
              pr.store_id::text = products.store_id::text
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and products.store_id::text = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
    $policy$;

    execute $policy$
      create policy clomar_products_update_v0463
      on public.products for update to authenticated
      using (
        exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
            and (
              pr.store_id::text = products.store_id::text
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and products.store_id::text = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
      with check (
        exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
            and (
              pr.store_id::text = products.store_id::text
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and products.store_id::text = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
    $policy$;

    execute $policy$
      create policy clomar_products_delete_v0463
      on public.products for delete to authenticated
      using (
        exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin')
            and (
              pr.store_id::text = products.store_id::text
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and products.store_id::text = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
    $policy$;

    -- Solo se elimina la política abierta del esquema inicial cuando ya se
    -- instalaron correctamente las políticas limitadas por usuario y tienda.
    execute 'drop policy if exists "authenticated products" on public.products';
  else
    raise notice
      'No se modificaron las políticas RLS de products: public.profiles no contiene id, store_id, role y status. Se conservaron las políticas existentes.';
  end if;
end $$;

-- 6. Bucket público para imágenes de productos.
do $$
begin
  if to_regclass('storage.buckets') is not null then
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
  else
    raise notice 'No se encontró storage.buckets. Las imágenes pueden agregarse mediante URL hasta habilitar Storage.';
  end if;
end $$;

-- 7. Políticas de Storage. Se limitan por store_id cuando profiles está completo.
do $$
declare
  v_profiles_ready boolean := false;
  v_storage_ready boolean := false;
begin
  select count(*) = 4
    into v_profiles_ready
  from information_schema.columns
  where table_schema = 'public'
    and table_name = 'profiles'
    and column_name in ('id', 'store_id', 'role', 'status');

  v_storage_ready := to_regclass('storage.objects') is not null;

  if v_storage_ready and v_profiles_ready then
    drop policy if exists clomar_product_images_public_read_v0462 on storage.objects;
    drop policy if exists clomar_product_images_insert_v0462 on storage.objects;
    drop policy if exists clomar_product_images_update_v0462 on storage.objects;
    drop policy if exists clomar_product_images_delete_v0462 on storage.objects;
    drop policy if exists clomar_product_images_public_read_v0463 on storage.objects;
    drop policy if exists clomar_product_images_insert_v0463 on storage.objects;
    drop policy if exists clomar_product_images_update_v0463 on storage.objects;
    drop policy if exists clomar_product_images_delete_v0463 on storage.objects;

    execute $policy$
      create policy clomar_product_images_public_read_v0463
      on storage.objects for select to anon, authenticated
      using (bucket_id = 'product-images')
    $policy$;

    execute $policy$
      create policy clomar_product_images_insert_v0463
      on storage.objects for insert to authenticated
      with check (
        bucket_id = 'product-images'
        and exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
            and (
              pr.store_id::text = split_part(name, '/', 1)
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and split_part(name, '/', 1) = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
    $policy$;

    execute $policy$
      create policy clomar_product_images_update_v0463
      on storage.objects for update to authenticated
      using (
        bucket_id = 'product-images'
        and exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
            and (
              pr.store_id::text = split_part(name, '/', 1)
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and split_part(name, '/', 1) = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
      with check (
        bucket_id = 'product-images'
        and exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
            and (
              pr.store_id::text = split_part(name, '/', 1)
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and split_part(name, '/', 1) = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
    $policy$;

    execute $policy$
      create policy clomar_product_images_delete_v0463
      on storage.objects for delete to authenticated
      using (
        bucket_id = 'product-images'
        and exists (
          select 1
          from public.profiles pr
          where pr.id::text = auth.uid()::text
            and lower(coalesce(pr.status::text, 'activo')) <> 'inactivo'
            and lower(coalesce(pr.role::text, '')) in ('dueno', 'admin', 'almacen')
            and (
              pr.store_id::text = split_part(name, '/', 1)
              or (
                lower(coalesce(pr.role::text, '')) = 'dueno'
                and split_part(name, '/', 1) = '00000000-0000-0000-0000-000000000001'
              )
            )
        )
      )
    $policy$;
  elsif v_storage_ready then
    raise notice
      'Storage existe, pero profiles no tiene las columnas requeridas. No se cambiaron sus políticas actuales.';
  else
    raise notice 'No se encontró storage.objects. El registro de productos por URL sigue disponible.';
  end if;
end $$;

-- 8. Refrescar la caché de PostgREST después de agregar las columnas y la RPC.
notify pgrst, 'reload schema';

commit;

-- 9. VERIFICACIÓN. Deben aparecer las cuatro columnas de galería/promoción
-- y las columnas estructurales que necesita el formulario.
select column_name, data_type
from information_schema.columns
where table_schema = 'public'
  and table_name = 'products'
  and column_name in (
    'store_id', 'code', 'size', 'color', 'image_urls',
    'catalog_original_price', 'catalog_discount_percent',
    'catalog_discount_active', 'public_visible', 'catalog_status',
    'catalog_featured', 'price_status'
  )
order by column_name;

-- Diagnóstico: muestra la tienda a la que están asociados los productos.
-- No reasigna store_id automáticamente para no mezclar inventarios.
select
  coalesce(store_id::text, 'SIN_STORE_ID') as store_id,
  count(*) as total_productos,
  count(*) filter (
    where coalesce(public_visible, false) = true
      and coalesce(catalog_status, '') = 'Publicado'
  ) as publicados
from public.products
group by store_id
order by total_productos desc;

-- Políticas aplicadas a products.
select policyname, cmd, roles
from pg_policies
where schemaname = 'public'
  and tablename = 'products'
order by policyname;
