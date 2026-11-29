# Clomar Store V04.6.2 — Alta de productos y promociones

## Problema de origen

La aplicación V04.6.1 podía seguir devolviendo `PGRST204` al guardar, porque el editor enviaba campos de galería y descuentos que podían no existir en `public.products` o no estar visibles para PostgREST. Además, el paquete anterior no reunía en un único paso los campos del formulario, el bucket de imágenes y los permisos RLS.

## Correcciones

- Nueva migración consolidada `supabase/migrate_v0462_products_promotions_gallery.sql`.
- Asegura los campos que utiliza el formulario de alta y edición, incluida la galería y la información promocional.
- Actualiza la RPC `clomar_public_catalog_product_extras_v44`.
- Solicita recarga de la caché PostgREST.
- Asegura el bucket `product-images` y sus políticas.
- Añade políticas RLS por tienda cuando existe `public.profiles`; escritura limitada a usuarios activos Dueño, Administrador o Almacén. Retira la política genérica inicial `authenticated products`, que permitía operar sobre todas las tiendas.
- Comprueba columnas requeridas antes de subir una imagen.
- Si el código interno queda vacío, genera un código único `CLM-...`.
- La sección de publicación y validación de precio queda visible en el formulario, sin estar oculta en opciones avanzadas.
- Impide marcar como publicado un producto cuyo precio no esté validado o sea cero.
- Mensajes diferenciados para esquema, código duplicado y permisos RLS.

## Publicación en catálogo

Un producto se muestra al público solo si está activo, tiene precio mayor a cero, `price_status = 'Validado'`, `public_visible = true` y `catalog_status = 'Publicado'`. El descuento guarda `products.price` como precio efectivo y conserva `catalog_original_price` como precio anterior.

## Datos preservados

La migración no elimina productos ni reasigna `store_id`; tampoco modifica precios, costos, stock, ventas o imágenes existentes. Los códigos vacíos de registros antiguos se completan con un código derivado de su UUID.

## Instalación

Ejecutar el archivo SQL completo en Supabase SQL Editor antes de probar el nuevo formulario. Después subir el ZIP a GitHub y desplegar en Vercel. La migración SQL no se ejecuta al subir el repositorio.
