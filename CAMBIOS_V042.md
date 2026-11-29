# Clomar Store V04.2

## Cambios de presentación

- Se conserva el encabezado de navegación en dos niveles: marca, buscador, WhatsApp, pedido y navegación principal.
- El encabezado público queda fijo al desplazarse por el catálogo.
- El póster de Inicio incorpora una identidad de marca visible dentro del propio banner: emblema, nombre Clomar Store, lema, titular comercial y botones de acción.
- La fotografía principal se mantiene a la derecha y el texto se presenta sobre una zona azul de alto contraste.
- Se conservan las categorías dinámicas y los productos destacados conectados con el catálogo real.
- Se rediseña la franja inferior de promociones con insignia de descuento, productos de la selección y acceso a WhatsApp.
- Se ajustan proporciones para escritorio, laptop y móvil.

## Edición de productos y POS

- Las descripciones dejan de estar escondidas dentro de Opciones avanzadas.
- Se muestran dos campos independientes en el formulario de Productos:
  - Descripción del producto para POS e inventario (`products.description`).
  - Descripción comercial para clientes (`products.catalog_description`).
- Ambos campos son áreas de texto editables y se guardan al crear o actualizar un producto.
- El POS muestra la descripción operativa debajo del nombre y permite encontrar productos por términos de la descripción.
- La lista administrativa de productos presenta las descripciones POS y web cuando existen.
- La edición confirma que Supabase haya devuelto el registro actualizado; no informa éxito si no se actualizó ninguna fila.

## Supabase

Ejecutar una vez el archivo `supabase/update_v04_2_product_descriptions.sql` desde Supabase → SQL Editor. La migración es idempotente y garantiza los campos `description`, `catalog_description`, `size` y `color`.

Las tallas y colores continúan almacenándose como listas de texto separadas por comas. El stock continúa siendo general por producto; no se crea inventario por combinación de talla y color.

## Archivos modificados

- `src/main.jsx`
- `src/styles.css`
- `public/clomar-home-hero.webp`
- `index.html`
- `supabase/update_v04_2_product_descriptions.sql`

Se sincronizan también los archivos raíz `main.jsx` y `styles.css` por compatibilidad con el repositorio anterior. Vite sigue utilizando `src/main.jsx` y `src/styles.css`.
