# Anexo B — Decisiones de alcance

**Propósito:** registrar las decisiones que cambian o precisan el alcance de la v1, con su contexto, alternativas y consecuencias. Cada decisión es estable; si se cambia, se crea una nueva versión de la decisión y se actualiza la especificación.

**Formato:** ligero, inspirado en ADR (Architecture Decision Record).

---

## ADR-001 — Prohibición total de eliminación de movimientos

**Fecha:** 2026-10-25
**Estado:** Aceptada
**Reemplaza:** Ficha Técnica original, `RF8 — Eliminar registros`

### Contexto

La Ficha Técnica original y la Constitución v1.0 permitían que el Administrador eliminara registros. La operación requiere demostrar qué equipo entró y salió, y la auditoría institucional no admite huecos en el historial. Una eliminación, incluso por error, rompe la trazabilidad y abre la puerta a ocultar incidentes.

### Decisión

Ningún rol elimina movimientos ni eventos de auditoría. La corrección se realiza mediante edición restringida, con motivo, valores anteriores y nuevos, y registro en `movement_corrections` y `audit_logs`. La prohibición se refuerza en la base de datos: el usuario de aplicación no tiene `DELETE` sobre `movements` ni `audit_logs`.

### Alternativas consideradas

1. **Eliminación lógica (`deleted_at`):** conserva el dato, pero permite ocultar registros y complica las consultas. Se descarta.
2. **Eliminación solo para el Administrador:** mantiene el riesgo y contradice la auditoría. Se descarta.
3. **Eliminación con aprobación de dos personas:** añade complejidad y sigue permitiendo huecos. Se descarta.

### Consecuencias

- Se elimina la funcionalidad `RF8` de la Ficha original y se documenta como cambio de alcance.
- El SENA debe aprobar el cambio en G1.
- La base de datos requiere permisos restringidos y pruebas que intenten borrar y fallen.
- Los datos erróneos se corrigen, no se borran.

---

## ADR-002 — Jornada operativa configurable

**Fecha:** 2026-10-25
**Estado:** Aceptada

### Contexto

La especificación necesita una definición de "cierre de jornada" para detectar salidas pendientes. La Ficha no fija una hora.

### Decisión

La jornada por defecto es **06:00–22:00** en `America/Bogota`, configurable por variable de entorno o parámetro del sistema. El cierre se ejecuta a las 22:00 y es idempotente. Los días no operativos se controlan con un calendario configurable.

### Consecuencias

- `OQ-01` debe confirmarse con el SENA.
- El job de cierre debe poder ejecutarse manualmente por un Administrador y dejar auditoría.
- Los movimientos fuera de jornada se permiten y se marcan como fuera de horario si el SENA lo requiere más adelante.

---

## ADR-003 — Código de barras Code128 con prefijo `GD-`

**Fecha:** 2026-10-25
**Estado:** Aceptada

### Contexto

La Ficha exige códigos 1D/2D sin definir simbología ni formato. Los escáneres de portería deben leer etiquetas impresas y el serial debe poder recuperarse del código.

### Decisión

Se usa **Code128** con el patrón `GD-<serial>`. El serial sigue siendo el identificador único del hardware; el código es una representación legible por máquina. La etiqueta incluye también el serial en texto.

### Alternativas consideradas

1. **QR:** más capacidad, pero la impresora térmica y los escáneres 1D disponibles no siempre lo soportan.
2. **Solo el serial:** riesgo de colisión con códigos externos y sin prefijo institucional.
3. **EAN/UPC:** requiere registro y no aporta ventajas internas.

### Consecuencias

- La impresora debe soportar Code128.
- El escáner debe configurarse en modo teclado y enviar el código completo.
- La reimpresión queda auditada en `label_prints`.

---

## ADR-004 — Evidencia fotográfica opcional

**Fecha:** 2026-10-25
**Estado:** Aceptada

### Contexto

La Ficha menciona evidencia fotográfica, pero no todas las porterías tienen cámara y la foto añade peso, privacidad y tiempo al registro.

### Decisión

La foto es **opcional** y de prioridad `Could`. Si no se adjunta, el movimiento se registra normalmente. Se guarda en almacenamiento privado y se sirve con URL firmada temporal.

### Consecuencias

- No se bloquea la operación por falta de cámara.
- Se requiere política de retención y limpieza.
- La captura no debe añadir más de 1 segundo al flujo.

---

## ADR-005 — Aprendiz como entidad maestra con alta automática

**Fecha:** 2026-10-25
**Estado:** Aceptada

### Contexto

La Ficha incluye `RF2 — Registrar usuario` (aprendiz), pero el flujo de portería no puede detenerse a llenar un formulario largo. La especificación v1.0 no tenía un módulo claro para aprendices.

### Decisión

El aprendiz es una entidad maestra identificada por documento. Durante la entrada, si el documento no existe, se crea con los datos mínimos; si existe, se actualizan los campos modificables. No se crea un módulo separado en v1.

### Consecuencias

- Se evita duplicidad de aprendices.
- Los datos del aprendiz se comparten entre movimientos.
- Un cambio de ficha o programa se refleja en las consultas del maestro; el movimiento conserva una copia del documento y del nombre para no alterar el histórico.
- Si el SENA exige congelar también ficha y programa, se añadirán a la copia histórica del movimiento.

---

## ADR-006 — PWA y funcionamiento offline fuera de v1

**Fecha:** 2026-10-25
**Estado:** Aceptada

### Contexto

La Ficha menciona "arquitectura WPA", probablemente refiriéndose a PWA. La operación depende de un VPS externo y de Internet; implementar sincronización offline añade conflictos, colas y riesgos de duplicidad.

### Decisión

La v1 es una **aplicación web adaptativa** que requiere conexión. No hay PWA, service workers ni registro offline. La contingencia ante fallos de red es la búsqueda manual cuando el servicio está disponible; si el servicio no está disponible, se usa el procedimiento manual institucional.

### Consecuencias

- Se reduce complejidad y riesgo.
- La disponibilidad depende del VPS y de la conexión (riesgo `R-01`).
- Una futura v2 puede evaluar PWA con sincronización y resolución de conflictos.

---

## ADR-007 — Movimientos append-only y correcciones separadas

**Fecha:** 2026-10-25
**Estado:** Aceptada

### Contexto

La especificación v1.0 describía los movimientos como eventos, pero no definía cómo corregir un error sin borrar ni alterar el histórico.

### Decisión

`movements` es una tabla **append-only**: solo recibe `INSERT`. Las correcciones se guardan en `movement_corrections`, una fila por campo modificado, con valor anterior, valor nuevo, motivo y usuario. La auditoría se guarda en `audit_logs`.

### Consecuencias

- El histórico original siempre es reconstruible.
- Las consultas deben unir el movimiento con sus correcciones para mostrar el dato vigente.
- No se usa `updated_at` en `movements`.
- La edición concurrente se controla con un número de versión o una comprobación de `updated_at` en la entidad afectada.

---

## ADR-008 — Cierre de jornada mediante proceso programado

**Fecha:** 2026-10-25
**Estado:** Aceptada

### Contexto

El dashboard debe mostrar equipos que quedaron dentro al finalizar la jornada. No basta con calcularlo bajo demanda porque se necesita una marca histórica de qué se consideró pendiente cada día.

### Decisión

Un job programado a las 22:00 crea un registro en `shift_closures`, cuenta las estancias abiertas y las marca con `shift_closure_id`. El job es idempotente y puede ejecutarse manualmente por un Administrador, con motivo y auditoría.

### Consecuencias

- Se conserva evidencia de cada cierre.
- Si el job falla, el dashboard puede recalcular pendientes y alertar.
- La hora del cierre es configurable (`ADR-002`).

---

## ADR-009 — Stack y versiones de despliegue

**Fecha:** 2026-10-25
**Estado:** Aceptada

### Contexto

La Ficha menciona PHP 8.3 y Nginx, mientras que el repositorio ya usa Laravel 13.8, runtime PHP 8.5 de Sail, MySQL 8.4 y Caddy. La documentación debe reflejar lo que realmente se despliega.

### Decisión

Se fija PHP con piso `^8.3` y runtime de despliegue `8.5`; Laravel `13.8`; MySQL `8.4`; Caddy como proxy con TLS; Docker Compose sobre Ubuntu Server 24.04. Cualquier cambio de versión mayor requiere enmienda constitucional.

### Consecuencias

- Se elimina la referencia a Nginx en la documentación.
- El `compose.yaml` es la fuente de verdad del entorno.
- La CI debe usar la misma versión que producción.

---

## ADR-010 — Catálogo de equipos y aprendices en v1

**Fecha:** 2026-11-01
**Estado:** Aceptada

### Contexto

La spec v2.1 creaba equipos y aprendices de forma implícita durante la entrada. Eso funcionaba para la operación, pero no permitía corregir datos maestros, desactivar equipos fuera de servicio ni consultar el historial de un aprendiz.

### Decisión

Se añaden `US-13` (Gestionar equipos) y `US-14` (Gestionar aprendices). El Administrador administra los catálogos; el Vigilante solo puede crear el registro mínimo durante una entrada. La desactivación no elimina y conserva el historial.

### Alternativas consideradas

1. **Mantener el alta implícita:** simple, pero sin control de datos maestros. Se descarta.
2. **Crear un módulo de inventario:** excede el alcance de v1. Se descarta.
3. **Delegar todo al Administrador:** bloquea la portería cuando falta un equipo. Se descarta.

### Consecuencias

- Se añaden `RF-16` y `RF-17`.
- El Vigilante gana un flujo mínimo de alta durante la entrada.
- El Administrador asume la edición y desactivación.
- La spec incorpora `US-13` y `US-14`.

---

## ADR-011 — Contraseña sin recuperación por correo en v1

**Fecha:** 2026-11-01
**Estado:** Aceptada

### Contexto

La spec v2.1 exigía el cambio de contraseña en el primer ingreso, pero no definía cómo recuperarla. La institución no garantiza que todos los usuarios tengan correo activo y la recuperación por correo añade dependencia externa.

### Decisión

En v1 el Administrador restablece la contraseña y el usuario debe cambiarla en el siguiente ingreso. No hay recuperación automática por correo ni preguntas de seguridad. El cambio propio se hace con la contraseña actual.

### Alternativas consideradas

1. **Recuperación por correo:** depende de un servicio externo y de correos válidos. Se descarta.
2. **Preguntas de seguridad:** añaden datos sensibles y riesgo. Se descarta.
3. **Segundo factor:** fuera del alcance de v1. Se descarta.

### Consecuencias

- Se añade `RF-18` y `US-16`.
- El Administrador es el único que restablece contraseñas ajenas.
- El usuario debe cambiar la contraseña temporal.
- La recuperación por correo queda para una v2.

---

## ADR-012 — Frontend 100% CSS propio y retiro de Bootstrap

**Fecha:** 2026-11-01
**Estado:** Aceptada (enmienda constitucional v1.2 aprobada)

### Contexto

El prototipo usa Bootstrap 5, Popper, Tailwind, PurgeCSS y Driver.js. Bootstrap permitió prototipar rápido, pero la versión final debe ser fluida, liviana y con identidad propia. Cargar una librería completa para usar una fracción de sus clases contradice el objetivo de rendimiento y dificulta el control visual.

### Decisión

La versión final usa **CSS propio al 100%**. Bootstrap queda como referencia de prototipado y no se incluye en producción. Se conservan los iconos de Bootstrap Icons únicamente como SVG copiados al proyecto. Se eliminan Tailwind, PurgeCSS y las dependencias que no aporten valor medible. Los logos y recursos de marca se sirven en SVG. **Driver.js se conserva** porque implementa la ayuda guiada de `US-17` / `RF-19` (`ADR-013`).

### Alternativas consideradas

1. **Mantener Bootstrap con PurgeCSS:** reduce el peso, pero conserva la dependencia, los estilos genéricos y el costo de mantenimiento. Se descarta.
2. **Migrar a Tailwind:** añade otra capa de utilidades y un paso de build; no resuelve la identidad propia. Se descarta.
3. **CSS propio con tokens y componentes:** mayor control, menos peso y una identidad coherente. Se elige.

### Consecuencias

- Se tramitó la enmienda **MINOR** a `00-constitution.md` §5.3 y §9 (v1.2, aprobada).
- Se eliminan Bootstrap CSS/JS, Popper, Tailwind y PurgeCSS del build final.
- Se crea un sistema de tokens, componentes Blade y un sprite/componente de iconos SVG.
- Todo cambio visual requiere aprobación del usuario (`05-frontend.md` §5).
- El rendimiento se controla con un presupuesto medible (`05-frontend.md` §4) y la puerta de sprint (`07-quality.md` §3).

---

## ADR-013 — Conservar Driver.js para la ayuda guiada

**Fecha:** 2026-11-01
**Estado:** Aceptada

### Contexto

El prototipo incluye tours guiados con Driver.js en el selector de rol y en el panel de portería. La ayuda contextual es una capacidad de usabilidad que reduce la dependencia de capacitación y ya forma parte de la experiencia del sistema. Retirarla obligaría a reimplementar resaltado, navegación, teclado y posicionamiento.

### Decisión

Se conserva **Driver.js** como base de los tours guiados de `US-17` / `RF-19`. La librería se carga **bajo demanda**, solo cuando el usuario activa la ayuda, y su CSS entra en el presupuesto de la página. La capacidad se documenta en `01-spec.md` y se prueba con los criterios `CA-17.1` a `CA-17.7`.

### Alternativas consideradas

1. **Tour propio de menos de 3 KB:** reduce dependencia, pero reimplementa foco, teclado, posicionamiento y responsive. Se descarta por costo y riesgo de regresión.
2. **Retirar la ayuda guiada:** elimina una capacidad útil y ya validada en el prototipo. Se descarta.
3. **Driver.js bajo demanda:** conserva la capacidad con impacto controlado en la carga inicial. Se elige.

### Consecuencias

- `Driver.js` permanece en `package.json` y en el build.
- La carga es dinámica: no afecta el primer render (`CA-17.7`).
- El peso y el CSS se miden en T-016 y en la puerta de sprint.
- Se añade `US-17`, `RF-19` y la decisión `OQ-19` en la especificación v3.1.
- La constitución v1.2 registra Driver.js como tecnología de tours guiados.

---

## Registro de decisiones

| ID | Decisión | Estado | Impacto |
| --- | --- | --- | --- |
| ADR-001 | Prohibición total de eliminación | Aceptada | Alto |
| ADR-002 | Jornada 06:00–22:00 configurable | Aceptada | Medio |
| ADR-003 | Code128 `GD-<serial>` | Aceptada | Medio |
| ADR-004 | Foto opcional (`Could`) | Aceptada | Bajo |
| ADR-005 | Aprendiz maestro con alta automática | Aceptada | Medio |
| ADR-006 | Sin PWA/offline en v1 | Aceptada | Medio |
| ADR-007 | Movimientos inmutables + correcciones | Aceptada | Alto |
| ADR-008 | Cierre de jornada programado | Aceptada | Medio |
| ADR-009 | Stack y versiones reales | Aceptada | Medio |
| ADR-010 | Catálogo de equipos y aprendices en v1 | Aceptada | Medio |
| ADR-011 | Contraseña sin recuperación por correo en v1 | Aceptada | Medio |
| ADR-012 | Frontend 100% CSS propio y retiro de Bootstrap | Aceptada | Alto |
| ADR-013 | Conservar Driver.js para la ayuda guiada | Aceptada | Medio |
