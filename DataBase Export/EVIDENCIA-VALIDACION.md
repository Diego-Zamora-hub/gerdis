# Evidencia de validación — Paquete de base de datos GERDIS

**Fecha de validación:** 2026-12-06
**Motor:** MySQL 8.4.3
**Base de datos:** `gerdis`
**Charset:** `utf8mb4`
**Collation:** `utf8mb4_0900_ai_ci`
**Zona horaria de sesión:** `+00:00`
**Resultado global:** `PASS`

---

## 1. Alcance

Se recreó la base desde cero y se ejecutaron, en orden:

1. `00-create-database.sql`
2. `01-schema.sql`
3. `06-laravel-infrastructure.sql`
4. `02-reference-data.sql`
5. `03-app-users.sql`
6. `04-views.sql`
7. `05-checks.sql`

Después se ejecutaron:

- `checks/00-create-permission-procedure.sql`
- `checks/checks-as-app.sql`

Todos los scripts terminaron sin error.

---

## 2. Entorno

| Elemento | Valor |
| --- | --- |
| Versión MySQL | 8.4.3 |
| Base de datos | `gerdis` |
| Charset | `utf8mb4` |
| Collation | `utf8mb4_0900_ai_ci` |
| Zona horaria de sesión | `+00:00` |
| `sql_mode` | `STRICT_ALL_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION` |
| Sistema operativo de prueba | Windows |

La validación se hizo en una instancia local aislada. Las credenciales y el
hash del Administrador usados en la prueba **no forman parte del paquete**.

---

## 3. Resultados de `05-checks.sql`

### 3.1 Tablas

| Check | Esperado | Actual | Resultado |
| --- | ---: | ---: | --- |
| Total tablas base | 22 | 22 | PASS |

Distribución:

- 14 tablas de dominio/soporte.
- 8 tablas de infraestructura Laravel.

Tablas verificadas:

```text
anomaly_reviews, apprentices, audit_logs, cache, cache_locks, devices,
failed_jobs, gates, job_batches, jobs, label_prints, migrations,
movement_corrections, movements, non_operating_days, operating_calendar,
password_reset_tokens, pending_stay_reviews, sessions,
shift_closure_movements, shift_closures, users
```

### 3.2 Vistas

| Check | Esperado | Actual | Resultado |
| --- | ---: | ---: | --- |
| Total vistas | 10 | 10 | PASS |

Vistas creadas:

```text
vw_audit_trail, vw_catalog_apprentices, vw_catalog_devices,
vw_daily_activity, vw_device_custody, vw_label_history,
vw_movement_history, vw_open_stays, vw_pending_stays,
vw_unreviewed_anomalies
```

### 3.3 Triggers

| Check | Esperado | Actual | Resultado |
| --- | ---: | ---: | --- |
| Total triggers | 20 | 20 | PASS |

Triggers de inserción:

- `trg_movements_before_insert`
- `trg_shift_closures_before_insert`

Triggers de inmutabilidad (`UPDATE`):

- `trg_movements_no_update`
- `trg_movement_corrections_no_update`
- `trg_anomaly_reviews_no_update`
- `trg_audit_logs_no_update`
- `trg_label_prints_no_update`
- `trg_shift_closure_movements_no_update`
- `trg_pending_stay_reviews_no_update`

Triggers de inmutabilidad (`DELETE`):

- `trg_users_no_delete`
- `trg_apprentices_no_delete`
- `trg_devices_no_delete`
- `trg_movements_no_delete`
- `trg_movement_corrections_no_delete`
- `trg_anomaly_reviews_no_delete`
- `trg_audit_logs_no_delete`
- `trg_label_prints_no_delete`
- `trg_shift_closures_no_delete`
- `trg_shift_closure_movements_no_delete`
- `trg_pending_stay_reviews_no_delete`

### 3.4 Datos iniciales

| Dato | Esperado | Actual | Resultado |
| --- | ---: | ---: | --- |
| Porterías activas | 2 | 2 | PASS |
| Calendario semanal | 7 | 7 | PASS |
| Días operativos | 6 | 6 | PASS |
| Administradores activos | 1 | 1 | PASS |
| Migraciones base marcadas | 3 | 3 | PASS |

Calendario verificado:

| Día | Operativo | Horario |
| --- | :---: | --- |
| Lunes | Sí | 06:00–22:00 |
| Martes | Sí | 06:00–22:00 |
| Miércoles | Sí | 06:00–22:00 |
| Jueves | Sí | 06:00–22:00 |
| Viernes | Sí | 06:00–22:00 |
| Sábado | Sí | 06:00–22:00 |
| Domingo | No | — |

Zona horaria del calendario: `America/Bogota`.

### 3.5 Permisos de `gerdis_app`

| Check | Esperado | Actual | Resultado |
| --- | ---: | ---: | --- |
| Privilegios peligrosos | 0 | 0 | PASS |

Resumen de privilegios:

- `gerdis_app`: 78 privilegios por tabla y vista.
- `gerdis_report`: 10 privilegios (solo lectura).
- `gerdis_maint`: privilegios de mantenimiento.

Operaciones denegadas verificadas con `checks-as-app.sql`:

```text
DELETE movements
UPDATE movements
DELETE movement_corrections
UPDATE movement_corrections
DELETE anomaly_reviews
UPDATE anomaly_reviews
DELETE audit_logs
UPDATE audit_logs
DELETE label_prints
UPDATE label_prints
DELETE shift_closure_movements
UPDATE shift_closure_movements
DELETE pending_stay_reviews
UPDATE pending_stay_reviews
DELETE users
DELETE apprentices
DELETE devices
DELETE shift_closures
```

Operaciones permitidas verificadas:

```text
SELECT movements
SELECT vw_device_custody
UPDATE users
UPDATE devices
UPDATE shift_closures
DELETE non_operating_days
```

Resultado: todas las operaciones denegadas devolvieron `DENEGADO`; todas las
permitidas devolvieron `PERMITIDO`.

### 3.6 Integridad de movimientos

| Check | Esperado | Actual | Resultado |
| --- | ---: | ---: | --- |
| SALIDAS sin ENTRADA que cierren | 0 | 0 | PASS |
| ENTRADAS que cierran otro movimiento | 0 | 0 | PASS |
| Barcodes que no cumplen `GD-<serial>` | 0 | 0 | PASS |
| Anomalías sin observación | 0 | 0 | PASS |
| Revisiones sobre movimientos sin anomalía | 0 | 0 | PASS |
| Movimientos en cierres que no son ENTRADA | 0 | 0 | PASS |

### 3.7 Coherencia de cierres

| Check | Esperado | Actual | Resultado |
| --- | ---: | ---: | --- |
| Cierres con `pending_count` incoherente | 0 | 0 | PASS |

---

## 4. Pruebas funcionales adicionales

Durante la validación se comprobó:

- Una ENTRADA genera `occurred_at` y `created_at` en UTC.
- Una SALIDA exige una ENTRADA válida del mismo equipo.
- Una ENTRADA no se puede cerrar dos veces.
- Una SALIDA no puede ser anterior a la ENTRADA.
- Una portería inactiva es rechazada.
- Un equipo inactivo no puede registrar ENTRADA.
- Un aprendiz inactivo no puede registrar ENTRADA.
- `ANOMALIA_SIN_SALIDA` exige observaciones.
- `SALIDA_CON_ENTRADAS_PENDIENTES` solo aplica a SALIDAS.
- `barcode` se valida como `GD-<serial>`.
- Las vistas de custodia, pendientes, anomalías y actividad devuelven datos
  coherentes.
- Las tablas históricas rechazan `UPDATE` y `DELETE`.
- El cierre manual exige usuario y motivo.
- El cierre automático usa `closed_by = NULL`.
- `pending_count` se refleja en `vw_pending_stays`.
- Una revisión en `pending_stay_reviews` cambia el estado a `REVISADO`.

---

## 5. Comandos de reproducción

Los comandos exactos dependen de la ruta de MySQL. Ejemplo:

```powershell
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4 < 00-create-database.sql
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4 < 01-schema.sql
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4 < 06-laravel-infrastructure.sql
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4 < 02-reference-data.sql
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4 < 03-app-users.sql
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4 < 04-views.sql
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4 < 05-checks.sql
```

Prueba de permisos:

```powershell
mysql -h 127.0.0.1 -P 3306 -u root -p --default-character-set=utf8mb4 < checks/00-create-permission-procedure.sql
mysql -h 127.0.0.1 -P 3306 -u gerdis_app -p gerdis < checks/checks-as-app.sql
```

---

## 6. Limitaciones de la evidencia

- La validación se ejecutó en una instancia local, no en el servidor definitivo
  del SENA.
- No sustituye la prueba de restauración en el entorno de producción.
- No incluye pruebas de carga ni de concurrencia.
- Las credenciales de prueba no se documentan ni se distribuyen.
- La aceptación final requiere acta, revisión de dos personas y evidencia en
  `docs/evidencias/mysql/`.

---

## 7. Conclusión

El paquete crea correctamente el esquema, los datos iniciales, los usuarios,
las vistas, los triggers y las reglas de integridad sobre MySQL 8.4.3.
`05-checks.sql` y la prueba de permisos confirman el comportamiento esperado.
El paquete se considera **apto para revisión y despliegue controlado**.
