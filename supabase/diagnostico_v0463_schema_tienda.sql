-- CLOMAR STORE V04.6.3 — diagnóstico de esquema y tienda.
-- Solo lectura. Ejecutar en Supabase > SQL Editor.

select
  table_name,
  column_name,
  data_type,
  udt_name,
  is_nullable,
  column_default
from information_schema.columns
where table_schema = 'public'
  and table_name in ('products', 'profiles', 'stores')
order by table_name, ordinal_position;

select
  coalesce(store_id::text, 'SIN_STORE_ID') as store_id,
  count(*) as total_productos,
  count(*) filter (
    where coalesce(active, true) = true
      and lower(coalesce(status::text, 'activo')) <> 'inactivo'
  ) as activos,
  count(*) filter (
    where coalesce(public_visible, false) = true
      and coalesce(catalog_status, '') = 'Publicado'
  ) as publicados
from public.products
group by store_id
order by total_productos desc;

select
  policyname,
  cmd,
  roles,
  qual,
  with_check
from pg_policies
where schemaname = 'public'
  and tablename = 'products'
order by policyname;

select id, name, public, file_size_limit, allowed_mime_types
from storage.buckets
where id = 'product-images';
