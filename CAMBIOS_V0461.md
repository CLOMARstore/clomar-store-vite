# Clomar Store V04.6.1 — Corrección de esquema Supabase

## Error corregido

La versión V04.6 podía mostrar `PGRST204: Could not find the 'catalog_discount_active' column of 'products' in the schema cache` al crear o actualizar un producto. El editor de productos ya enviaba los campos de promociones y galería, pero la tabla `public.products` de Supabase podía no tener esas columnas o PostgREST podía conservar un esquema desactualizado.

## Corrección incluida

- Se agrega una migración idempotente: `supabase/fix_v046_product_discount_schema.sql`.
- Asegura los campos del editor de producto, incluidos `image_urls`, `catalog_original_price`, `catalog_discount_percent` y `catalog_discount_active`, sin reasignar `store_id`.
- Crea/actualiza la función pública `clomar_public_catalog_product_extras_v44` para entregar galería y descuentos publicados sin exponer costo ni stock.
- Envía `NOTIFY pgrst, 'reload schema'` para refrescar la caché de PostgREST.
- El formulario de productos ahora muestra una instrucción clara si detecta que falta esa migración.
- No se modifican precios, existencias, nombres, imágenes ni registros comerciales existentes.

## Instalación obligatoria en Supabase

1. Abre el proyecto correcto en Supabase.
2. Entra a **SQL Editor → New query**.
3. Abre el archivo `supabase/fix_v046_product_discount_schema.sql` de este paquete.
4. Copia todo el contenido y ejecútalo con **Run**.
5. Comprueba que el resultado final devuelve las cuatro columnas.
6. Vuelve a Clomar Store y recarga con `Ctrl + F5`.
7. Prueba guardar primero un producto de prueba sin activar descuento y luego otro con descuento.

La migración se puede ejecutar más de una vez. No borra ni recrea la tabla `products`.

## Publicación del código

Sube el contenido de este paquete a GitHub y espera el despliegue de Vercel. Conserva las variables `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY`; no subas `.env` con claves.

**Importante:** subir el SQL a GitHub no ejecuta la migración en Supabase. Debes ejecutar el contenido en SQL Editor para actualizar la base de datos real.
