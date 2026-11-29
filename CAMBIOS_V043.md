# Clomar Store V04.3 — Cambios

## 1. Espacio superior y encabezado

La causa del espacio vacío era una reserva superior heredada de 72 px en escritorio y 60 px en móvil, aplicada cuando el encabezado era fijo. En V04.2 el encabezado pasó a `position: sticky`, pero esa reserva permaneció activa. La V04.3 anula el padding superior y deja que el encabezado sticky participe en el flujo normal del documento.

Se compacta el header: filas más bajas, buscador y acciones más pequeños y icono de marca y nombre de Clomar Store en lugar del icono genérico de bolsa.

## 2. Inicio en escritorio

- Póster reducido a una altura de referencia de 382 px, con un ajuste adicional para pantallas de poca altura.
- Se conserva la fotografía de los modelos en el lado derecho y la identidad comercial a la izquierda.
- Se reducen márgenes, tamaños de botones y alturas de las tarjetas.
- Beneficios, categorías y destacados ocupan menos espacio vertical para que se vea más contenido sin perder legibilidad.

## 3. Inicio en móvil

- Encabezado compacto en dos filas: marca/menú/pedido y buscador.
- Eliminado el espacio superior heredado.
- Póster reducido a 386–398 px según ancho, con fotografía visible en la parte inferior.
- Botones del póster en dos columnas.
- Beneficios en una cuadrícula 2 × 2.
- Categorías y productos destacados en dos columnas, con imágenes y textos compactos.
- Promoción de temporada reducida para no dominar la pantalla.
- Se conserva el menú inferior móvil y se desplaza el botón “Volver arriba” para que no lo tape.

## 4. Promociones

Se reemplaza el reclamo gráfico fijo “HASTA 30% DESCUENTO” por “OFERTAS / CL / TEMPORADA”. La tienda no aplica un porcentaje de descuento en los precios mediante ese banner, por lo que no debe prometer un descuento fijo sin una campaña real configurada.

## 5. Edición de productos (se conserva V04.2)

En el panel: `Productos → Editar producto`. Se pueden modificar nombre, códigos, categoría, marca, talla, color, precio, costo, stock general, stock mínimo, imagen, descripción operativa para POS y descripción comercial para catálogo. El formulario guarda ambas descripciones en Supabase.

También se mantiene `Catálogo público` para actualizar la descripción visible al cliente.

La migración `supabase/update_v04_2_product_descriptions.sql` agrega `description`, `catalog_description`, `size` y `color` cuando aún no existen. No hay una migración nueva en V04.3.

## 6. Límites funcionales conocidos

- Tallas y colores se almacenan como listas de texto.
- Stock continúa siendo general por producto; no se administra stock por cada combinación de talla y color.
- El build de producción debe ejecutarse en Vercel o localmente con `npm run build` antes de publicar.
