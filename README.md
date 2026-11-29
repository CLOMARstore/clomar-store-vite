# Clomar Store V04.6.2

Corrección del registro de productos y compatibilidad del esquema Supabase para galería, descuentos y publicación en el catálogo.

## Qué corrige

- Consolida en una sola migración las columnas que utiliza el formulario de productos, incluidas `image_urls`, `catalog_original_price`, `catalog_discount_percent` y `catalog_discount_active`.
- Añade la función RPC que entrega los metadatos públicos de galería y descuentos sin exponer costo ni stock.
- Configura el bucket `product-images` y políticas de Storage para imágenes.
- Añade políticas RLS de lectura por tienda y escritura para usuarios activos con rol Dueño, Administrador o Almacén, si existe `public.profiles`; sustituye la política genérica inicial que permitía operar sobre cualquier tienda.
- Comprueba el esquema antes de subir una imagen, para evitar archivos huérfanos cuando falta una migración.
- Genera automáticamente un código interno si se deja vacío.
- Hace visibles en el formulario los controles necesarios para publicar un producto y explica cuándo debe validarse el precio.

## PASO 1 — actualizar Supabase (obligatorio)

1. Abre el proyecto de Supabase que utiliza Clomar Store.
2. Entra a **SQL Editor → New query**.
3. Abre `supabase/migrate_v0462_products_promotions_gallery.sql`.
4. Copia el archivo completo y ejecútalo con **Run**.
5. Revisa que la consulta final muestre las columnas `catalog_discount_active`, `catalog_discount_percent`, `catalog_original_price` e `image_urls`.
6. Revisa el diagnóstico de `store_id`: los productos y el perfil del propietario deben corresponder a la misma tienda. La migración no reasigna automáticamente productos a otra tienda.

La migración es idempotente: puede ejecutarse más de una vez y no borra productos ni modifica precios, stock, ventas o imágenes existentes.

## PASO 2 — subir a GitHub y Vercel

1. Descomprime el ZIP.
2. Sube el contenido del proyecto al repositorio GitHub, reemplazando los archivos anteriores.
3. Conserva en Vercel las variables `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY`.
4. No subas archivos `.env` ni claves privadas.
5. Espera que termine el despliegue y recarga la tienda con `Ctrl + F5`.

## PASO 3 — crear y publicar un producto

En **Panel → Productos → Nuevo producto**:

1. Completa nombre, categoría, precio, stock, tallas y colores. El código interno puede dejarse vacío: se genera automáticamente.
2. Para activar una promoción, marca **Descuento del producto → Activar** e ingresa el porcentaje. El formulario calcula el precio final.
3. Para que el producto aparezca en la tienda virtual, activa **Mostrar este producto en el catálogo**, selecciona **Estado web: Publicado** y **Estado del precio: Validado**.
4. Agrega la descripción comercial y las URL adicionales de imágenes si corresponde.
5. Guarda el producto.

Si el precio aún no está confirmado, guarda como borrador. Luego puedes validarlo y publicarlo desde **Catálogo público**.

## Verificación recomendada

- Crear un producto de prueba sin imagen y sin descuento.
- Crear otro producto con una URL principal, dos URL adicionales y un descuento de prueba.
- Publicar solo cuando el precio esté validado.
- Comprobar que el catálogo muestre el precio anterior tachado, el precio promocional y las imágenes adicionales.

## Importante

Subir el SQL a GitHub no actualiza la base de datos. Debes ejecutar la migración en el SQL Editor del proyecto Supabase correcto. El despliegue del frontend tampoco ejecuta el SQL automáticamente.
