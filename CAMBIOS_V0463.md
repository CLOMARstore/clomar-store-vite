# Clomar Store V04.6.3

## Correcciones incluidas

- Se eliminó la comprobación previa que bloqueaba el registro completo cuando faltaba una columna opcional de promociones o galería.
- El formulario ahora comprueba primero las columnas estructurales `id` y `store_id`.
- Si PostgREST informa que falta una columna opcional conocida, el formulario puede guardar el producto base y comunica qué funciones quedaron pendientes.
- Si falta alguna columna de descuentos, el guardado de contingencia vuelve al precio regular para evitar registrar un precio rebajado sin sus metadatos de promoción.
- Si faltan las columnas de publicación, el producto queda como borrador; no se afirma que se publicó.
- Una falla de Storage ya no impide registrar el producto. Se informa que la imagen puede agregarse después mediante URL.
- Se incorpora una migración idempotente que asegura las columnas de productos, tallas, colores, galería, promociones y publicación.
- La migración crea las políticas RLS de productos solo cuando `public.profiles` contiene `id`, `store_id`, `role` y `status`; si no, conserva las políticas existentes y emite un aviso en lugar de abortar toda la transacción.
- Las políticas de Storage se limitan por carpeta de tienda cuando la estructura de perfiles lo permite.
- Se añade un SQL de diagnóstico de columnas, políticas, bucket y distribución de productos por `store_id`.

## Archivos principales

- `src/main.jsx`
- `src/styles.css`
- `supabase/migrate_v0463_products_promotions_gallery_fix.sql`
- `supabase/diagnostico_v0463_schema_tienda.sql`
- `.env.example`

## Nota de integridad

La migración no reasigna automáticamente productos con `store_id` nulo o pertenecientes a otra tienda. El diagnóstico muestra la distribución para decidir la corrección sin mezclar inventarios.
