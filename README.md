# Clomar Store V04.6

Tienda virtual y punto de venta construidos con React, Vite y Supabase.

## Correcciones V04.6
- Se eliminó la franja fija de categorías y búsqueda del catálogo de escritorio. Ahora forma parte del flujo normal de la página y no se desplaza por separado del contenido.
- Se retiró el `backdrop-filter` de los controles flotantes que podía producir bandas borrosas sobre las fotografías.
- La barra de ordenamiento, el contador y la información de resultados permanecen en el flujo normal; no cubren imágenes, nombres ni precios.
- El panel de filtros de escritorio usa `position: sticky` dentro de su columna, debajo del encabezado principal, sin superponerse a las tarjetas.
- Se desactivó el zoom artificial de las imágenes del catálogo para conservar su nitidez y mostrar el producto completo.
- Se conserva el comportamiento móvil de V04.5: encabezado compacto, filtros en panel emergente y navegación inferior.
- Se conservan las funciones de productos, galería, URLs adicionales, variantes, descripciones y promociones de versiones anteriores.

## Instalación
```bash
npm ci
npm run dev
```

## Variables de entorno
Configurar en `.env` local y en Vercel (no subir claves a GitHub):
```env
VITE_SUPABASE_URL=tu_url_de_supabase
VITE_SUPABASE_ANON_KEY=tu_clave_anon
```

## Migraciones Supabase
No se requiere una migración SQL nueva para los ajustes visuales V04.6. Si todavía no se aplicaron los cambios de datos de V04.2, V04.4 y V04.5, consultar los scripts incluidos en `supabase/` y aplicarlos en el orden indicado en los README de esas versiones.

## Edición de productos
Panel administrativo → **Productos → Editar producto**. Las funciones previas permiten editar imágenes, URLs adicionales, descripciones, marca, talla, color, precios, descuentos y stock.

## Publicación
1. Descomprimir el ZIP.
2. Subir el contenido del proyecto al repositorio GitHub, reemplazando la versión anterior.
3. Confirmar que las variables `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY` estén configuradas en Vercel.
4. Ejecutar `npm ci` y `npm run build` localmente o dejar que Vercel compile el proyecto.
5. Revisar el catálogo en escritorio y móvil después del despliegue.

No se modifican datos ni relaciones `store_id` en Supabase en esta versión.
