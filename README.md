# Equipo Dual · Agenda y documentos

App de una sola página para el equipo de la consultoría de Educación Dual.

- **Agenda del equipo**: cada persona marca cada semana las horas en que puede reunirse (bloques de 1 hora, de lunes a sábado, de 6:00 a 23:00 en su hora local). La app cruza las horas de todos y muestra las mejores franjas en la hora de México, Colombia, Uruguay y España.
- **Documentos**: subir lo que se presenta (nombre, objetivo y archivo), descargarlo y comentarlo.

## Técnica

- `index.html`: todo el front (HTML, CSS y JS sin compilar) con `supabase-js` desde un CDN.
- `supabase.sql`: tablas `disponibilidad`, `documentos` y `comentarios`, y el bucket `documentos`. Se ejecuta una vez en el SQL Editor.
- No tiene login: la clave pública (anon) puede leer y escribir solo esas tablas y ese bucket. Cualquiera con el enlace puede usarla.
- El equipo y sus zonas horarias están en la constante `TEAM` de `index.html`.
- Las horas se guardan en UTC (horas desde 1970), así que el cruce es correcto aunque cada persona esté en otro país.
