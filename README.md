# Clomar Store V04.6.1

Hotfix de compatibilidad entre el editor de productos y el esquema Supabase.

## Error atendido

`PGRST204: Could not find the 'catalog_discount_active' column of 'products' in the schema cache`.

## Antes de probar el editor

Ejecutar obligatoriamente en Supabase → SQL Editor el archivo:

`supabase/fix_v046_product_discount_schema.sql`

El script agrega de forma segura las columnas que requiere el editor, incluidas galería y promociones, actualiza la función de metadatos públicos y solicita a PostgREST recargar su esquema. Al final muestra una consulta de verificación.

> Importante: subir un archivo SQL a GitHub no lo ejecuta en Supabase.

## Instalación del frontend

```bash
npm ci
npm run build
```

Publicar el proyecto en GitHub/Vercel conservando las variables `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY`. No subir `.env`.

## Verificación funcional

- Crear un producto sin descuento.
- Editar el producto y activar un descuento.
- Verificar el precio regular tachado y el precio final.
- Agregar más de una URL de imagen y comprobar la galería.
- Confirmar que los productos existentes conservan sus datos.
