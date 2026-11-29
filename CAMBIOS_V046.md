# Cambios V04.6 — Clomar Store

## Problemas observados en las capturas
1. Una franja borrosa cruzaba las fotografías de los productos durante el desplazamiento.
2. La barra de categorías/título/búsqueda permanecía fija de forma independiente y se superponía al catálogo, tapando parte de las tarjetas y sus precios.

## Correcciones aplicadas
- La sección `.catalog-v339-sticky-controls` pasa a `position: static` en escritorio.
- Se elimina el espacio artificial `padding-top: 120px` que se reservaba para la barra fija.
- El encabezado global `.clomar-v4-header` continúa sticky.
- La categoría, título y buscador vuelven al flujo normal y se desplazan junto con el catálogo.
- Los elementos `.catalog-v331-toolbar` y `.catalog-v331-result-meta` dejan de ser sticky y no aplican desenfoque al contenido que pasa por debajo.
- Los filtros de escritorio quedan sticky dentro de su columna, con un límite de altura calculado según el viewport.
- Se retiran filtros y transformaciones de las imágenes de las tarjetas para conservar nitidez y evitar zoom artificial.
- No se alteran las reglas móviles de V04.5.

## Archivos modificados
- `src/styles.css` y copia raíz `styles.css`.
- `index.html` (título de versión).
- `package.json` y `package-lock.json` (versión 4.6.0).
- `README.md`.

## Migraciones y datos
No se requiere SQL nuevo. Esta actualización es de presentación y comportamiento del catálogo. No modifica registros, inventario, tienda ni relaciones de Supabase.

## Nota posterior — V04.6.1
La corrección visual V04.6 no ejecutaba migraciones de Supabase. El editor de promociones requiere las columnas incorporadas en V04.4/V04.5. Se añadió `supabase/fix_v046_product_discount_schema.sql` para crearlas de forma idempotente y recargar la caché PostgREST. Ejecutar este SQL en Supabase antes de guardar productos con promociones.
