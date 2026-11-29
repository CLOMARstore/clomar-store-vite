# Validación V04.6.3

## Comprobaciones sobre el código

- [x] El formulario ya no bloquea el guardado por la ausencia de una columna opcional de promociones/galería.
- [x] La contingencia de esquema conserva el precio regular si no puede persistir un descuento.
- [x] La contingencia deja el producto como borrador si no puede persistir el estado de publicación.
- [x] La falla de subida a Storage se informa sin cancelar el registro básico.
- [x] Se agregó migración idempotente y diagnóstico de solo lectura.
- [x] No se añadieron credenciales, tokens ni archivos `.env` al paquete.
- [ ] Pendiente: ejecutar la migración V04.6.3 en el proyecto Supabase real.
- [ ] Pendiente: comprobar que `VITE_SUPABASE_URL` en Vercel coincide con el Project URL del proyecto `clomar-store-pro`.
- [ ] Pendiente: validar alta, edición, tallas, colores, galería, descuento y publicación con un producto de prueba.
- [ ] Pendiente: revisar `store_id` de productos existentes si el diagnóstico muestra `SIN_STORE_ID` o un ID distinto al perfil del propietario.

## Resultado

El código fuente quedó preparado para tolerar esquemas parciales y proporcionar mensajes concretos. No se afirma que la base de datos remota haya sido actualizada ni que el despliegue de Vercel esté realizado.
