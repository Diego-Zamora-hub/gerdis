# Diccionario de datos — GERDIS

**Base de datos:** `gerdis`
**Motor:** MySQL 8.4
**Charset:** `utf8mb4`
**Collation:** `utf8mb4_0900_ai_ci`
**Zona horaria:** UTC (`+00:00`) en la sesión
**Fuente:** `database/manual/01-schema.sql`, `04-views.sql` y `06-laravel-infrastructure.sql`

Este documento describe las 22 tablas base, sus columnas, claves, restricciones,
índices y relaciones, además de las 10 vistas de consulta.

Convenciones:

- **Nulo:** `No` = `NOT NULL`; `Sí` = acepta `NULL`.
- **Default:** `—` significa que no hay valor por defecto.
- Las marcas de tiempo se almacenan en UTC. `America/Bogota` se aplica solo al
  derivar la fecha de negocio en las vistas.
- `RESTRICT` en `DELETE` impide borrar un padre con hijos; en `UPDATE` impide
  cambiar la clave referenciada.
- Las tablas históricas tienen triggers de inmutabilidad además de los
  privilegios de `gerdis_app`.

---

## 1. Resumen de tablas

| # | Tabla | Tipo | Filas iniciales | Propósito |
| --- | --- | --- | ---: | --- |
| 1 | `users` | Dominio | 1 | Administradores y vigilantes. |
| 2 | `apprentices` | Dominio | 0 | Aprendices que ingresan equipos. |
| 3 | `devices` | Dominio | 0 | Catálogo de equipos. |
| 4 | `gates` | Configuración | 2 | Porterías. |
| 5 | `operating_calendar` | Configuración | 7 | Jornada semanal. |
| 6 | `non_operating_days` | Configuración | 0 | Festivos y cierres. |
| 7 | `movements` | Histórica | 0 | Entradas y salidas inmutables. |
| 8 | `movement_corrections` | Histórica | 0 | Correcciones auditadas. |
| 9 | `anomaly_reviews` | Histórica | 0 | Revisiones de anomalías. |
| 10 | `audit_logs` | Histórica | 0 | Bitácora de auditoría. |
| 11 | `label_prints` | Histórica | 0 | Impresiones de etiquetas. |
| 12 | `shift_closures` | Histórica | 0 | Cierres de jornada. |
| 13 | `shift_closure_movements` | Histórica | 0 | Pendientes incluidos en un cierre. |
| 14 | `pending_stay_reviews` | Histórica | 0 | Revisión de pendientes. |
| 15 | `sessions` | Infraestructura | 0 | Sesiones Laravel. |
| 16 | `cache` | Infraestructura | 0 | Caché Laravel. |
| 17 | `cache_locks` | Infraestructura | 0 | Bloqueos de caché. |
| 18 | `jobs` | Infraestructura | 0 | Cola de trabajos. |
| 19 | `job_batches` | Infraestructura | 0 | Lotes de trabajos. |
| 20 | `failed_jobs` | Infraestructura | 0 | Trabajos fallidos. |
| 21 | `password_reset_tokens` | Infraestructura | 0 | Tokens de Laravel. |
| 22 | `migrations` | Infraestructura | 3 | Control de migraciones. |

---

## 2. Tablas de dominio y soporte

### 2.1 `users`

**Propósito:** cuentas de acceso. Un usuario nunca se elimina; se desactiva con
`active = FALSE` para conservar la trazabilidad de los movimientos y la
auditoría.

**Clave primaria:** `id`
**Única:** `email`
**Índices:** `idx_users_role_active (role, active)`, `idx_users_active (active)`
**Triggers:** `trg_users_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `name` | VARCHAR(120) | No | — | Nombre visible. `CHECK` no vacío. |
| `email` | VARCHAR(150) | No | — | Correo de ingreso. Único. `CHECK` de formato básico. |
| `password_hash` | VARCHAR(255) | No | — | Bcrypt o Argon2id. Nunca se expone en vistas. |
| `role` | ENUM | No | — | `ADMINISTRADOR` o `VIGILANTE`. |
| `active` | BOOLEAN | No | `TRUE` | `FALSE` desactiva el acceso sin borrar historia. |
| `must_change_password` | BOOLEAN | No | `TRUE` | Obliga cambio en el primer ingreso. |
| `failed_login_attempts` | TINYINT UNSIGNED | No | `0` | Intentos fallidos consecutivos. `CHECK >= 0`. |
| `locked_until` | DATETIME | Sí | `NULL` | Fin del bloqueo temporal por intentos fallidos. |
| `last_login_at` | TIMESTAMP | Sí | `NULL` | Último ingreso exitoso, en UTC. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |
| `updated_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Actualización automática, UTC. |

---

### 2.2 `apprentices`

**Propósito:** catálogo de aprendices. El documento es la clave natural y no se
reutiliza. Se desactiva en lugar de eliminar.

**Clave primaria:** `id`
**Única:** `document`
**Índices:** `idx_apprentices_name (last_name, first_name)`,
`idx_apprentices_ficha`, `idx_apprentices_program`, `idx_apprentices_active`
**Triggers:** `trg_apprentices_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `document` | VARCHAR(20) | No | — | Documento único. `CHECK` no vacío. |
| `first_name` | VARCHAR(80) | No | — | Nombres. `CHECK` no vacío. |
| `last_name` | VARCHAR(80) | No | — | Apellidos. `CHECK` no vacío. |
| `ficha` | VARCHAR(20) | Sí | `NULL` | Ficha de formación. |
| `program` | VARCHAR(120) | Sí | `NULL` | Programa de formación. |
| `phone` | VARCHAR(20) | Sí | `NULL` | Teléfono de contacto. |
| `email` | VARCHAR(150) | Sí | `NULL` | Correo de contacto. |
| `active` | BOOLEAN | No | `TRUE` | Un aprendiz inactivo no puede registrar ENTRADA. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |
| `updated_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Actualización automática, UTC. |

---

### 2.3 `devices`

**Propósito:** catálogo de equipos. El serial es único y no reutilizable; el
código de barras siempre es `GD-<serial>`.

**Clave primaria:** `id`
**Únicas:** `serial`, `barcode`
**Índices:** `idx_devices_active`, `idx_devices_brand`,
`idx_devices_owner (owner_apprentice_id)`
**FK:** `owner_apprentice_id → apprentices.id` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
**Triggers:** `trg_devices_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `serial` | VARCHAR(80) | No | — | Serial único. `CHECK` no vacío. |
| `barcode` | VARCHAR(100) | No | — | Único. `CHECK barcode = CONCAT('GD-', serial)`. |
| `brand` | VARCHAR(60) | No | — | Marca. `CHECK` no vacío. |
| `model` | VARCHAR(60) | Sí | `NULL` | Modelo. |
| `color` | VARCHAR(40) | No | — | Color. `CHECK` no vacío. |
| `owner_apprentice_id` | BIGINT UNSIGNED | Sí | `NULL` | Propietario actual. FK a `apprentices`. |
| `active` | BOOLEAN | No | `TRUE` | Un equipo inactivo no puede registrar ENTRADA. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |
| `updated_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Actualización automática, UTC. |

---

### 2.4 `gates`

**Propósito:** porterías configurables. Es una extensión de configuración para
evitar texto libre. El movimiento conserva además el nombre en
`movements.gate`.

**Clave primaria:** `id`
**Única:** `name`
**Índice:** `idx_gates_active_order (active, sort_order)`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `name` | VARCHAR(30) | No | — | Nombre único. `CHECK` no vacío. |
| `description` | VARCHAR(255) | Sí | `NULL` | Descripción operativa. |
| `active` | BOOLEAN | No | `TRUE` | Solo las activas aceptan movimientos. |
| `sort_order` | SMALLINT UNSIGNED | No | `0` | Orden de presentación. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |
| `updated_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Actualización automática, UTC. |

---

### 2.5 `operating_calendar`

**Propósito:** jornada semanal configurable. Por defecto lunes a sábado de
06:00 a 22:00 en `America/Bogota`; domingo no operativo.

**Clave primaria:** `id`
**Única:** `weekday`
**`CHECK`:** `weekday BETWEEN 1 AND 7`; si `is_operating = TRUE`, exige horas y
`opens_at < closes_at`.

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `weekday` | TINYINT UNSIGNED | No | — | 1 = lunes … 7 = domingo (ISO-8601). |
| `is_operating` | BOOLEAN | No | `TRUE` | Indica si el día es operativo. |
| `opens_at` | TIME | Sí | `NULL` | Hora de apertura. |
| `closes_at` | TIME | Sí | `NULL` | Hora de cierre. |
| `timezone` | VARCHAR(64) | No | `America/Bogota` | Zona de referencia de la jornada. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |
| `updated_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Actualización automática, UTC. |

---

### 2.6 `non_operating_days`

**Propósito:** festivos y cierres institucionales. No generan cierre automático
de jornada; solo informan la operación.

**Clave primaria:** `id`
**Única:** `calendar_date`
**FK:** `created_by → users.id` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `calendar_date` | DATE | No | — | Fecha no operativa. Única. |
| `reason` | VARCHAR(255) | Sí | `NULL` | Motivo del cierre. |
| `created_by` | BIGINT UNSIGNED | Sí | `NULL` | Usuario que registró el día. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |

---

### 2.7 `movements`

**Propósito:** registro append-only de ENTRADA y SALIDA. Es la tabla central del
sistema. Los campos `device_*` y `apprentice_*` son una fotografía histórica y
no cambian si se edita el equipo o el aprendiz.

**Clave primaria:** `id`
**Única:** `closes_movement_id` (una ENTRADA solo puede ser cerrada por una SALIDA)
**Índices:** `idx_movements_occurred_at`, `idx_movements_device_occurred (device_id, occurred_at)`,
`idx_movements_apprentice_document`, `idx_movements_apprentice_id (apprentice_id, occurred_at)`,
`idx_movements_type_occurred (type, occurred_at)`, `idx_movements_anomaly_flag`,
`idx_movements_guard (guard_id, occurred_at)`, `idx_movements_gate (gate_id, occurred_at)`

**FK:**

- `device_id → devices.id` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `apprentice_id → apprentices.id` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `guard_id → users.id` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `gate_id → gates.id` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
- `closes_movement_id → movements.id` (`ON UPDATE RESTRICT`, `ON DELETE RESTRICT`)

**Triggers:** `trg_movements_before_insert`, `trg_movements_no_update`,
`trg_movements_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `device_id` | BIGINT UNSIGNED | No | — | Equipo. FK. |
| `device_serial` | VARCHAR(80) | No | — | Copia histórica del serial. |
| `device_brand` | VARCHAR(60) | No | — | Copia histórica de la marca. |
| `device_model` | VARCHAR(60) | Sí | `NULL` | Copia histórica del modelo. |
| `device_color` | VARCHAR(40) | No | — | Copia histórica del color. |
| `apprentice_id` | BIGINT UNSIGNED | No | — | Aprendiz. FK. |
| `apprentice_document` | VARCHAR(20) | No | — | Copia histórica del documento. |
| `apprentice_name` | VARCHAR(160) | No | — | Copia histórica del nombre completo. |
| `guard_id` | BIGINT UNSIGNED | No | — | Vigilante que registra. FK a `users`. |
| `type` | ENUM | No | — | `ENTRADA` o `SALIDA`. |
| `occurred_at` | DATETIME | No | `CURRENT_TIMESTAMP` | Hora oficial UTC; el trigger la sobrescribe. |
| `gate_id` | BIGINT UNSIGNED | Sí | `NULL` | Portería. FK a `gates`. |
| `gate` | VARCHAR(30) | No | — | Copia histórica del nombre de la portería. |
| `photo_path` | VARCHAR(255) | Sí | `NULL` | Ruta privada. `CHECK` prohíbe `public/%`. |
| `anomaly_flag` | ENUM | No | `NINGUNA` | `NINGUNA`, `ANOMALIA_SIN_SALIDA` o `SALIDA_CON_ENTRADAS_PENDIENTES`. |
| `observations` | TEXT | Sí | `NULL` | Obligatoria si `ANOMALIA_SIN_SALIDA`. |
| `closes_movement_id` | BIGINT UNSIGNED | Sí | `NULL` | ENTRADA que cierra esta SALIDA. Único. FK autorreferente. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |

**Reglas `CHECK`:**

- Una SALIDA debe tener `closes_movement_id`; una ENTRADA no.
- `ANOMALIA_SIN_SALIDA` solo en ENTRADA;
  `SALIDA_CON_ENTRADAS_PENDIENTES` solo en SALIDA.
- `ANOMALIA_SIN_SALIDA` exige `observations`.
- `photo_path` no puede empezar por `public/`.
- `gate` no puede estar vacío.

**Reglas del trigger de inserción:**

- Fija `occurred_at` y `created_at` en UTC.
- Valida equipo, aprendiz y portería activos.
- Copia los datos históricos.
- Valida que la SALIDA cierre una ENTRADA del mismo equipo, no cerrada y
  anterior o igual en el tiempo.

---

### 2.8 `movement_corrections`

**Propósito:** auditoría de correcciones. No modifica `movements`; cada fila
conserva campo, valor anterior, valor nuevo y motivo.

**Clave primaria:** `id`
**Índices:** `idx_movement_corrections_movement (movement_id, created_at)`,
`idx_movement_corrections_user (user_id, created_at)`
**FK:** `movement_id → movements.id`, `user_id → users.id`
(`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
**Triggers:** `trg_movement_corrections_no_update`,
`trg_movement_corrections_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `movement_id` | BIGINT UNSIGNED | No | — | Movimiento corregido. FK. |
| `user_id` | BIGINT UNSIGNED | No | — | Usuario que corrige. FK. |
| `field` | VARCHAR(50) | No | — | Campo corregido. `CHECK` no vacío. |
| `old_value` | TEXT | Sí | `NULL` | Valor anterior. |
| `new_value` | TEXT | Sí | `NULL` | Valor nuevo. |
| `reason` | VARCHAR(500) | No | — | Motivo. `CHECK` mínimo 10 caracteres. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |

---

### 2.9 `anomaly_reviews`

**Propósito:** marca una anomalía como revisada. Una anomalía está revisada
cuando existe al menos una fila asociada. No modifica el movimiento original.

**Clave primaria:** `id`
**Índices:** `idx_anomaly_reviews_movement (movement_id, created_at)`,
`idx_anomaly_reviews_user (user_id, created_at)`
**FK:** `movement_id → movements.id`, `user_id → users.id`
(`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
**Triggers:** `trg_anomaly_reviews_no_update`, `trg_anomaly_reviews_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `movement_id` | BIGINT UNSIGNED | No | — | Movimiento con anomalía. FK. |
| `user_id` | BIGINT UNSIGNED | No | — | Usuario que revisa. FK. |
| `notes` | VARCHAR(500) | Sí | `NULL` | Observación de la revisión. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |

---

### 2.10 `audit_logs`

**Propósito:** bitácora inmutable de acciones. No debe contener contraseñas ni
tokens.

**Clave primaria:** `id`
**Índices:** `idx_audit_logs_created_at`, `idx_audit_logs_entity (entity, entity_id)`,
`idx_audit_logs_user (user_id, created_at)`, `idx_audit_logs_action (action, created_at)`
**FK:** `user_id → users.id` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`);
`NULL` representa al Sistema.
**Triggers:** `trg_audit_logs_no_update`, `trg_audit_logs_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `user_id` | BIGINT UNSIGNED | Sí | `NULL` | Usuario o `NULL` para Sistema. |
| `action` | VARCHAR(80) | No | — | Verbo de la acción. `CHECK` no vacío. |
| `entity` | VARCHAR(60) | No | — | Entidad afectada. `CHECK` no vacío. |
| `entity_id` | BIGINT UNSIGNED | Sí | `NULL` | Identificador afectado. |
| `old_values` | JSON | Sí | `NULL` | Valores anteriores. |
| `new_values` | JSON | Sí | `NULL` | Valores nuevos. |
| `ip` | VARCHAR(45) | No | — | IPv4 o IPv6. |
| `user_agent` | VARCHAR(255) | Sí | `NULL` | Navegador o cliente. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |

---

### 2.11 `label_prints`

**Propósito:** historial de generación o reimpresión de etiquetas Code128
`GD-<serial>`.

**Clave primaria:** `id`
**Índices:** `idx_label_prints_device (device_id, created_at)`,
`idx_label_prints_user (user_id, created_at)`
**FK:** `device_id → devices.id`, `user_id → users.id`
(`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
**Triggers:** `trg_label_prints_no_update`, `trg_label_prints_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `device_id` | BIGINT UNSIGNED | No | — | Equipo etiquetado. FK. |
| `user_id` | BIGINT UNSIGNED | No | — | Usuario que imprime. FK. |
| `reason` | ENUM | No | — | `INICIAL`, `PERDIDA`, `DETERIORO` o `CAMBIO`. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |

---

### 2.12 `shift_closures`

**Propósito:** cierre de jornada. Es idempotente por `business_date`: solo puede
existir un cierre por fecha de negocio.

**Clave primaria:** `id`
**Única:** `business_date`
**Índice:** `idx_shift_closures_closed_by (closed_by)`
**FK:** `closed_by → users.id` (`ON UPDATE RESTRICT`, `ON DELETE RESTRICT`);
`NULL` representa cierre automático del Sistema.
**Triggers:** `trg_shift_closures_before_insert`, `trg_shift_closures_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `business_date` | DATE | No | — | Fecha de negocio. Única. |
| `closed_at` | DATETIME | No | `CURRENT_TIMESTAMP` | Hora oficial UTC; el trigger la sobrescribe. |
| `closed_by` | BIGINT UNSIGNED | Sí | `NULL` | Usuario o `NULL` si es automático. |
| `pending_count` | INT UNSIGNED | No | `0` | Estancias abiertas al cierre. `CHECK >= 0`. |
| `closure_type` | ENUM | No | `AUTOMATICO` | `AUTOMATICO` o `MANUAL`. |
| `reason` | VARCHAR(500) | Sí | `NULL` | Obligatorio en cierre manual (mínimo 10 caracteres). |
| `notes` | TEXT | Sí | `NULL` | Observaciones del cierre. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |
| `updated_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Actualización automática, UTC. |

**`CHECK` de cierre manual:**

- `AUTOMATICO`: `closed_by IS NULL`.
- `MANUAL`: `closed_by IS NOT NULL`, `reason IS NOT NULL` y longitud ≥ 10.

> `shift_closures` permite `UPDATE` para notas o correcciones controladas, pero
> no `DELETE`. Si se requiere inmutabilidad total, agregue un trigger
> `BEFORE UPDATE`.

---

### 2.13 `shift_closure_movements`

**Propósito:** relación N:M entre un cierre y las estancias que quedaron
abiertas. Es append-only.

**Clave primaria compuesta:** (`shift_closure_id`, `movement_id`)
**Índice:** `idx_shift_closure_movements_movement (movement_id)`
**FK:** `shift_closure_id → shift_closures.id`,
`movement_id → movements.id` (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
**Triggers:** `trg_shift_closure_movements_no_update`,
`trg_shift_closure_movements_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `shift_closure_id` | BIGINT UNSIGNED | No | — | Cierre. FK y PK compuesta. |
| `movement_id` | BIGINT UNSIGNED | No | — | ENTRADA pendiente. FK y PK compuesta. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |

---

### 2.14 `pending_stay_reviews`

**Propósito:** evidencia de revisión de una salida pendiente. No modifica el
movimiento ni el cierre. Es una extensión append-only.

**Clave primaria:** `id`
**Única:** (`shift_closure_id`, `movement_id`) — una revisión por pendiente y cierre.
**Índices:** `idx_pending_stay_reviews_movement (movement_id)`,
`idx_pending_stay_reviews_user (user_id, created_at)`
**FK:** `shift_closure_id → shift_closures.id`,
`movement_id → movements.id`, `user_id → users.id`
(`ON UPDATE CASCADE`, `ON DELETE RESTRICT`)
**Triggers:** `trg_pending_stay_reviews_no_update`,
`trg_pending_stay_reviews_no_delete`

| Columna | Tipo | Nulo | Default | Descripción / regla |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identificador. |
| `shift_closure_id` | BIGINT UNSIGNED | No | — | Cierre asociado. FK. |
| `movement_id` | BIGINT UNSIGNED | No | — | ENTRADA pendiente. FK. |
| `user_id` | BIGINT UNSIGNED | No | — | Usuario que revisa. FK. |
| `notes` | VARCHAR(500) | No | — | Observación. `CHECK` no vacío. |
| `created_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Alta, UTC. |

---

## 3. Tablas de infraestructura Laravel

Estas tablas no contienen datos de dominio. Se incluyen para que MySQL sea la
única fuente de persistencia cuando se usan `database` como driver de sesión,
caché o cola.

### 3.1 `sessions`

| Columna | Tipo | Nulo | Default | Descripción |
| --- | --- | :---: | --- | --- |
| `id` | VARCHAR(255) | No | — | PK de sesión. |
| `user_id` | BIGINT UNSIGNED | Sí | `NULL` | Usuario asociado (sin FK). |
| `ip_address` | VARCHAR(45) | Sí | `NULL` | IP del cliente. |
| `user_agent` | TEXT | Sí | `NULL` | Navegador. |
| `payload` | LONGTEXT | No | — | Datos serializados. |
| `last_activity` | INT | No | — | Marca Unix de actividad. |

Índices: `idx_sessions_user_id`, `idx_sessions_last_activity`.

### 3.2 `cache`

| Columna | Tipo | Nulo | Default | Descripción |
| --- | --- | :---: | --- | --- |
| `key` | VARCHAR(255) | No | — | PK de caché. |
| `value` | MEDIUMTEXT | No | — | Valor serializado. |
| `expiration` | BIGINT | No | — | Expiración Unix. |

Índice: `idx_cache_expiration`.

### 3.3 `cache_locks`

| Columna | Tipo | Nulo | Default | Descripción |
| --- | --- | :---: | --- | --- |
| `key` | VARCHAR(255) | No | — | PK del bloqueo. |
| `owner` | VARCHAR(255) | No | — | Propietario del bloqueo. |
| `expiration` | BIGINT | No | — | Expiración Unix. |

Índice: `idx_cache_locks_expiration`.

### 3.4 `jobs`

| Columna | Tipo | Nulo | Default | Descripción |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | PK. |
| `queue` | VARCHAR(255) | No | — | Cola. |
| `payload` | LONGTEXT | No | — | Trabajo serializado. |
| `attempts` | SMALLINT UNSIGNED | No | — | Intentos. |
| `reserved_at` | INT UNSIGNED | Sí | `NULL` | Reserva Unix. |
| `available_at` | INT UNSIGNED | No | — | Disponibilidad Unix. |
| `created_at` | INT UNSIGNED | No | — | Creación Unix. |

Índice: `idx_jobs_queue`.

### 3.5 `job_batches`

| Columna | Tipo | Nulo | Default | Descripción |
| --- | --- | :---: | --- | --- |
| `id` | VARCHAR(255) | No | — | PK del lote. |
| `name` | VARCHAR(255) | No | — | Nombre. |
| `total_jobs` | INT | No | — | Total de trabajos. |
| `pending_jobs` | INT | No | — | Pendientes. |
| `failed_jobs` | INT | No | — | Fallidos. |
| `failed_job_ids` | LONGTEXT | No | — | IDs fallidos. |
| `options` | MEDIUMTEXT | Sí | `NULL` | Opciones serializadas. |
| `cancelled_at` | INT | Sí | `NULL` | Cancelación Unix. |
| `created_at` | INT | No | — | Creación Unix. |
| `finished_at` | INT | Sí | `NULL` | Finalización Unix. |

### 3.6 `failed_jobs`

| Columna | Tipo | Nulo | Default | Descripción |
| --- | --- | :---: | --- | --- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | PK. |
| `uuid` | VARCHAR(255) | No | — | Único. |
| `connection` | VARCHAR(255) | No | — | Conexión. |
| `queue` | VARCHAR(255) | No | — | Cola. |
| `payload` | LONGTEXT | No | — | Trabajo. |
| `exception` | LONGTEXT | No | — | Excepción. |
| `failed_at` | TIMESTAMP | No | `CURRENT_TIMESTAMP` | Fecha del fallo. |

Índices: `uq_failed_jobs_uuid`,
`idx_failed_jobs_connection_queue_failed_at`.

### 3.7 `password_reset_tokens`

| Columna | Tipo | Nulo | Default | Descripción |
| --- | --- | :---: | --- | --- |
| `email` | VARCHAR(255) | No | — | PK. |
| `token` | VARCHAR(255) | No | — | Token. |
| `created_at` | TIMESTAMP | Sí | `NULL` | Creación. |

No se habilita recuperación por correo en v1 (ADR-011); se conserva por
compatibilidad con Laravel.

### 3.8 `migrations`

| Columna | Tipo | Nulo | Default | Descripción |
| --- | --- | :---: | --- | --- |
| `id` | INT UNSIGNED | No | AUTO_INCREMENT | PK. |
| `migration` | VARCHAR(255) | No | — | Nombre único de migración. |
| `batch` | INT | No | — | Lote. |

Se marcan como ejecutadas las tres migraciones base de Laravel para evitar que
`php artisan migrate` intente recrear `users`, `cache` y `jobs`.

---

## 4. Vistas

Todas son `SQL SECURITY INVOKER`: los permisos del usuario que consulta se
aplican a las tablas base.

| Vista | Propósito | Columnas principales |
| --- | --- | --- |
| `vw_open_stays` | Entradas sin SALIDA que las cierre. | `movement_id`, equipo, aprendiz, `entered_at`, `minutes_open`, `has_closure`, `last_closure_date`. |
| `vw_device_custody` | Estado de custodia por equipo. | `device_id`, `custody_state`, `open_stays`, `last_movement_type`, `unreviewed_anomalies`. |
| `vw_pending_stays` | Pendientes por cierre y su revisión. | `shift_closure_id`, `movement_id`, `status`, `review_count`, `resolved_by_exit`. |
| `vw_unreviewed_anomalies` | Anomalías sin revisión. | `movement_id`, `anomaly_flag`, `age_minutes`, `guard_name`. |
| `vw_daily_activity` | Resumen diario por fecha de negocio. | `business_date`, `total_movements`, `entries`, `exits`, `anomalies`. |
| `vw_movement_history` | Historial enriquecido. | `movement_id`, `business_date`, equipo, aprendiz, vigilante, conteos. |
| `vw_audit_trail` | Bitácora con nombre de usuario. | `id`, `created_at`, `user_name`, `action`, `entity`, `old_values`, `new_values`. |
| `vw_label_history` | Historial de etiquetas. | `id`, `created_at`, equipo, `user_name`, `reason`. |
| `vw_catalog_devices` | Catálogo con propietario. | Equipo, `owner_document`, `owner_name`. |
| `vw_catalog_apprentices` | Catálogo con nombre completo. | Documento, nombres, `full_name`, ficha, programa. |

Estados de `vw_device_custody.custody_state`:

- `FUERA`: el equipo no tiene estancia abierta.
- `DENTRO`: tiene una estancia abierta normal.
- `PENDIENTE_CIERRE`: su estancia abierta quedó en un cierre.
- `DENTRO_CON_ANOMALIA`: tiene más de una estancia abierta.

Estados de `vw_pending_stays.status`:

- `PENDIENTE`: sin salida y sin revisión.
- `RESUELTO`: ya tiene una SALIDA que cierra la ENTRADA.
- `REVISADO`: tiene al menos una fila en `pending_stay_reviews`.

---

## 5. Enumeraciones

| Tabla | Columna | Valores |
| --- | --- | --- |
| `users` | `role` | `ADMINISTRADOR`, `VIGILANTE` |
| `movements` | `type` | `ENTRADA`, `SALIDA` |
| `movements` | `anomaly_flag` | `NINGUNA`, `ANOMALIA_SIN_SALIDA`, `SALIDA_CON_ENTRADAS_PENDIENTES` |
| `label_prints` | `reason` | `INICIAL`, `PERDIDA`, `DETERIORO`, `CAMBIO` |
| `shift_closures` | `closure_type` | `AUTOMATICO`, `MANUAL` |

---

## 6. Relaciones

| Origen | Cardinalidad | Destino | Descripción |
| --- | --- | --- | --- |
| `apprentices.id` | 1:N | `devices.owner_apprentice_id` | Propietario actual del equipo. |
| `apprentices.id` | 1:N | `movements.apprentice_id` | Aprendiz del movimiento. |
| `devices.id` | 1:N | `movements.device_id` | Equipo del movimiento. |
| `devices.id` | 1:N | `label_prints.device_id` | Etiquetas impresas. |
| `users.id` | 1:N | `movements.guard_id` | Vigilante que registra. |
| `users.id` | 1:N | `movement_corrections.user_id` | Usuario que corrige. |
| `users.id` | 1:N | `anomaly_reviews.user_id` | Usuario que revisa. |
| `users.id` | 1:N | `audit_logs.user_id` | Usuario de la acción. |
| `users.id` | 1:N | `label_prints.user_id` | Usuario que imprime. |
| `users.id` | 1:N | `shift_closures.closed_by` | Usuario que cierra. |
| `users.id` | 1:N | `pending_stay_reviews.user_id` | Usuario que revisa. |
| `users.id` | 1:N | `non_operating_days.created_by` | Usuario que registra el día. |
| `gates.id` | 1:N | `movements.gate_id` | Portería del movimiento. |
| `movements.id` | 1:0..1 | `movements.closes_movement_id` | SALIDA que cierra una ENTRADA. |
| `movements.id` | 1:N | `movement_corrections.movement_id` | Correcciones. |
| `movements.id` | 1:N | `anomaly_reviews.movement_id` | Revisiones. |
| `shift_closures.id` | N:M | `movements.id` | Vía `shift_closure_movements`. |
| `shift_closures.id` | 1:N | `pending_stay_reviews.shift_closure_id` | Revisiones por cierre. |
| `movements.id` | 1:N | `pending_stay_reviews.movement_id` | Revisiones por movimiento. |

---

## 7. Acciones referenciales

| FK | ON UPDATE | ON DELETE | Motivo |
| --- | --- | --- | --- |
| `fk_devices_owner_apprentice` | CASCADE | RESTRICT | El propietario es un catálogo vivo. |
| `fk_movements_device` | CASCADE | RESTRICT | El equipo no se borra. |
| `fk_movements_apprentice` | CASCADE | RESTRICT | El aprendiz no se borra. |
| `fk_movements_guard` | CASCADE | RESTRICT | El usuario no se borra. |
| `fk_movements_gate` | CASCADE | RESTRICT | La portería no se borra si tiene historia. |
| `fk_movements_closes` | RESTRICT | RESTRICT | Movimiento inmutable; MySQL no permite CASCADE con `CHECK`. |
| `fk_movement_corrections_movement` | CASCADE | RESTRICT | No se borra historia. |
| `fk_movement_corrections_user` | CASCADE | RESTRICT | No se borra usuario. |
| `fk_anomaly_reviews_movement` | CASCADE | RESTRICT | No se borra historia. |
| `fk_anomaly_reviews_user` | CASCADE | RESTRICT | No se borra usuario. |
| `fk_audit_logs_user` | CASCADE | RESTRICT | No se borra usuario. |
| `fk_label_prints_device` | CASCADE | RESTRICT | No se borra equipo. |
| `fk_label_prints_user` | CASCADE | RESTRICT | No se borra usuario. |
| `fk_shift_closures_closed_by` | RESTRICT | RESTRICT | Cierre histórico. |
| `fk_shift_closure_movements_closure` | CASCADE | RESTRICT | No se borra cierre. |
| `fk_shift_closure_movements_movement` | CASCADE | RESTRICT | No se borra movimiento. |
| `fk_pending_stay_reviews_closure` | CASCADE | RESTRICT | No se borra cierre. |
| `fk_pending_stay_reviews_movement` | CASCADE | RESTRICT | No se borra movimiento. |
| `fk_pending_stay_reviews_user` | CASCADE | RESTRICT | No se borra usuario. |
| `fk_non_operating_days_created_by` | CASCADE | RESTRICT | No se borra usuario. |

---

## 8. Notas de integridad

- Los `CHECK` se validan en MySQL 8.4; no son solo documentación.
- Los triggers de inmutabilidad emiten `SQLSTATE 45000` y un mensaje legible.
- Las copias históricas de `movements` no se actualizan si cambia el catálogo.
- `barcode` se deriva de `serial` por `CHECK`; no se acepta un código manual
  distinto.
- La hora oficial la genera el servidor; no se confía en la hora del navegador.
- La restauración usa `SET @gerdis_restore = 1` para conservar marcas y copias.
- Las tablas de Laravel no tienen claves foráneas hacia el dominio para no
  acoplar la infraestructura a la lógica de negocio.
