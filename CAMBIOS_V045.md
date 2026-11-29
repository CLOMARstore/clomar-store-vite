# Cambios V04.5 — Clomar Store

## 1. Recuperación de productos en el panel
- La consulta administrativa ahora usa `select('*')`, por lo que una columna opcional pendiente de migración ya no deja toda la lista en cero.
- Se eliminan los filtros rígidos `status = Activo` y `active = true` en la carga del módulo Productos. El administrador puede localizar también registros inactivos o antiguos; el POS sigue excluyendo los productos marcados como inactivos.
- Para el rol propietario, si la tienda del perfil no contiene registros, se intenta recuperar la tienda principal de Clomar Store (`DEFAULT_STORE_ID`). No se aplica ese fallback a usuarios de otros roles.
- Si hay un error de lectura o no existen filas, el panel muestra un aviso, el identificador de tienda y una acción para reintentar.
- Si se recupera la tienda principal, la edición y los módulos operativos usan ese mismo `store_id` para evitar que las actualizaciones fallen por un vínculo distinto.

## 2. Encabezado del catálogo
- El encabezado de escritorio se fija en 92 px (54 + 38).
- La banda de categorías, título y búsqueda comienza exactamente debajo del encabezado, en `top: 92px`, y mantiene una altura de 120 px.
- Se ajusta el anclaje del panel de filtros y de los saltos a secciones para que no queden debajo de la banda fija.
- En móvil se conserva el encabezado compacto y el comportamiento del menú desplegable y filtros emergentes de V04.4.

## 3. Migración
Ejecutar `supabase/update_v04_5_product_data_and_store_scope.sql` en Supabase SQL Editor. La migración agrega columnas faltantes y normaliza únicamente valores nulos; no elimina ni reemplaza los datos comerciales.

## 4. Verificación
```bash
npm ci
npm run build
```

La lectura real de los datos requiere que las variables de Supabase apunten al proyecto correcto y que el usuario autenticado tenga permiso de lectura sobre `products`.
