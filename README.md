# Clomar Store V04.4

Tienda virtual y punto de venta construidos con React, Vite y Supabase.

## Cambios V04.4

- Menú hamburguesa móvil convertido en un panel desplegable independiente; ya no ocupa las filas del encabezado ni se superpone al logotipo.
- Filtros del catálogo en móvil presentados como panel lateral emergente, con botón para ver resultados y cerrar.
- Ficha de producto móvil reorganizada en una sola columna, con galería de imágenes, miniaturas y controles anterior/siguiente.
- Tarjetas de producto con mayor área útil de fotografía y `object-fit: contain` para reducir recortes.
- Editor de producto con una imagen principal y varias URL adicionales (una por línea).
- Descuentos editables por producto. El sistema calcula el precio final, muestra precio regular tachado y precio promocional, y utiliza el precio efectivo también en el POS y en el pedido web.
- Sección de ofertas dinámica: solo muestra productos que tienen un descuento activo y enlaza al catálogo filtrado por ofertas.

## Instalación

```bash
npm ci
npm run dev
```

Configura `.env` local y las variables de entorno de Vercel:

```env
VITE_SUPABASE_URL=tu_url_de_supabase
VITE_SUPABASE_ANON_KEY=tu_clave_anon
```

## Migraciones Supabase

Ejecuta en Supabase → SQL Editor, en este orden si aún no lo hiciste:

1. `supabase/update_v04_2_product_descriptions.sql`
2. `supabase/update_v04_4_gallery_promotions.sql`

La migración V04.4 agrega `image_urls`, `catalog_original_price`, `catalog_discount_percent` y `catalog_discount_active`, además de la RPC pública complementaria `clomar_public_catalog_product_extras_v44`.

La RPC del catálogo público V31 sigue siendo la fuente de productos. La nueva RPC solo añade galería y datos de descuento a los IDs que ya devuelve el catálogo público.

## Compilar

```bash
npm run build
```

Vite utiliza `src/main.jsx` y `src/styles.css`. Los archivos de la raíz `main.jsx` y `styles.css` se mantienen sincronizados por compatibilidad.

## Editar productos

En el panel administrativo: **Productos → buscar el artículo → Editar producto**.

- **Imagen principal:** subir archivo o pegar URL pública.
- **URLs adicionales:** una URL por línea; se muestran como miniaturas en la ficha pública.
- **Precio regular:** precio anterior de referencia.
- **Descuento del producto:** activar y escribir el porcentaje (1–90%). El editor muestra el precio final antes de guardar.
- **Descripción POS:** texto operativo interno.
- **Descripción comercial:** texto que ve el cliente.
- **Tallas y colores:** listas de valores separados por coma.

Al guardar un descuento, `products.price` pasa a ser el precio efectivo de venta y `catalog_original_price` conserva el precio regular. Por ello el descuento también se aplica en el POS y en los pedidos web creados por la RPC existente. Compruebe el margen y el precio mínimo antes de activar una promoción.

## Ejemplo de promoción

Precio regular: S/ 300.00 · Descuento: 40% · Precio efectivo: S/ 180.00 · Ahorro: S/ 120.00.

## Notas

- El stock continúa siendo general por producto; no se controla por combinación de talla y color.
- Las URL de imágenes deben ser públicas y comenzar por `https://` o `http://`.
- No incluya `.env` ni claves privadas en GitHub.
- La compilación y las operaciones reales de Supabase deben verificarse en el entorno de producción antes de publicar.
