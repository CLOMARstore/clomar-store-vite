# Clomar Store V04.2

Aplicación de tienda y punto de venta construida con React, Vite y Supabase.

## Novedades V04.2

- Póster de Inicio con identidad visual Clomar Store, fotografía comercial y llamadas a la acción.
- Encabezado de la tienda pública persistente durante el desplazamiento.
- Categorías, destacados y promociones con diseño adaptable a laptop y móvil.
- Descripciones POS y catálogo visibles en el editor de productos.
- POS muestra la descripción operativa y permite buscar por ella.
- Confirmación de actualización real al editar un producto en Supabase.

## Instalación

```bash
npm install
npm run dev
```

Configura estas variables en `.env` local y en Vercel:

```env
VITE_SUPABASE_URL=tu_url_de_supabase
VITE_SUPABASE_ANON_KEY=tu_clave_anon
```

Ejecuta una vez en Supabase SQL Editor la migración:

`supabase/update_v04_2_product_descriptions.sql`

## Compilación

```bash
npm run build
```

Vite utiliza `src/main.jsx` y `src/styles.css`. Los archivos `main.jsx` y `styles.css` de la raíz se conservan sincronizados por compatibilidad con entregas anteriores.

Consulta `LEEME_GITHUB.txt` y `CAMBIOS_V042.md` para instrucciones de despliegue y pruebas.
