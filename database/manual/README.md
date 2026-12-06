# GERDIS — Base de datos MySQL (implementación manual)

**Producto:** Gestión y Registro de Dispositivos del SENA
**Motor:** MySQL 8.4
**Charset:** `utf8mb4`
**Collation:** `utf8mb4_0900_ai_ci`
**Zona horaria de trabajo:** UTC (`+00:00`) en la sesión de base de datos
**Estado:** paquete validado sobre MySQL 8.4.3

---

## 1. Propósito

Esta carpeta es la **fuente de verdad del esquema de dominio de GERDIS**.
Laravel consume la base de datos, pero no crea ni modifica las tablas de dominio
mediante migraciones. Cualquier cambio de esquema debe hacerse con un script
nuevo, revisado y ejecutado de forma controlada.

El paquete permite:

- Crear la base de datos y todas sus tablas desde cero.
- Cargar los datos iniciales mínimos.
- Crear usuarios de base de datos con privilegios separados.
- Crear las vistas usadas por el dashboard, el historial y los reportes.
- Validar tablas, índices, restricciones, triggers, permisos y datos.
- Generar y restaurar respaldos cifrados.
- Probar que las tablas históricas son inmutables.
- Documentar el modelo mediante diccionario de datos y diagrama ER.

---

## 2. Requisitos

| Componente | Versión mínima | Uso |
| --- | --- | --- |
| MySQL Server | 8.4 | Motor de base de datos |
| Cliente `mysql` | 8.4 | Ejecución de scripts |
| `mysqldump` | 8.4 | Respaldos |
| PowerShell | 5.1 o 7.x | Scripts de instalación y respaldo |
| PHP | 8.3 | Generar hash Bcrypt del Administrador inicial |

El proyecto se probó con MySQL 8.4.3. No se debe usar MariaDB: la collation
`utf8mb4_0900_ai_ci` y algunas construcciones del esquema son específicas de
MySQL 8.

---

## 3. Estructura de la carpeta

```text
database/manual/
  README.md
  00-create-database.sql
  01-schema.sql
  02-reference-data.sql
  03-app-users.sql
  04-views.sql
  05-checks.sql
  06-laravel-infrastructure.sql
  backup/
    common.ps1
    backup.ps1
    restore.ps1
  scripts/
    apply-all.ps1
    create-initial-admin.ps1
  checks/
    00-create-permission-procedure.sql
    checks-as-app.sql
  dictionary/
    data-dictionary.md
  erd/
    gerdis.mmd
    gerdis.svg
    gerdis-infra.mmd
    gerdis-infra.svg
```

La carpeta hermana `DataBase Export/`, en la raíz del repositorio, contiene una
copia autocontenida de este paquete y documentación ampliada para entrega.

---

## 4. Inicio rápido

### 4.1 Instalación guiada (recomendada)

Desde `database/manual/scripts`:

```powershell
powershell -ExecutionPolicy Bypass -File .\apply-all.ps1 `
  -MySqlBin "C:\ruta\a\mysql.exe" `
  -PhpBin "C:\ruta\a\php.exe" `
  -Server 127.0.0.1 -Port 3306 -User root
```

El script:

1. Solicita las contraseñas sin escribirlas en el repositorio.
2. Genera el hash Bcrypt del Administrador con PHP.
3. Ejecuta `00`, `01`, `06`, `02`, `03`, `04` y `05` en orden.
4. Muestra la salida y la guarda como evidencia temporal.

Parámetros útiles:

- `-SkipAdmin`: no crea el Administrador inicial.
- `-SkipChecks`: omite `05-checks.sql`.
- `-AppPassword`, `-ReportPassword`, `-MaintenancePassword`: permiten pasar
  contraseñas sin prompt interactivo (solo para automatización controlada).
- `-AdminPassword`: contraseña temporal del Administrador.

### 4.2 Instalación manual

```powershell
mysql -u root -p --default-character-set=utf8mb4 < 00-create-database.sql
mysql -u root -p --default-character-set=utf8mb4 < 01-schema.sql
mysql -u root -p --default-character-set=utf8mb4 < 06-laravel-infrastructure.sql
mysql -u root -p --default-character-set=utf8mb4 < 02-reference-data.sql
mysql -u root -p --default-character-set=utf8mb4 < 03-app-users.sql
mysql -u root -p --default-character-set=utf8mb4 < 04-views.sql
mysql -u root -p --default-character-set=utf8mb4 < 05-checks.sql
```

`02-reference-data.sql` solo crea el Administrador si se le entrega la variable
`@admin_password_hash`. Para crearlo de forma segura use:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\create-initial-admin.ps1 `
  -Server 127.0.0.1 -Port 3306 -User root
```

Las contraseñas de `gerdis_app`, `gerdis_report` y `gerdis_maint` se pasan como
variables de sesión antes de ejecutar `03-app-users.sql`:

```sql
SET @app_password = '...';
SET @report_password = '...';
SET @maintenance_password = '...';
SOURCE 03-app-users.sql;
```

Si no se pasan, el script usa marcadores `CHANGE_ME_*` y muestra una
advertencia. **No ejecute producción con los marcadores.**

---

## 5. Orden de ejecución

| # | Script | Depende de | Propósito |
| --- | --- | --- | --- |
| 1 | `00-create-database.sql` | — | Crea `gerdis` con `utf8mb4` y sesión UTC. |
| 2 | `01-schema.sql` | 00 | Tablas, claves, `CHECK`, índices, triggers. |
| 3 | `06-laravel-infrastructure.sql` | 01 | Tablas de Laravel y migraciones base marcadas. |
| 4 | `02-reference-data.sql` | 01 | Porterías, calendario y Administrador inicial. |
| 5 | `03-app-users.sql` | 01, 06 | Usuarios MySQL y privilegios mínimos. |
| 6 | `04-views.sql` | 01, 03, 06 | Vistas y permisos de lectura. |
| 7 | `05-checks.sql` | 00–04 | Validación integral. |
| 8 | `backup/backup.ps1` | 00–04 | Respaldo cifrado con manifiesto. |
| 9 | `backup/restore.ps1` | 00–04 | Restauración en base temporal. |
| 10 | `checks/00-create-permission-procedure.sql` | 03 | Procedimiento de prueba de permisos. |
| 11 | `checks/checks-as-app.sql` | 10 | Prueba real como `gerdis_app`. |

> `06-laravel-infrastructure.sql` se ejecuta antes de `03-app-users.sql` porque
> los `GRANT` de la aplicación referencian las tablas de infraestructura. Si el
> proyecto usa `SESSION_DRIVER=file`, `CACHE_STORE=file` y
> `QUEUE_CONNECTION=sync`, ese script puede omitirse y los `GRANT`
> correspondientes deben retirarse de `03-app-users.sql`.

---

## 6. Catálogo de tablas

### 6.1 Tablas de dominio y soporte (14)

| Tabla | Propósito | Retención |
| --- | --- | --- |
| `users` | Administradores y vigilantes. Se desactivan, nunca se eliminan. | Permanente |
| `apprentices` | Catálogo de aprendices que ingresan equipos. | Permanente |
| `devices` | Catálogo de equipos; `serial` único y `barcode = GD-<serial>`. | Permanente |
| `gates` | Porterías configurables. Extensión de configuración. | Permanente |
| `operating_calendar` | Jornada semanal por día ISO (1 = lunes). | Permanente |
| `non_operating_days` | Festivos y cierres institucionales. | Permanente |
| `movements` | Registro inmutable de ENTRADA/SALIDA con copias históricas. | Permanente / archivar |
| `movement_corrections` | Correcciones auditadas, append-only. | Permanente |
| `anomaly_reviews` | Revisión de anomalías, append-only. | Permanente |
| `audit_logs` | Bitácora inmutable de acciones. | Permanente / archivar |
| `label_prints` | Historial de generación y reimpresión de etiquetas. | Permanente |
| `shift_closures` | Cierre de jornada idempotente por `business_date`. | Permanente |
| `shift_closure_movements` | Estancias abiertas incluidas en un cierre. | Permanente |
| `pending_stay_reviews` | Revisión de pendientes sin alterar el movimiento. | Permanente |

### 6.2 Tablas de infraestructura Laravel (8)

| Tabla | Propósito |
| --- | --- |
| `sessions` | Sesiones cuando `SESSION_DRIVER=database`. |
| `cache` | Caché cuando `CACHE_STORE=database`. |
| `cache_locks` | Bloqueos atómicos de caché. |
| `jobs` | Cola cuando `QUEUE_CONNECTION=database`. |
| `job_batches` | Lotes de trabajos. |
| `failed_jobs` | Trabajos fallidos. |
| `password_reset_tokens` | Compatibilidad Laravel; no se usa en v1. |
| `migrations` | Control de migraciones; las tres base quedan marcadas. |

El detalle columna por columna está en
[`dictionary/data-dictionary.md`](dictionary/data-dictionary.md).

---

## 7. Extensiones respecto al modelo base de `02-plan.md`

Estas extensiones están justificadas y ya forman parte de `01-schema.sql`.

| Extensión | Motivo |
| --- | --- |
| `gates` + `movements.gate_id` | Evita texto libre en la portería, permite catálogo activo y conserva `movements.gate` como copia histórica. |
| `operating_calendar` | Hace configurable la jornada lunes–sábado 06:00–22:00 sin recompilar. |
| `non_operating_days` | Permite registrar festivos sin generar cierres automáticos falsos. |
| `pending_stay_reviews` | Deja evidencia de revisión de una salida pendiente sin modificar el movimiento inmutable. |
| `shift_closures.closure_type` y `reason` | Distingue cierre automático de cierre manual y exige motivo en el manual. |
| `shift_closures.notes` | Observaciones del cierre. |
| `users.failed_login_attempts` y `locked_until` | Soporta bloqueo temporal por intentos fallidos. |
| `users.must_change_password` | Fuerza cambio de contraseña en el primer ingreso. |
| `06-laravel-infrastructure.sql` | Permite que MySQL sea la única fuente de persistencia (DT-03). |

---

## 8. Zona horaria, charset y collation

- Todas las marcas de tiempo se guardan en **UTC**.
- `movements.occurred_at` y `shift_closures.closed_at` los genera el servidor
  mediante triggers `BEFORE INSERT`, no el navegador.
- `TIMESTAMP` usa `CURRENT_TIMESTAMP`; MySQL lo almacena internamente en UTC.
- Las vistas con fecha de negocio restan 5 horas porque `America/Bogota` es
  UTC−05:00 y no tiene horario de verano:
  `DATE(occurred_at - INTERVAL 5 HOUR)`.
- No se usa `CONVERT_TZ('...', 'UTC', 'America/Bogota')` para evitar depender
  de las tablas de zonas horarias cargadas en MySQL.
- Laravel debe configurar `'timezone' => env('DB_TIMEZONE', '+00:00')` en la
  conexión MySQL. `config/database.php` ya lo incluye.
- La collation `utf8mb4_0900_ai_ci` es insensible a mayúsculas y acentos, lo
  que facilita búsquedas de nombres y documentos.

---

## 9. Permisos

### 9.1 Usuarios de base de datos

| Usuario | Uso | Privilegios |
| --- | --- | --- |
| `gerdis_app` | Aplicación Laravel | DML mínimo por tabla; sin `DELETE` en históricos. |
| `gerdis_report` | Reportes y consultas | `SELECT` de solo lectura. |
| `gerdis_maint` | Migraciones, respaldos, mantenimiento | `ALL PRIVILEGES` sobre `gerdis` y `SHOW_ROUTINE` global; los triggers siguen protegiendo históricos. |

### 9.2 Matriz de privilegios de `gerdis_app`

| Tabla | SELECT | INSERT | UPDATE | DELETE |
| --- | :---: | :---: | :---: | :---: |
| `users` | Sí | Sí | Sí | No |
| `apprentices` | Sí | Sí | Sí | No |
| `devices` | Sí | Sí | Sí | No |
| `gates` | Sí | Sí | Sí | No |
| `operating_calendar` | Sí | Sí | Sí | No |
| `non_operating_days` | Sí | Sí | Sí | Sí |
| `movements` | Sí | Sí | No | No |
| `movement_corrections` | Sí | Sí | No | No |
| `anomaly_reviews` | Sí | Sí | No | No |
| `audit_logs` | Sí | Sí | No | No |
| `label_prints` | Sí | Sí | No | No |
| `shift_closures` | Sí | Sí | Sí | No |
| `shift_closure_movements` | Sí | Sí | No | No |
| `pending_stay_reviews` | Sí | Sí | No | No |
| `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`, `failed_jobs`, `password_reset_tokens`, `migrations` | Sí | Sí | Sí | Sí |

`DELETE` se permite en las tablas de infraestructura y en
`non_operating_days` porque son datos operativos, no historia. Las tablas
históricas y los catálogos principales están protegidos además por triggers.

> El usuario de reportes conserva `SELECT` sobre todo el esquema porque las
> vistas son `SQL SECURITY INVOKER`. Esto le permite leer `users.password_hash`
> si consulta la tabla directamente. Para producción se recomienda un esquema
> de reportes separado o privilegios por columna (ver §15).

---

## 10. Reglas de integridad en la base de datos

### 10.1 Triggers `BEFORE INSERT`

`trg_movements_before_insert`:

- Fija `occurred_at` y `created_at` con `UTC_TIMESTAMP()`.
- Copia serial, marca, modelo, color, documento y nombre del aprendiz.
- Rechaza equipos o aprendices inexistentes o inactivos.
- Rechaza una ENTRADA que intente cerrar otro movimiento.
- Exige que toda SALIDA indique una ENTRADA existente.
- Exige que la SALIDA sea del mismo equipo que la ENTRADA.
- Impide cerrar dos veces la misma ENTRADA.
- Impide que una SALIDA sea anterior a su ENTRADA.
- Valida que la portería exista y esté activa.
- Exige observaciones cuando `anomaly_flag = 'ANOMALIA_SIN_SALIDA'`.

`trg_shift_closures_before_insert`:

- Fija `closed_at` y `created_at` con `UTC_TIMESTAMP()`.

### 10.2 Inmutabilidad

Triggers `BEFORE UPDATE` sobre:

`movements`, `movement_corrections`, `anomaly_reviews`, `audit_logs`,
`label_prints`, `shift_closure_movements`, `pending_stay_reviews`.

Triggers `BEFORE DELETE` sobre:

`users`, `apprentices`, `devices`, `movements`, `movement_corrections`,
`anomaly_reviews`, `audit_logs`, `label_prints`, `shift_closures`,
`shift_closure_movements`, `pending_stay_reviews`.

Los triggers llaman a `sp_gerdis_immutable`, que emite `SQLSTATE 45000` con un
mensaje legible. Esto protege la historia incluso si la aplicación intenta una
operación indebida.

### 10.3 Modo restauración

Para restaurar un respaldo con marcas históricas se usa:

```sql
SET @gerdis_restore = 1;
```

En ese modo los triggers conservan los valores del dump en lugar de
sobrescribirlos. `backup/restore.ps1` lo establece con `--init-command`.

> `@gerdis_restore` es una variable de sesión. Un usuario con permiso de
> `INSERT` podría establecerla y enviar horas o copias históricas propias. Para
> producción se recomienda mover la restauración a un usuario dedicado o
> validar `USER()` dentro de los triggers (ver §15).

---

## 11. Vistas

| Vista | Uso |
| --- | --- |
| `vw_open_stays` | Entradas sin salida que las cierre. |
| `vw_device_custody` | Estado derivado por equipo: FUERA, DENTRO, PENDIENTE_CIERRE, DENTRO_CON_ANOMALIA. |
| `vw_pending_stays` | Pendientes por cierre y su estado de revisión. |
| `vw_unreviewed_anomalies` | Anomalías sin revisión. |
| `vw_daily_activity` | Movimientos, entradas, salidas y anomalías por fecha de negocio. |
| `vw_movement_history` | Historial enriquecido con equipo, aprendiz, vigilante y conteos. |
| `vw_audit_trail` | Bitácora con nombre de usuario. |
| `vw_label_history` | Historial de etiquetas por equipo y usuario. |
| `vw_catalog_devices` | Catálogo de equipos con propietario. |
| `vw_catalog_apprentices` | Catálogo de aprendices con nombre completo. |

Todas son `SQL SECURITY INVOKER`; por eso `gerdis_app` y `gerdis_report`
necesitan `SELECT` sobre las tablas base.

---

## 12. Respaldos

`backup/backup.ps1`:

- Ejecuta `mysqldump --single-transaction --routines --triggers --events`.
  `gerdis_maint` necesita `SHOW_ROUTINE` global para respaldar el procedimiento
  `sp_gerdis_immutable`.
- Comprime con gzip.
- Cifra con AES-256-CBC y PBKDF2-SHA256 (100 000 iteraciones).
- Genera un manifiesto JSON con conteos de filas y SHA-256.
- No guarda contraseñas ni el archivo temporal.

`backup/restore.ps1`:

- Acepta `.sql`, `.sql.gz` y `.sql.gz.enc`.
- Restaura en una base temporal (`gerdis_restore_test` por defecto).
- Nunca restaura sobre producción.
- Compara los conteos con el manifiesto.

Ejemplo:

```powershell
.\backup\backup.ps1 -User gerdis_maint -Server 127.0.0.1 -Port 3306
.\backup\restore.ps1 -BackupFile .\backup\output\gerdis_20261206_120000.sql.gz.enc
```

RPO ≤ 24 h y RTO ≤ 4 h (RNF-08). El respaldo debe copiarse fuera del servidor
de base de datos.

---

## 13. Conexión de Laravel

Variables recomendadas en `.env`:

```dotenv
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=gerdis
DB_USERNAME=gerdis_app
DB_PASSWORD=...
DB_CHARSET=utf8mb4
DB_COLLATION=utf8mb4_0900_ai_ci
DB_TIMEZONE=+00:00
```

`config/database.php` debe usar:

```php
'charset' => env('DB_CHARSET', 'utf8mb4'),
'collation' => env('DB_COLLATION', 'utf8mb4_0900_ai_ci'),
'timezone' => env('DB_TIMEZONE', '+00:00'),
```

Laravel no debe ejecutar las migraciones base de `users`, `cache` y `jobs`
contra este esquema: `06-laravel-infrastructure.sql` ya las marca en
`migrations`.

---

## 14. Verificación y evidencia

`05-checks.sql` valida:

- Versión, charset, collation y zona horaria.
- 22 tablas base (14 de dominio/soporte + 8 de infraestructura).
- 10 vistas.
- Columnas obligatorias y opcionales.
- Claves primarias, únicas e índices.
- Claves foráneas y restricciones `CHECK`.
- 20 triggers.
- Datos iniciales: 2 porterías, 7 días de calendario, 6 operativos y
  1 Administrador.
- Privilegios de `gerdis_app` y ausencia de privilegios peligrosos.
- Integridad de movimientos, barcodes, anomalías y cierres.
- Conteo de privilegios por usuario.

Prueba de permisos:

```powershell
mysql -u root -p --default-character-set=utf8mb4 < checks/00-create-permission-procedure.sql
mysql -u gerdis_app -p gerdis < checks/checks-as-app.sql
```

Todas las operaciones de `UPDATE`/`DELETE` sobre tablas históricas deben
devolver `DENEGADO`. Las operaciones permitidas deben devolver `PERMITIDO`.

Guarde como evidencia:

- Salida completa de `05-checks.sql`.
- `SHOW GRANTS` de los tres usuarios.
- Resultado de `checks-as-app.sql`.
- Acta de ejecución y prueba de restauración.

---

## 15. Mejoras recomendadas

Estas mejoras no son obligatorias para v1, pero reducen riesgo y costo futuro.

1. **Vista de movimiento efectivo.** `movement_corrections` registra cambios,
   pero `vw_movement_history` solo muestra el conteo. Cree una vista que
   aplique la última corrección por campo o resuelva la corrección en la capa
   de aplicación.
2. **Generar `business_date` como columna indexada.** Hoy las vistas restan 5
   horas en cada consulta. Una columna generada `business_date` con índice
   acelera reportes y particionamiento.
3. **Particionar y archivar.** `movements` y `audit_logs` crecen de forma
   indefinida. Considere particiones anuales o tablas de archivo con el mismo
   esquema.
4. **Endurecer el modo restauración.** Valide `USER()` o use un usuario
   dedicado para que `gerdis_app` no pueda activar `@gerdis_restore`.
5. **Completar la validación de anomalías en la base.** Añada un trigger que
   exija `ANOMALIA_SIN_SALIDA` cuando ya exista una estancia abierta para el
   mismo equipo.
6. **Mantener `pending_count` con un trigger.** Hoy lo calcula la aplicación;
   un trigger sobre `shift_closure_movements` evitaría inconsistencias.
7. **Reducir privilegios de reportes.** Use un esquema de reportes, vistas
   `SQL SECURITY DEFINER` controladas o privilegios por columna para que
   `gerdis_report` no pueda leer `users.password_hash`.
8. **Añadir `password_changed_at` y auditoría de login.** Facilita políticas de
   expiración y análisis de seguridad.
9. **Índices adicionales según consultas reales.** Evalúe
   `movements(device_id, type, occurred_at)` y `audit_logs(entity_id)`.
10. **Pruebas automatizadas en CI.** Levante MySQL 8.4 desechable, ejecute
    `00`–`05`, `checks-as-app.sql` y una restauración.
11. **Política de retención y anonimización.** Defina cuánto tiempo se guardan
    documentos, nombres, teléfonos y correos de aprendices.
12. **Monitoreo.** Vigile tamaño de tablas, consultas lentas, bloqueos,
    replicación (si se usa) y fallos de respaldo.

---

## 16. Mantenimiento y versionado

- No edite un script que ya se ejecutó en producción.
- Cree un script nuevo, por ejemplo `07-add-index.sql`, con su validación.
- Registre cada cambio en `docs/04-traceability.md` y en el acta de ejecución.
- Mantenga el diccionario y el ERD actualizados con el esquema.
- Los cambios destructivos requieren respaldo verificado y ventana de
  mantenimiento.
- Las migraciones de Laravel no reemplazan estos scripts.

---

## 17. Seguridad

- No escriba contraseñas reales en el repositorio, en scripts ni en el dump.
- Use `.env` o el gestor de secretos del SENA.
- Cambie los marcadores `CHANGE_ME_*` antes de producción.
- El Administrador inicial debe cambiar la contraseña en el primer ingreso.
- Cifre los respaldos y guárdelos fuera del servidor.
- Restrinja el acceso de red a MySQL.
- Revise trimestralmente los privilegios y las cuentas activas.
- No use `gerdis_maint` para la aplicación.
- No permita `SELECT` directo de `users.password_hash` a cuentas de reportes.

---

## 18. Limitaciones conocidas

- `GERDIS` no usa SQLite para el dominio: el comportamiento de `CHECK`,
  triggers y collation difiere.
- Las vistas dependen del desplazamiento fijo `-05:00`; si cambia la zona
  horaria del SENA, deben revisarse.
- `movement_corrections` no reescribe el movimiento original; la aplicación
  debe mostrar el valor corregido.
- La restauración de triggers y procedimientos requiere un usuario con
  privilegios suficientes (`gerdis_maint` o `root`).
- La prueba de permisos crea un procedimiento auxiliar; elimínelo si no desea
  conservarlo en producción.
