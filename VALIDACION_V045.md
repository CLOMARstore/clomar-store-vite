# Validación técnica V04.5

- Se revisó la consulta administrativa: ahora usa `select('*')` y no excluye productos por `active/status` durante la carga.
- Se añadió diagnóstico visual para errores y ausencia de filas, además de fallback restringido al rol propietario.
- Se revisó el ámbito de tienda utilizado por edición, carga de imágenes y desactivación/reactivación.
- Se revisó la alineación del encabezado: 92 px + barra de catálogo de 120 px.
- La sintaxis JSX se verificó con el compilador TypeScript instalado en el entorno.
- La compilación completa `npm run build` no pudo ejecutarse aquí: `vite` no estaba instalado y `npm ci` agotó el tiempo disponible. Debe ejecutarse después de instalar dependencias en el equipo o CI del propietario.
- No se realizó conexión ni prueba contra la instancia Supabase real; requiere sus variables de entorno y credenciales.
