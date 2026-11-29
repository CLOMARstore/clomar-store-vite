# Cambios V04.4 — Clomar Store

## Interfaz móvil
- El menú de navegación ya no se renderiza como una fila adicional del grid del encabezado. Ahora aparece en un panel desplegable debajo del header, con fondo propio y cierre exterior.
- Los filtros de catálogo abren un drawer lateral con fondo de cierre y acción `Ver N productos`.
- El detalle de producto usa una sola columna en móvil; la fotografía aparece arriba, los datos debajo y los botones quedan disponibles al final del panel.

## Imágenes
- `image_url` conserva la fotografía principal.
- `image_urls` admite varias URL adicionales en un arreglo `text[]`.
- La ficha pública muestra miniaturas y navegación anterior/siguiente.
- Las tarjetas usan un contenedor de imagen más amplio y ajuste `contain`.

## Descuentos
- `catalog_discount_active`: activa/desactiva la promoción.
- `catalog_discount_percent`: porcentaje de descuento.
- `catalog_original_price`: conserva el precio regular.
- `products.price`: almacena el precio efectivo para POS y pedidos web.
- El catálogo presenta precio promocional, precio anterior tachado y ahorro.
- La portada solo muestra ofertas configuradas; no se inventa un porcentaje fijo.

## Supabase
Ejecutar `supabase/update_v04_4_gallery_promotions.sql`. Esta migración agrega columnas y crea `clomar_public_catalog_product_extras_v44`, que devuelve únicamente los metadatos públicos de galería y descuento para productos publicados.

## Limitaciones explícitas
- El stock sigue siendo general por producto, no por talla/color.
- La compilación completa de Vite y las pruebas contra la instancia real de Supabase requieren ejecutarse con las dependencias y credenciales del repositorio/entorno del propietario.
