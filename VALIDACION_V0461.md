# Validación V04.6.1

- [x] Se identificó el campo que falta según el error de Supabase: `catalog_discount_active`.
- [x] Se incluyeron las cuatro columnas requeridas por la galería/promociones.
- [x] La migración utiliza `ADD COLUMN IF NOT EXISTS` y normaliza solo valores nulos.
- [x] Se incluyó la recarga de caché PostgREST.
- [x] El editor muestra una instrucción concreta ante el error de esquema.
- [x] Las copias `main.jsx` y `src/main.jsx` se mantienen sincronizadas.
- [ ] Pendiente: ejecutar el SQL en el proyecto Supabase del usuario.
- [ ] Pendiente: compilar y probar el despliegue en la cuenta Vercel del usuario.
- [ ] Pendiente: guardar un producto de prueba con y sin descuento.

No se afirma que la base de datos de producción ya esté corregida: el SQL requiere ejecución por el propietario en Supabase.
