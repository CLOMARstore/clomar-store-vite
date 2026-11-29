-- CLOMAR STORE V04.2
-- Asegura que el POS y el catálogo tengan campos independientes para sus descripciones.
-- Es idempotente: puede ejecutarse más de una vez sin duplicar columnas.

alter table public.products
  add column if not exists description text not null default '';

alter table public.products
  add column if not exists catalog_description text not null default '';

alter table public.products
  add column if not exists size text not null default '';

alter table public.products
  add column if not exists color text not null default '';

comment on column public.products.description is
  'Descripción operativa del producto, visible en el módulo POS.';

comment on column public.products.catalog_description is
  'Descripción comercial del producto, visible en el catálogo público.';
