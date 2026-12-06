# Plan técnico — GERDIS

**Producto:** Gestión y Registro de Dispositivos del SENA
**Versión:** 0.2 (borrador)
**Estado:** En elaboración — Puerta G2
**Fecha:** 2026-11-01
**Documento rector:** `00-constitution.md` v1.2
**Especificación de referencia:** `01-spec.md` v3.1

**Propósito:** este documento responde **cómo** se construye GERDIS. La especificación (`01-spec.md`) responde **qué** se necesita y **por qué**. Las restricciones no negociables viven en `00-constitution.md`.

---

## 0. Control del documento

**Documentos relacionados:** [Constitución](./00-constitution.md) · [Especificación](./01-spec.md) · [Tareas](./03-task.md) · [Trazabilidad](./04-traceability.md) · [Frontend](./05-frontend.md) · [Base de datos](./06-database.md) · [Calidad](./07-quality.md) · [Anexo A](./anexos/A-equivalencia-requerimientos.md) · [Anexo B](./anexos/B-decisiones-de-alcance.md)

**Origen:** este borrador recoge el contenido técnico que estaba mezclado en `01-spec.md` v2.1 y lo separa para que la especificación quede libre de decisiones de implementación.

| Versión | Fecha | Cambio |
| --- | --- | --- |
| 0.1 | 2026-11-01 | Borrador inicial: restricciones, infraestructura, modelo físico, RNF técnicos y riesgos heredados de la spec v2.1 |
| 0.2 | 2026-11-01 | Frontend alineado a CSS propio (`05-frontend.md`), tours guiados con Driver.js (`ADR-013`), implementación manual de MySQL (`06-database.md`) y puertas de sprint (`07-quality.md`) |

---

## 1. Restricciones técnicas no negociables

Referencia: `00-constitution.md` §5.3 y §9.

| Componente | Decisión |
| --- | --- |
| PHP | Piso `^8.3`; runtime de despliegue `8.5` (Sail) |
| Laravel | `13.8` |
| MySQL | `8.4` |
| Frontend | Blade + CSS propio + JavaScript + Vite (Bootstrap solo como referencia de prototipo; ver [`05-frontend.md`](./05-frontend.md) y `ADR-012`) |
| Tours guiados | Driver.js cargado bajo demanda en las pantallas con ayuda (ver `ADR-013`) |
| Servidor web / proxy | Caddy (TLS automático) |
| Contenedores | Docker Compose sobre Ubuntu Server 24.04 |
| Control de versiones | Git |

Reglas de cumplimiento obligatorio:

1. No existe eliminación física de movimientos ni de auditoría, en ningún rol ni por consola.
2. El usuario de base de datos de la aplicación no tiene `DELETE` ni `UPDATE` sobre `movements`, `audit_logs`, `movement_corrections`, `anomaly_reviews`, `label_prints` ni `shift_closure_movements`.
3. La hora de los movimientos la genera el servidor en `UTC`.
4. El identificador de hardware es el serial, único y no reutilizable. Su corrección es una excepción auditada del Administrador y obliga a regenerar la etiqueta.
5. El código de barras se genera en formato **Code128** con el patrón `GD-<serial>`.
6. Los datos de MySQL viven en un volumen persistente del host.
7. El puerto de MySQL no se expone a Internet; solo es accesible desde la red interna de Docker.
8. Toda comunicación externa usa HTTPS.
9. El despliegue se reproduce con `docker compose` y variables de entorno documentadas.
10. Los respaldos se ejecutan al menos cada 24 horas y se prueba una restauración antes de G4.

---

## 2. Infraestructura y supuestos técnicos

| Elemento | Decisión / supuesto |
| --- | --- |
| Servidor | VPS Ubuntu Server 24.04 con Docker y Docker Compose |
| Dominio y TLS | Dominio institucional con certificado automático de Caddy |
| Red del punto de operación | 10–25 Mbps |
| Sincronización horaria | Servidor con NTP; base de datos en `UTC` |
| Navegadores | Chrome, Edge y Brave en sus dos últimas versiones |
| Escáneres | USB o inalámbricos, 1D/2D, configurados en modo teclado |
| Impresión | Impresora térmica o etiquetas preimpresas |
| Evidencia fotográfica | Almacenamiento privado en `storage/app/private/evidencias`; nunca en `public/` |
| Acceso a evidencia | URL firmada temporal de 5 minutos |
| Respaldo | Copia cifrada diaria; restauración probada antes de G4 y luego mensual |

---

## 3. Modelo de datos físico

El modelo conceptual vive en `01-spec.md` §9. Aquí se definen tablas, campos, tipos, claves, índices y permisos.

### 3.1 `users`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `name` | VARCHAR(120) | Obligatorio |
| `email` | VARCHAR(150) | Único |
| `password_hash` | VARCHAR(255) | Argon2id o Bcrypt |
| `role` | ENUM | `ADMINISTRADOR`, `VIGILANTE` |
| `active` | BOOLEAN | Default `true` |
| `must_change_password` | BOOLEAN | `true` al crear |
| `last_login_at` | TIMESTAMP NULL | UTC |
| `created_at`, `updated_at` | TIMESTAMP | UTC |

### 3.2 `apprentices`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `document` | VARCHAR(20) | Único |
| `first_name`, `last_name` | VARCHAR(80) | Obligatorios |
| `ficha` | VARCHAR(20) NULL | Opcional |
| `program` | VARCHAR(120) NULL | Opcional |
| `phone` | VARCHAR(20) NULL | Opcional |
| `email` | VARCHAR(150) NULL | Opcional |
| `active` | BOOLEAN | Default `true` |
| `created_at`, `updated_at` | TIMESTAMP | UTC |

### 3.3 `devices`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `serial` | VARCHAR(80) | Único, no reutilizable |
| `barcode` | VARCHAR(100) | Único, `GD-<serial>` |
| `brand` | VARCHAR(60) | Obligatorio |
| `model` | VARCHAR(60) NULL | Opcional |
| `color` | VARCHAR(40) | Obligatorio |
| `owner_apprentice_id` | BIGINT NULL | FK `apprentices` |
| `active` | BOOLEAN | Default `true` |
| `created_at`, `updated_at` | TIMESTAMP | UTC |

### 3.4 `movements`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `device_id` | BIGINT | FK `devices` |
| `device_serial` | VARCHAR(80) | Copia histórica |
| `device_brand` | VARCHAR(60) | Copia histórica |
| `device_model` | VARCHAR(60) NULL | Copia histórica |
| `device_color` | VARCHAR(40) | Copia histórica |
| `apprentice_id` | BIGINT | FK `apprentices` |
| `apprentice_document` | VARCHAR(20) | Copia histórica |
| `apprentice_name` | VARCHAR(160) | Copia histórica |
| `guard_id` | BIGINT | FK `users` |
| `type` | ENUM | `ENTRADA`, `SALIDA` |
| `occurred_at` | DATETIME | UTC, generado por el servidor |
| `gate` | VARCHAR(30) | Portería |
| `photo_path` | VARCHAR(255) NULL | Ruta privada |
| `anomaly_flag` | ENUM | `NINGUNA`, `ANOMALIA_SIN_SALIDA`, `SALIDA_CON_ENTRADAS_PENDIENTES` |
| `observations` | TEXT NULL | Observaciones |
| `closes_movement_id` | BIGINT NULL | FK `movements`, solo en `SALIDA` |
| `created_at` | TIMESTAMP | UTC; sin `updated_at` |

Los campos `device_*` y `apprentice_*` son una fotografía del dato al momento del movimiento. No cambian si se edita el equipo o el aprendiz maestros; la corrección se registra en `movement_corrections`.

### 3.5 `movement_corrections`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `movement_id` | BIGINT | FK `movements` |
| `user_id` | BIGINT | FK `users` |
| `field` | VARCHAR(50) | Campo corregido |
| `old_value` | TEXT NULL | Valor anterior |
| `new_value` | TEXT NULL | Valor nuevo |
| `reason` | VARCHAR(500) | Mínimo 10 caracteres |
| `created_at` | TIMESTAMP | UTC, append-only |

### 3.6 `anomaly_reviews`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `movement_id` | BIGINT | FK `movements` |
| `user_id` | BIGINT | FK `users` |
| `notes` | VARCHAR(500) NULL | Observación |
| `created_at` | TIMESTAMP | UTC, append-only |

Una anomalía está revisada cuando existe al menos una fila asociada. La revisión no borra ni modifica el movimiento.

### 3.7 `audit_logs`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `user_id` | BIGINT NULL | FK `users`; `null` para Sistema |
| `action` | VARCHAR(80) | Verbo de la acción |
| `entity` | VARCHAR(60) | Recurso afectado |
| `entity_id` | BIGINT NULL | Identificador afectado |
| `old_values` | JSON NULL | Valores anteriores |
| `new_values` | JSON NULL | Valores nuevos |
| `ip` | VARCHAR(45) | IPv4 o IPv6 |
| `user_agent` | VARCHAR(255) NULL | Navegador |
| `created_at` | TIMESTAMP | UTC, append-only |

### 3.8 `label_prints`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `device_id` | BIGINT | FK `devices` |
| `user_id` | BIGINT | FK `users` |
| `reason` | ENUM | `INICIAL`, `PERDIDA`, `DETERIORO`, `CAMBIO` |
| `created_at` | TIMESTAMP | UTC |

### 3.9 `shift_closures`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `id` | BIGINT | PK |
| `business_date` | DATE | Única por fecha |
| `closed_at` | DATETIME | UTC |
| `closed_by` | BIGINT NULL | FK `users`; `null` si es el Sistema |
| `pending_count` | INT | Estancias abiertas al cierre |
| `notes` | TEXT NULL | Observaciones |
| `created_at` | TIMESTAMP | UTC |

### 3.10 `shift_closure_movements`

| Campo | Tipo | Regla |
| --- | --- | --- |
| `shift_closure_id` | BIGINT | FK `shift_closures`, PK compuesta |
| `movement_id` | BIGINT | FK `movements`, PK compuesta |
| `created_at` | TIMESTAMP | UTC, append-only |

### 3.11 Relaciones

- `users` 1:N `movements` (vigilante que registra).
- `apprentices` 1:N `movements`.
- `devices` 1:N `movements`.
- `movements` 1:N `movement_corrections` y 1:N `anomaly_reviews`.
- `movements` 1:0..1 `movements` mediante `closes_movement_id`.
- `devices` 1:N `label_prints`.
- `shift_closures` N:M `movements` mediante `shift_closure_movements`.
- `audit_logs` referencia cualquier entidad por `entity` + `entity_id`.

### 3.12 Restricciones e índices

Restricciones únicas:

- `users.email`
- `apprentices.document`
- `devices.serial`
- `devices.barcode`
- `shift_closures.business_date`

Índices recomendados:

- `movements(occurred_at)`
- `movements(device_id, occurred_at)`
- `movements(apprentice_document)`
- `movements(type, occurred_at)`
- `movements(anomaly_flag)`
- `movement_corrections(movement_id)`
- `anomaly_reviews(movement_id)`
- `audit_logs(created_at)`
- `audit_logs(entity, entity_id)`
- `label_prints(device_id, created_at)`
- `shift_closure_movements(shift_closure_id)`

### 3.13 Permisos de base de datos

| Tabla | SELECT | INSERT | UPDATE | DELETE |
| --- | :---: | :---: | :---: | :---: |
| `users` | ✅ | ✅ | ✅ | ❌ |
| `apprentices` | ✅ | ✅ | ✅ | ❌ |
| `devices` | ✅ | ✅ | ✅ | ❌ |
| `movements` | ✅ | ✅ | ❌ | ❌ |
| `movement_corrections` | ✅ | ✅ | ❌ | ❌ |
| `anomaly_reviews` | ✅ | ✅ | ❌ | ❌ |
| `audit_logs` | ✅ | ✅ | ❌ | ❌ |
| `label_prints` | ✅ | ✅ | ❌ | ❌ |
| `shift_closures` | ✅ | ✅ | ✅ | ❌ |
| `shift_closure_movements` | ✅ | ✅ | ❌ | ❌ |

La implementación manual del esquema y los respaldos usan un usuario privilegiado distinto al de la aplicación.

### 3.14 Implementación del esquema y datos iniciales

El esquema de dominio se implementa **manualmente** con scripts versionados en `database/manual/` (ver [`06-database.md`](./06-database.md)). Las migraciones de Laravel no son la fuente de verdad del esquema de dominio; se reservan para tablas de infraestructura si así se decide en `T-030`.

Orden de scripts:

1. `00-create-database.sql`
2. `01-schema.sql`
3. `02-reference-data.sql`
4. `03-app-users.sql`
5. `04-views.sql`
6. `05-checks.sql`
7. `backup/backup.ps1` y `backup/restore.ps1`

Datos iniciales:

- Un Administrador activo con cambio de contraseña obligatorio.
- Porterías `Portería 1` y `Portería 2` configurables.
- Calendario operativo por defecto: lunes a sábado, 06:00–22:00, `America/Bogota`.

---

## 4. Implementación de los requisitos no funcionales

| RNF | Implementación | Verificación |
| --- | --- | --- |
| `RNF-01` Rendimiento | Índices, consultas parametrizadas, respuestas ligeras y confirmación optimista en portería | 500 escaneos simulados de extremo a extremo |
| `RNF-02` Concurrencia | Prueba de carga con k6 o JMeter desde dos porterías | 50 peticiones simultáneas sin degradación > 20% |
| `RNF-03` Disponibilidad | Caddy, VPS con monitoreo externo cada 60 s y alertas | Monitoreo mensual 06:00–22:00 |
| `RNF-04` Usabilidad | UI de un solo campo, atajos de teclado y prueba guiada | 5/5 vigilantes tras 15 min; SUS ≥ 75 |
| `RNF-05` Continuidad | Health checks, respaldos y procedimiento manual institucional | Simulacro de caída y restauración |
| `RNF-06` Seguridad | Argon2id/Bcrypt, CSRF, consultas parametrizadas, HTTPS, rate limiting y sesión de 30 min | Revisión de código y pruebas de seguridad |
| `RNF-07` Retención | Grants sin `DELETE`/`UPDATE` en tablas históricas; solo `INSERT` | Revisión de grants y prueba de borrado |
| `RNF-08` Respaldo | Copia cifrada diaria, retención definida y restauración mensual | Simulacro documentado con RPO/RTO |
| `RNF-09` Accesibilidad | Revisión con axe y prueba manual de teclado y contraste | Auditoría WCAG 2.1 AA |
| `RNF-10` Observabilidad | Logs estructurados, retención de 90 días y alertas por 5xx > 1%, disco > 80% y caída | Revisión de monitoreo |
| `RNF-11` Mantenibilidad | Pint, análisis estático, CI obligatorio y cobertura ≥ 70% del dominio | Pipeline de CI |
| `RNF-12` Privacidad | Evidencia privada, URL firmada de 5 min, minimización y sin PII en logs | Revisión de datos y configuración |
| `RNF-13` Compatibilidad | Matriz de pruebas en Chrome, Edge y Brave; 1366×768 y 768×1024 | Matriz de pruebas |
| `RNF-14` Zona horaria | Base de datos en `UTC`; conversión a `America/Bogota` en interfaz, reportes y etiquetas | Pruebas de fecha y hora |
| `RNF-15` Escalabilidad | Prueba al 200% de la carga de v1 | Medición de degradación |

---

## 5. Riesgos técnicos y operativos

| ID | Riesgo | Mitigación |
| --- | --- | --- |
| `R-01` | Dependencia de Internet y del VPS | Monitoreo, respaldo y contingencia manual |
| `R-02` | Escáneres heterogéneos | Pruebas 1D/2D y guía de configuración |
| `R-03` | Falta de impresora térmica | Etiquetas preimpresas y reimpresión diferida |
| `R-04` | Resistencia al cambio en portería | Capacitación de 15 min y UI de un solo campo |
| `R-05` | Tratamiento indebido de datos personales | `RNF-12`, acceso mínimo y evidencia privada |

---

## 6. Verificación y métricas

| Métrica | Método |
| --- | --- |
| `SM-01` Tiempo de registro | 500 escaneos simulados de extremo a extremo |
| `SM-02` Integridad histórica | Revisión de la base de datos y de las correcciones |
| `SM-03` Disponibilidad | Monitoreo externo cada minuto |
| `SM-04` Salidas pendientes | Comparación entre equipos dentro y dashboard |
| `SM-05` Calidad del registro | Reporte mensual de anomalías |
| `SM-06` Adopción operativa | Prueba de usabilidad guiada |
| `SM-07` Reportes | Medición en producción con 10 000 movimientos |

---

## 7. Trazabilidad del traslado desde la spec v2.1

| Contenido de `01-spec.md` v2.1 | Ubicación en este plan |
| --- | --- |
| §2.3 Supuestos 6, 8 y 10 | §2 Infraestructura y supuestos técnicos |
| §3 Códigos `403` y `user_id = null` | §3.13 Permisos y §4 Seguridad |
| §7 Reglas con detalle de BD | §1 Restricciones y §3.13 Permisos |
| §8 RNF con herramientas y algoritmos | §4 Implementación de RNF |
| §9 Modelo de dominio con tipos y claves | §3 Modelo de datos físico |
| §10–11 Nombres de tablas en estados y flujos | §3 Modelo físico; la spec conserva el comportamiento |
| §12 Riesgos técnicos | §5 Riesgos técnicos y operativos |
| §1 Métodos de verificación de métricas | §6 Verificación y métricas |

---

## 8. Pendientes para G2

- Diagrama de arquitectura y de despliegue.
- Plan de sprints, estimación y presupuesto.
- Pipeline de CI/CD y estrategia de ramas.
- Plan de implementación manual de MySQL (`database/manual/`): scripts, orden, permisos, respaldo y evidencia. Detalle en [`06-database.md`](./06-database.md).
- Enmienda constitucional v1.2 para retirar Bootstrap del frontend final (`ADR-012`). Reglas en [`05-frontend.md`](./05-frontend.md).
- Puertas de sprint, pruebas y CI: [`07-quality.md`](./07-quality.md).
- Procedimiento detallado de respaldo y restauración.
- Modelo de amenazas y pruebas de seguridad.
- Plan de pruebas de carga y capacidad.
- Manual de operación y capacitación.
- Validación del modelo de datos con el SENA.
