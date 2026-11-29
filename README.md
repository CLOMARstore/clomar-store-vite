# Clomar Store V04.5

Tienda virtual y punto de venta construidos con React, Vite y Supabase.

## Correcciones V04.5
- Recuperación de productos en el panel administrativo mediante lectura tolerante a columnas opcionales y estados heredados.
- Diagnóstico visible cuando Supabase devuelve un error o no encuentra registros para el `store_id` del perfil.
- Fallback limitado al rol propietario para recuperar productos de la tienda principal de Clomar Store cuando la tienda del perfil no contiene filas.
- Alineación del encabezado del catálogo: la barra fija de categorías y búsqueda empieza inmediatamente debajo del header de escritorio.
- Se conservan las funciones V04.4: menú móvil desplegable, filtros emergentes, galería de imágenes, URL adicionales, descripciones y promociones.

## Instalación
```bash
npm ci
npm run dev
```

Variables de entorno en `.env` local y Vercel:
```env
VITE_SUPABASE_URL=tu_url_de_supabase
VITE_SUPABASE_ANON_KEY=tu_clave_anon
```

## Migraciones Supabase
Ejecutar en SQL Editor, si aún no fueron aplicadas:
1. `supabase/update_v04_2_product_descriptions.sql`
2. `supabase/update_v04_4_gallery_promotions.sql`
3. `supabase/update_v04_5_product_data_and_store_scope.sql`

La migración V04.5 es idempotente: agrega columnas solo si faltan y normaliza valores nulos. Al final muestra un diagnóstico agrupado por `store_id`. No cambie manualmente el `store_id` de productos hasta verificar que corresponde a la tienda correcta.

## Edición de productos
Panel administrativo → **Productos → Editar producto**. Se pueden editar imagen principal, URLs adicionales, descripciones POS y comerciales, marca, talla, color, precios, descuentos, stock y datos del catálogo.

## Publicación
Suba el contenido del proyecto a GitHub y conecte el repositorio a Vercel. Ejecute `npm run build` antes de publicar. No incluya `.env` ni claves privadas en GitHub.

## Nota de datos
Si el panel sigue sin mostrar productos después de la migración, revise el resultado del diagnóstico SQL y confirme que el `store_id` del perfil del propietario coincide con el `store_id` de los productos. La aplicación no modifica automáticamente la asociación de productos entre tiendas.
