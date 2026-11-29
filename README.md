# Clomar Store V04.6.3

Corrección de alta y edición de productos, variantes, galería, descuentos y publicación para instalaciones Supabase que todavía tienen un esquema parcial.

## Qué se corrigió

- El formulario ya no cancela todo el registro porque falte una columna opcional de promociones o galería.
- Si falta una columna opcional, el sistema intenta guardar los datos básicos del inventario y comunica qué función quedó pendiente.
- Si no están disponibles las columnas de descuento, el sistema conserva el precio regular; no guarda un precio rebajado sin sus metadatos.
- Si faltan las columnas de publicación, el producto queda como borrador.
- Si falla la subida de una imagen a Storage, el registro básico puede continuar y se informa al usuario.
- La migración V04.6.3 añade las columnas que utiliza el formulario y configura la función de metadatos del catálogo.
- La migración valida la estructura de `profiles` antes de reemplazar políticas RLS. Si no encuentra las columnas necesarias, conserva las políticas existentes y emite un aviso.
- Se incluye un diagnóstico de solo lectura para revisar columnas, políticas, bucket y `store_id`.

## PASO 1 — actualizar Supabase (obligatorio)

1. Abre el proyecto `clomar-store-pro` en Supabase.
2. Entra a **SQL Editor → New query**.
3. Abre `supabase/migrate_v0463_products_promotions_gallery_fix.sql`.
4. Copia y ejecuta el archivo completo.
5. Verifica que aparezcan `catalog_original_price`, `catalog_discount_percent`, `catalog_discount_active` e `image_urls`.
6. Si la consulta muestra un aviso sobre `profiles`, conserva el mensaje y comparte el resultado. No ejecutes migraciones antiguas en cadena.

Si el SQL Editor devuelve un error, copia el error completo. No se debe asumir que la migración terminó correctamente.

## PASO 2 — GitHub

1. Descomprime el ZIP.
2. Sube el contenido del proyecto al repositorio `CLOMARstore/clomar-store-vite`, rama `main`.
3. No subas `.env.local`, `.env`, claves `service_role` ni tokens privados.

## PASO 3 — Vercel

En **Settings → Environment Variables**, comprueba que:

- `VITE_SUPABASE_URL` sea exactamente el Project URL de `clomar-store-pro`.
- `VITE_SUPABASE_ANON_KEY` sea la clave pública anon/publishable del mismo proyecto.

Después realiza un nuevo Deploy y recarga con `Ctrl + F5`.

El archivo `.env.example` contiene solo marcadores de posición. No es una credencial válida.

## PASO 4 — registrar y publicar

En **Panel → Productos → Nuevo producto**:

1. Completa nombre, categoría, precio, costo y stock.
2. Registra las tallas y colores disponibles.
3. Añade una imagen principal y, si lo necesitas, URL adicionales, una por línea.
4. Para una oferta, activa **Descuento del producto** e indica el porcentaje. El precio final se calcula automáticamente.
5. Para mostrar el artículo en la tienda, activa **Mostrar este producto en el catálogo**, selecciona **Publicado** y establece **Estado del precio: Validado**.
6. Guarda el producto.

## Si no aparecen productos en el catálogo

Ejecuta `supabase/diagnostico_v0463_schema_tienda.sql`. Revisa la distribución de `store_id` y compárala con el ID de tienda del perfil propietario. La migración no reasigna automáticamente productos entre tiendas.

## Alcance de la validación

El paquete contiene correcciones de código y SQL. La base Supabase y el despliegue Vercel deben actualizarse desde sus respectivos paneles; no se afirma que esos servicios remotos hayan sido modificados desde este archivo.
