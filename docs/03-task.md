# Backlog de tareas — GERDIS

**Producto:** Gestión y Registro de Dispositivos del SENA
**Versión:** 0.3
**Estado:** Vigente para G3
**Fecha:** 2026-11-01
**Documento rector:** `00-constitution.md` v1.2
**Especificación:** `01-spec.md` v3.1
**Plan técnico:** `02-plan.md` v0.2
**Trazabilidad:** `04-traceability.md`

**Propósito:** este documento contiene **solo tareas**. Cada tarea es una unidad atómica con identificador, historia o requisito asociado, dependencia, evidencia, verificación y estado. Las reglas técnicas, los procedimientos y los criterios de aprobación viven en los documentos de apoyo.

**Regla de oro:** una tarea no se cierra por "funciona en local". Se cierra cuando su verificación pasa y su evidencia existe. La aprobación de la puerta es un estado del sprint, no de la tarea. Si la tarea toca interfaz, además requiere aprobación visual del usuario.

---

## 0. Control del documento

**Documentos de apoyo:**

- [`05-frontend.md`](./05-frontend.md): reglas de CSS, SVG, fuentes, rendimiento y revisión visual.
- [`06-database.md`](./06-database.md): implementación manual de MySQL, scripts, permisos y respaldo.
- [`07-quality.md`](./07-quality.md): atomicidad, puertas `SG`, pruebas, CI y cobertura.

**Relacionados:** [Constitución](./00-constitution.md) · [Especificación](./01-spec.md) · [Plan](./02-plan.md) · [Trazabilidad](./04-traceability.md) · [Anexo A](./anexos/A-equivalencia-requerimientos.md) · [Anexo B](./anexos/B-decisiones-de-alcance.md)

| Versión | Fecha | Cambio |
| --- | --- | --- |
| 0.1 | 2026-11-01 | Backlog inicial por fases con detalle técnico embebido |
| 0.2 | 2026-11-01 | Reescritura lean: solo tareas por sprint; el detalle técnico pasa a `05-frontend.md`, `06-database.md` y `07-quality.md`; se incorpora `US-17` (ayuda guiada con Driver.js) |
| 0.3 | 2026-11-01 | Se añade la columna `Verificación`, se corrige la definición de `Hecha`, se divide `T-002` en cuatro tareas (`T-002`, `T-006`, `T-007`, `T-008`), se añade el protocolo de ejecución para la IA (§1.5) y se resuelve `DT-09` |

---

## 1. Cómo se lee este backlog

### 1.1 Formato de tarea

| Campo | Contenido |
| --- | --- |
| `ID` | `T-xxx`, estable y único |
| `Tarea` | Acción verificable, en una sola responsabilidad |
| `US/RF` | Historia o requisito que cubre |
| `Depende` | Tarea o decisión que debe estar cerrada antes |
| `Evidencia` | Qué se entrega para demostrar que se hizo |
| `Verificación` | Comprobación ejecutable que demuestra que la tarea quedó bien |
| `Estado` | `Pendiente`, `En curso`, `En revisión UI`, `Bloqueada` o `Hecha` |

### 1.2 Atomicidad

Una tarea es atómica si produce un cambio verificable y reversible, tiene una sola responsabilidad, se puede probar aislada, no depende de una tarea abierta y cabe en un pull request revisable. Si no cumple, se divide. El criterio completo está en [`07-quality.md`](./07-quality.md) §2.

### 1.3 Aprobación

Cada sprint cierra con una puerta `SG-xx` que ejecuta pruebas, cobertura, build, Lighthouse y guardas de frontend. El resultado se registra en [`07-quality.md`](./07-quality.md) §9. Un sprint con interfaz no se cierra sin el checkpoint `RV` aprobado por el usuario. Las excepciones por sprint están en [`07-quality.md`](./07-quality.md) §3.2.

### 1.4 Estados

| Estado | Significado |
| --- | --- |
| `Pendiente` | Identificada, sin iniciar |
| `En curso` | Con trabajo activo |
| `En revisión UI` | Implementada y verificada; espera aprobación visual del usuario |
| `Bloqueada` | Depende de una decisión, una enmienda, una herramienta o un tercero |
| `Hecha` | Verificación ejecutada, evidencia registrada y trazabilidad actualizada |

La puerta `SG-xx` se aprueba cuando **todas** las tareas del sprint están en `Hecha` y se cumplen las condiciones de [`07-quality.md`](./07-quality.md) §3. Una tarea no espera a la puerta para cerrarse.

### 1.5 Protocolo de ejecución para la IA

Ciclo obligatorio por cada tarea:

1. **Leer** la fila de la tarea y el documento de apoyo que enlaza (`05-frontend.md`, `06-database.md` o `07-quality.md`).
2. **Comprobar dependencias**: si `Depende` incluye una tarea que no está `Hecha` o una decisión abierta, la tarea pasa a `Bloqueada` y se detiene.
3. **Marcar `En curso`** en la tabla del sprint.
4. **Implementar** solo el alcance de la tarea; no se tocan archivos de otras tareas.
5. **Verificar** ejecutando la columna `Verificación`. Si no pasa, no se avanza.
6. **Registrar evidencia** en la ruta de la columna `Evidencia` y anotarla en [`04-traceability.md`](./04-traceability.md) §5.
7. **Cerrar**: pasar a `Hecha` solo si la verificación pasó y la evidencia existe. Si toca interfaz, pasar a `En revisión UI` y esperar al usuario.
8. **No autoaprobar**: la IA nunca firma un `RV`, nunca resuelve una decisión del usuario y nunca marca un `SG` como aprobado sin ejecutar el pipeline.

Reglas de ejecución:

- Una tarea es un cambio verificable. Si la implementación toca más de una capa, se detiene y se propone dividir la tarea.
- Si una verificación no se puede ejecutar por falta de herramienta, la tarea queda `Bloqueada` con la causa escrita; no se marca `Hecha`.
- El estado del sprint se escribe primero en [`07-quality.md`](./07-quality.md) §9; §15 solo lo refleja.
- No se hace commit ni push sin autorización explícita del usuario.

---

## 2. Mapa de sprints

| Sprint | Objetivo | Gate | Tareas |
| --- | --- | --- | --- |
| `S-00` | Baseline, presupuesto y control | `SG-00` | T-001 a T-008 |
| `S-01` | Fundación del frontend con CSS propio | `SG-01` | T-010 a T-018 |
| `S-02` | Pantallas operativas aprobadas | `SG-02` | T-020 a T-023 |
| `S-03` | Pantallas administrativas y cierre visual | `SG-03` | T-024 a T-027 |
| `S-04` | MySQL manual | `SG-04` | T-030 a T-037 |
| `S-05` | Autenticación y usuarios | `SG-05` | T-040, T-041 |
| `S-06` | Catálogos, movimientos y evidencia | `SG-06` | T-042 a T-045, T-052 |
| `S-07` | Anomalías, dashboard e historial | `SG-07` | T-046 a T-048 |
| `S-08` | Cierre, reportes y auditoría | `SG-08` | T-049 a T-051 |
| `S-09` | Calidad, carga y accesibilidad | `SG-09` | T-060 a T-066 |
| `S-10` | Despliegue y entrega | `SG-10` | T-070 a T-073 |

**Regla de secuencia:** un sprint no inicia si el gate anterior está bloqueado. `S-04` requiere el modelo aprobado en G2.

---

## 3. `S-00` — Baseline y control

**Objetivo:** congelar la línea base, el presupuesto de rendimiento y el protocolo de revisión antes de tocar el prototipo.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-001 | Congelar baseline del prototipo: Lighthouse, capturas y pesos | Todas las de interfaz | — | `docs/evidencias/baseline/` | `npm run baseline` genera 10 reportes (5 rutas × escritorio/móvil) y un `resumen.md` con scores y pesos | Pendiente |
| T-002 | Presupuesto de rendimiento y `lighthouserc.json` | RNF-01, RNF-09, RNF-13 | T-001 | `lighthouserc.json` y tabla de presupuesto | `npx lhci assert` compara contra el baseline y falla si una métrica empeora | Pendiente |
| T-003 | Protocolo de revisión visual con el usuario | Todas las de interfaz | — | Plantilla y registro en `docs/evidencias/revisiones-ui/` | Plantilla creada y primer `RV` registrado con decisión explícita del usuario; la IA no lo cierra | Pendiente |
| T-004 | Auditoría de dependencias, assets, licencias e iconos usados | Todas las de interfaz | — | `docs/evidencias/auditoria-assets.md` | `npm ls --all` y `composer show` sin licencias incompatibles; inventario de iconos con origen | Pendiente |
| T-005 | Enmienda constitucional v1.2 para retirar Bootstrap | Todas las de interfaz | Decisión del usuario | `ADR-012` aceptado y constitución v1.2 | `00-constitution.md` v1.2 y `ADR-012` en estado Aceptada | Hecha |
| T-006 | Guardas de frontend: Bootstrap, Tailwind, emojis y raster | RNF-01, RNF-11 | T-002 | `scripts/check-frontend.mjs` | El script sale con código 0 sobre el estado actual y detecta restos inyectados a propósito | Pendiente |
| T-007 | Pipeline `sprint-gate` | RNF-11 | T-002, T-006 | `scripts/sprint-gate.mjs` y `.github/workflows/sprint-gate.yml` | `node scripts/sprint-gate.mjs S-00` produce un resultado válido de `SG` y escribe la evidencia del sprint | Pendiente |
| T-008 | Comando local `npm run quality` | RNF-11 | T-006, T-007 | Script en `package.json` | `npm run quality` ejecuta lint, pruebas, build y guardas; sale con 0 en verde | Pendiente |

**Cierre de sprint:** el usuario conoce el baseline, aprueba el protocolo `RV` y la enmienda v1.2 ya está cerrada. `SG-00` se aprueba con las excepciones de [`07-quality.md`](./07-quality.md) §3.2.

---

## 4. `S-01` — Fundación del frontend

**Objetivo:** sustituir el andamiaje de prototipo por un sistema propio de tokens, componentes, iconos, fuentes y JavaScript mínimo. Reglas en [`05-frontend.md`](./05-frontend.md).

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-010 | Sistema de diseño y tokens CSS | Todas las de interfaz | T-001, T-004 | `resources/css/tokens.css` y guía | `npm run build` compila y `scripts/check-tokens.mjs` no encuentra colores fuera de tokens | Pendiente |
| T-011 | Arquitectura CSS propia y build por página | RNF-01, RNF-11 | T-010 | Estructura, build y comparación de pesos | `npm run build` genera un CSS por página y `scripts/check-budget.mjs` valida ≤ 20 KB gzip | Pendiente |
| T-012 | Layouts y componentes Blade base | Todas las de interfaz | T-011 | Componentes y página de muestra | `php artisan view:cache` sin errores y la página de muestra renderiza todos los componentes | Pendiente |
| T-013 | Sistema de iconos SVG | Todas las de interfaz | T-004 | Sprite o `<x-icon>` y lista de iconos | `php artisan test --filter=IconTest` y búsqueda sin `<i class="bi` ni fuentes de iconos | Pendiente |
| T-014 | Fuentes locales y carga controlada | RNF-01, RNF-14 | T-004 | Informe de fuentes y cero peticiones externas | `scripts/check-external.mjs` reporta 0 peticiones externas y fuentes ≤ 120 KB | Pendiente |
| T-015 | Retirar Bootstrap, Tailwind, PurgeCSS y código muerto | RNF-01, RNF-11 | T-005, T-012, T-013 | `npm ls` limpio, búsqueda sin restos y build | `npm ls bootstrap tailwindcss @fullhuman/postcss-purgecss` vacío, `scripts/check-frontend.mjs` en 0 y build OK | Pendiente |
| T-016 | JavaScript mínimo y módulos propios, con tours de Driver.js bajo demanda | US-17 / RNF-01, RNF-04 | T-012 | Módulos, peso, carga bajo demanda y prueba de teclado y tour | `scripts/check-js-budget.mjs` ≤ 25 KB gzip; Driver.js en chunk separado y `CA-17.1` a `CA-17.7` en verde | Pendiente |
| T-017 | Assets de marca en SVG | Todas las de interfaz | T-004 | Logo, favicon y búsqueda sin raster | `scripts/check-frontend.mjs` reporta 0 assets raster de marca y el favicon es SVG | Pendiente |
| T-018 | Base de accesibilidad y movimiento | RNF-09 | T-012 | Informe de auditoría y correcciones | `npx axe` sin fallos críticos y recorrido completo con `prefers-reduced-motion` | Pendiente |

**Cierre de sprint:** cada página carga solo su CSS y su JS, no queda Bootstrap ni Tailwind, Driver.js se conserva bajo demanda y la fundación pasa revisión visual.

---

## 5. `S-02` — Pantallas operativas

**Objetivo:** reconstruir el selector de rol y los accesos de portería con el sistema propio, con aprobación visual por pantalla. Checkpoints en [`05-frontend.md`](./05-frontend.md) §5.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-020 | Selector de rol (`/`) con `RV-01` | US-01, US-17, RNF-04, RNF-09 | T-012, T-013, T-014 | Capturas, Lighthouse y aprobación | Lighthouse ≥ presupuesto en `/` y `RV-01` aprobado por el usuario | Pendiente |
| T-021 | Login de portería (`/portero`) con `RV-02` | US-01, US-16 | T-012, T-014 | Capturas, teclado y aprobación | Formulario usable solo con teclado y `RV-02` aprobado | Pendiente |
| T-022 | Login de administrador (`/administrador`) con `RV-03` | US-01, US-16 | T-012, T-014 | Capturas, cero peticiones externas y aprobación | `scripts/check-external.mjs` en 0 y `RV-03` aprobado | Pendiente |
| T-023 | Panel de portería (`/p`) con `RV-04` y `RV-05` | US-02 a US-06, US-17 | T-012, T-013, T-016 | Capturas, flujo por teclado y aprobación | Flujo de escaneo completo con teclado y `RV-04`/`RV-05` aprobados | Pendiente |

**Cierre de sprint:** las cuatro pantallas operativas quedan en `Hecha` con `RV` aprobado y sin deuda de Bootstrap.

---

## 6. `S-03` — Pantallas administrativas y cierre visual

**Objetivo:** reconstruir el panel administrativo, cubrir estados y responsive, y cerrar la deuda visual del prototipo.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-024 | Panel de administrador (`/a`) con `RV-06` y `RV-07` | US-07 a US-15, US-17 | T-012, T-013, T-016 | Capturas, teclado y aprobación | Navegación completa por teclado y `RV-06`/`RV-07` aprobados | Pendiente |
| T-025 | Estados, feedback y microinteracciones con `RV-08` | Todas las de interfaz | T-012 | Guía de estados y prueba de flujo | Cada estado (carga, vacío, error, éxito) reproducible y `RV-08` aprobado | Pendiente |
| T-026 | Responsive y matrices de dispositivo con `RV-09` | RNF-13 | T-020 a T-025 | Matriz de capturas y aprobación | Capturas en 1366×768, 768×1024 y móvil sin scroll horizontal y `RV-09` aprobado | Pendiente |
| T-027 | Cierre de deuda visual del prototipo con `RV-10` | Todas las de interfaz | T-020 a T-026 | Checklist en cero y aprobación final | Checklist de `05-frontend.md` en cero y `RV-10` aprobado | Pendiente |

**Cierre de sprint:** frontend completo, aprobado y sin emojis, sin assets raster de marca y sin CSS heredado.

---

## 7. `S-04` — MySQL manual

**Objetivo:** implementar el esquema de dominio con scripts manuales versionados y conectar Laravel. Procedimiento en [`06-database.md`](./06-database.md).

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-030 | Plan de base de datos manual: ERD, diccionario y convenciones | Todas | Modelo aprobado en G2 | `database/manual/README.md`, ERD y diccionario | README, ERD y diccionario revisados; cada tabla del plan tiene columna, tipo y restricción | Pendiente |
| T-031 | Script de esquema `01-schema.sql` | Todas | T-030 | Ejecución limpia y `05-checks.sql` en verde | `mysql < 01-schema.sql` en base vacía y `05-checks.sql` sin filas de error | Pendiente |
| T-032 | Datos iniciales `02-reference-data.sql` | US-01, US-07, US-15 | T-031 | Consulta de verificación y guía de primer ingreso | Script idempotente y consulta de verificación con los registros esperados | Pendiente |
| T-033 | Usuarios y permisos `03-app-users.sql` | RNF-07 | T-031 | `SHOW GRANTS` y `DELETE` rechazado | `SHOW GRANTS` coincide con la matriz y `DELETE`/`UPDATE` sobre tablas inmutables falla | Pendiente |
| T-034 | Respaldo y restauración | RNF-08 | T-031, T-033 | Acta de simulacro con duración y resultado | Respaldo restaurado en base limpia con conteos idénticos y acta firmada | Pendiente |
| T-035 | Conexión de Laravel a MySQL | Todas | T-031, T-033 | `php artisan about` y prueba de lectura y escritura | `php artisan about` muestra MySQL y una prueba de feature lee y escribe | Pendiente |
| T-036 | Ejecución manual guiada y evidencia | Todas | T-031 a T-035 | Acta en `docs/evidencias/mysql/` | Una segunda persona repite el README sin ayuda y firma el acta | Pendiente |
| T-037 | Diccionario y ERD publicados | Todas | T-030, T-031 | Archivos y enlaces válidos | Enlaces del README resuelven y el diccionario cubre todas las tablas | Pendiente |

**Cierre de sprint:** otra persona repite la implementación con el README, los permisos se verifican y la restauración se prueba.

---

## 8. `S-05` — Autenticación y usuarios

**Objetivo:** habilitar el acceso real, la sesión y la administración de usuarios.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-040 | Autenticación, sesión, bloqueo y contraseñas | US-01, US-16 / RF-01, RF-18 | T-035 | Pruebas de login, bloqueo, cambio y restablecimiento | `php artisan test --filter=Auth` en verde con casos de bloqueo y política de contraseña | Pendiente |
| T-041 | Usuarios y roles | US-11 / RF-12 | T-040 | Pruebas de alta, edición, desactivación y último Administrador | `php artisan test --filter=User` en verde, incluido el último Administrador | Pendiente |

**Cierre de sprint:** login real, roles aplicados y pruebas de autorización en verde.

---

## 9. `S-06` — Catálogos, movimientos y evidencia

**Objetivo:** registrar entradas y salidas con catálogos, búsqueda de contingencia y evidencia fotográfica.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-042 | Catálogo de equipos y etiquetas | US-13, US-05 / RF-16, RF-05 | T-035, T-040 | Pruebas de unicidad, edición, desactivación y Code128 | `php artisan test --filter=Device` en verde y etiqueta Code128 decodificable | Pendiente |
| T-043 | Catálogo de aprendices | US-14 / RF-17 | T-035, T-040 | Pruebas de documento único, edición y alta mínima | `php artisan test --filter=Apprentice` en verde con documento duplicado rechazado | Pendiente |
| T-044 | Movimientos de entrada y salida | US-02, US-03 / RF-02, RF-03 | T-042, T-043 | Pruebas de estancia, cierre, duplicado y hora oficial | `php artisan test --filter=Movement` en verde, incluido doble escaneo y hora del servidor | Pendiente |
| T-045 | Búsqueda de contingencia | US-04 / RF-06 | T-042, T-043 | Pruebas de serial, documento, nombre, ficha y programa | `php artisan test --filter=Search` en verde con los cinco criterios | Pendiente |
| T-052 | Evidencia fotográfica privada | US-02 / RF-07 | T-044 | Pruebas de almacenamiento privado y URL temporal | La foto no es accesible sin sesión y la URL temporal expira | Pendiente |

**Cierre de sprint:** un movimiento completo funciona de punta a punta con evidencia y sin duplicados.

---

## 10. `S-07` — Anomalías, dashboard e historial

**Objetivo:** registrar anomalías, exponer métricas operativas y consultar el historial con correcciones auditadas.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-046 | Anomalías y revisiones | US-06 / RF-08 | T-044 | Pruebas de marca, observación y revisión sin borrado | `php artisan test --filter=Anomaly` en verde y el registro no se elimina | Pendiente |
| T-047 | Dashboard operativo | US-07 / RF-09 | T-044, T-046 | Pruebas de métricas, filtros y alcance por rol | Métricas coinciden con datos sembrados y el Vigilante no accede | Pendiente |
| T-048 | Historial y correcciones auditadas | US-08, US-09 / RF-15, RF-10 | T-044 | Pruebas de filtros, detalle, motivo y conflicto | `php artisan test --filter=History` en verde y la corrección deja rastro de auditoría | Pendiente |

**Cierre de sprint:** métricas correctas, anomalías trazables y correcciones sin pérdida de historial.

---

## 11. `S-08` — Cierre, reportes y auditoría

**Objetivo:** cerrar la jornada, emitir reportes y garantizar auditoría inmutable.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-049 | Cierre de jornada y pendientes | US-15 / RF-09 | T-044 | Pruebas de cierre automático, manual e idempotencia | `php artisan test --filter=ShiftClosure` en verde y dos cierres no duplican | Pendiente |
| T-050 | Reportes PDF | US-10 / RF-13 | T-044, T-049 | PDF de 10 000 movimientos en ≤ 10 s | Reporte generado y tiempo medido ≤ 10 s con 10 000 filas | Pendiente |
| T-051 | Auditoría inmutable | US-12 / RF-14 | T-040 | Pruebas de registro, filtros y prohibición de edición | `php artisan test --filter=Audit` en verde y `UPDATE`/`DELETE` rechazados | Pendiente |

**Cierre de sprint:** cierre idempotente, reporte dentro del tiempo y auditoría sin edición posible.

---

## 12. `S-09` — Calidad, carga y accesibilidad

**Objetivo:** medir el sistema completo y cerrar brechas de seguridad, rendimiento y usabilidad.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-060 | Suite de pruebas y cobertura | RNF-11 | T-040 a T-052 | Cobertura ≥ 70% del dominio y CI en verde | `php artisan test --coverage --min=70` en verde | Pendiente |
| T-061 | Pruebas de carga y concurrencia | RNF-01, RNF-02, RNF-15 | T-044, T-047 | 500 escaneos, 50 concurrentes y p95 ≤ 3 s | Reporte de k6 con 500 escaneos, 50 VU y p95 ≤ 3 s | Pendiente |
| T-062 | Revisión de seguridad | RNF-06 | T-040 a T-052 | OWASP, CSRF, autorización, rate limit y secretos | Checklist OWASP sin hallazgos críticos y pruebas de acceso denegado en verde | Pendiente |
| T-063 | Auditoría de accesibilidad | RNF-09 | T-020 a T-027 | WCAG 2.1 AA sin fallos críticos | `npx axe` sin fallos críticos y revisión manual registrada | Pendiente |
| T-064 | Observabilidad | RNF-10 | T-040 a T-052 | Logs, alertas y retención de 90 días | Log estructurado, alerta de prueba disparada y retención configurada | Pendiente |
| T-065 | Simulacro de respaldo y restauración | RNF-08 | T-034, T-035 | Acta con RPO y RTO medidos | Restauración completa con RPO y RTO medidos en el acta | Pendiente |
| T-066 | Prueba de usabilidad con usuarios | RNF-04, SM-06 | T-020 a T-027 | 5/5 vigilantes y SUS ≥ 75 | 5 sesiones registradas y SUS ≥ 75 | Pendiente |

**Cierre de sprint:** todas las métricas del plan están medidas y ninguna queda fuera de umbral.

---

## 13. `S-10` — Despliegue y entrega

**Objetivo:** poner el sistema en operación y entregar la documentación de aceptación.

| ID | Tarea | US/RF | Depende | Evidencia | Verificación | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| T-070 | Docker Compose, Caddy y TLS en producción | RNF-03, RNF-05 | T-035 | Servicio por HTTPS y health checks | `docker compose up` levanta el servicio por HTTPS y los health checks responden | Pendiente |
| T-071 | Pipeline de CI/CD | RNF-11 | T-002, T-060 | Build, pruebas, Lighthouse y despliegue controlado | Workflow de GitHub Actions en verde y despliegue solo desde `main` o etiqueta | Pendiente |
| T-072 | Manuales y capacitación | SM-06 | T-066 | Manual de operación y sesión de 15 minutos | Manual publicado y sesión de 15 minutos realizada con asistencia | Pendiente |
| T-073 | Aceptación G4 y acta de entrega | Todas | T-070 a T-072 | Acta firmada y sistema operando | Acta firmada y sistema operando en producción | Pendiente |

**Cierre de sprint:** sistema en producción, monitoreado, documentado y aceptado.

---

## 14. Trazabilidad historia → tarea

| US | Tareas principales | Tareas de interfaz |
| --- | --- | --- |
| US-01 | T-040 | T-021, T-022 |
| US-02 | T-044, T-052 | T-023 |
| US-03 | T-044 | T-023 |
| US-04 | T-045 | T-023 |
| US-05 | T-042 | T-023 |
| US-06 | T-046 | T-023 |
| US-07 | T-047 | T-024 |
| US-08 | T-048 | T-024 |
| US-09 | T-048 | T-024 |
| US-10 | T-050 | T-024 |
| US-11 | T-041 | T-024 |
| US-12 | T-051 | T-024 |
| US-13 | T-042 | T-024 |
| US-14 | T-043 | T-024 |
| US-15 | T-049 | T-024 |
| US-16 | T-040 | T-021, T-022 |
| US-17 | T-016 | T-020, T-023, T-024 |

**Tareas transversales:** T-001 a T-008 (control y baseline), T-010 a T-018 (frontend), T-030 a T-037 (MySQL), T-060 a T-066 (calidad).

---

## 15. Registro de aprobación de sprint

Resumen de estado. El registro detallado con pruebas, cobertura y evidencia es la fuente de verdad en [`07-quality.md`](./07-quality.md) §9. Este resumen se actualiza después de la puerta, nunca antes.

| Sprint | Gate | Pruebas | Cobertura | UI | Evidencia | Resultado | Fecha |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `S-00` | `SG-00` | Pendiente | No aplica | No aplica | — | Pendiente | — |
| `S-01` | `SG-01` | Pendiente | Pendiente | Pendiente | — | Pendiente | — |
| `S-02` | `SG-02` | Pendiente | Pendiente | Pendiente | — | Pendiente | — |
| `S-03` | `SG-03` | Pendiente | Pendiente | Pendiente | — | Pendiente | — |
| `S-04` | `SG-04` | Pendiente | Pendiente | No aplica | — | Pendiente | — |
| `S-05` | `SG-05` | Pendiente | Pendiente | No aplica | — | Pendiente | — |
| `S-06` | `SG-06` | Pendiente | Pendiente | No aplica | — | Pendiente | — |
| `S-07` | `SG-07` | Pendiente | Pendiente | No aplica | — | Pendiente | — |
| `S-08` | `SG-08` | Pendiente | Pendiente | No aplica | — | Pendiente | — |
| `S-09` | `SG-09` | Pendiente | Pendiente | Pendiente | — | Pendiente | — |
| `S-10` | `SG-10` | Pendiente | Pendiente | No aplica | — | Pendiente | — |

**Resultados válidos:** `SG aprobado`, `SG aprobado con RV`, `SG bloqueado`, `SG en revisión UI`. El detalle de cada resultado está en [`07-quality.md`](./07-quality.md) §3.

---

## 16. Decisiones que bloquean tareas

| ID | Pregunta | Tareas afectadas | Documento |
| --- | --- | --- | --- |
| `DT-03` | ¿Las tablas `sessions`, `cache` y `jobs` van en el esquema manual? | T-030 | [`06-database.md`](./06-database.md) |
| `DT-04` | ¿Las pruebas usan MySQL desechable o SQLite? | T-030, T-060 | [`06-database.md`](./06-database.md) |
| `DT-05` | ¿Se usa `utf8mb4_0900_ai_ci`? | T-030, T-031 | [`06-database.md`](./06-database.md) |
| `DT-06` | ¿Cómo se cifra el respaldo? | T-034 | [`06-database.md`](./06-database.md) |
| `DT-07` | ¿Cómo se entrega la contraseña inicial del Administrador? | T-032 | [`06-database.md`](./06-database.md) |
| `DT-08` | ¿Se mantiene el tema oscuro en v1? | T-016, T-020 a T-024 | [`05-frontend.md`](./05-frontend.md) |

`DT-09` quedó resuelta: el proveedor de CI es **GitHub Actions** (ver [`07-quality.md`](./07-quality.md) §5).

---

## 17. Siguiente paso

1. Aprobar este backlog v0.3.
2. Ejecutar `S-00` en orden: T-001, T-002, T-006, T-007, T-008, T-003 y T-004. `T-005` ya está cerrada con la constitución v1.2.
3. `T-003` queda en `En revisión UI` hasta que el usuario apruebe el protocolo `RV`.
4. Iniciar `S-01` con T-010 y T-011 cuando `SG-00` esté aprobado.
5. Conservar Driver.js como base de `US-17`; T-016 solo controla su carga y su peso.
