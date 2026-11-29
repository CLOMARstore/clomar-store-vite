# Clomar Store V04.3

Tienda virtual y punto de venta construidos con React, Vite y Supabase.

## Cambios V04.3

- Eliminado el espacio vacío superior causado por el padding heredado del encabezado fijo anterior.
- Encabezado sticky compacto, con el icono de marca y nombre Clomar Store, buscador y accesos principales.
- Póster de inicio más bajo en escritorio y móvil, manteniendo la fotografía comercial y el mensaje de marca.
- Mejor aprovechamiento de pantalla: beneficios, categorías y tarjetas de productos más compactos.
- En móvil se compactan cabecera y buscador, se conservan dos columnas para categorías/productos y se reduce la altura de las tarjetas.
- La insignia de promociones ya no afirma un porcentaje fijo que no esté respaldado por el precio del producto.
- Se conserva el editor de productos, las descripciones independientes POS/web, tallas, colores, precios, imágenes y stock general.

## Instalación

```bash
npm install
npm run dev
```

Configura `.env` local y las variables de entorno de Vercel:

```env
VITE_SUPABASE_URL=tu_url_de_supabase
VITE_SUPABASE_ANON_KEY=tu_clave_anon
```

Si todavía no se ejecutó, corre una vez desde Supabase → SQL Editor:

`supabase/update_v04_2_product_descriptions.sql`

La V04.3 no requiere una migración nueva de base de datos. La migración V04.2 es necesaria para los campos `catalog_description`, `size` y `color` cuando aún no existen.

## Compilar

```bash
npm run build
```

Vite utiliza `src/main.jsx` y `src/styles.css`. Los archivos de la raíz `main.jsx` y `styles.css` se mantienen sincronizados por compatibilidad.

## Edición de productos

En el panel administrativo: **Productos → buscar el artículo → Editar producto**. Allí puedes modificar nombre, categoría, marca, talla, color, precio, costo, stock, imagen, descripción para POS e inventario y descripción comercial para el catálogo. Pulsa **Guardar cambios**.

Para editar solo el texto de la ficha pública, también existe **Catálogo público**, donde se puede editar la descripción para el cliente y guardar los cambios.

## Importante

Las tallas y colores se guardan como listas de texto en `size` y `color`. El stock continúa siendo general por producto, no independiente por cada combinación de talla y color. Los precios/promociones deben verificarse antes de publicarse. No incluyas archivos `.env` con secretos en GitHub.
