# Clomar Store — actualización del catálogo público

## Correcciones incluidas

- Se corrigió el bloqueo de desplazamiento de escritorio heredado del panel administrativo. El catálogo público ahora utiliza el scroll normal de la página y el panel conserva su desplazamiento interno.
- El botón principal de la portada ahora limpia la búsqueda y la categoría seleccionada, restaura el orden recomendado y lleva al inicio de la sección de productos.
- El catálogo muestra el total de productos publicados y cuántos resultados están visibles después de aplicar filtros.
- Se incorporó ordenamiento por recomendados, menor precio, mayor precio y nombre.
- Se ordenaron las categorías alfabéticamente y se agregó una acción para limpiar filtros.
- Las tarjetas permiten abrir los detalles del producto y cargan imágenes de forma diferida, con imagen de respaldo si una URL falla.
- Se ajustaron los controles y las tarjetas para escritorio, tablet y móvil.

## Cómo se determina qué aparece en el catálogo

El catálogo público no muestra automáticamente todo el inventario. Muestra los productos que el sistema tiene publicados para el cliente. En el panel administrativo, la publicación requiere que el producto esté activo y tenga un precio validado mayor que cero. Los productos en borrador, ocultos, inactivos o con precio pendiente no deben aparecer en la vista pública.

Para publicar más productos: abra **Catálogo público** en el panel, filtre los productos, selecciónelos y use **Publicar seleccionados**. Si alguno no cumple los requisitos de publicación, primero corrija su estado o valide su precio.

## Nota técnica

La aplicación React no aplica un límite de 24, 40 ni otra cantidad a la lista pública: representa todos los productos que devuelve `clomar_public_catalog_products_v31`. La definición SQL de esa función está desplegada en Supabase y no está incluida entre los archivos SQL de este ZIP. Si el número devuelto por esa función no coincide con el total de productos publicados del panel, se debe revisar la función RPC en Supabase.
