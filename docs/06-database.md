# Base de datos MySQL — implementación manual

**Producto:** Gestión y Registro de Dispositivos del SENA
**Versión:** 0.1
**Estado:** Pendiente de aprobación en G2
**Fecha:** 2026-11-01
**Documento rector:** `00-constitution.md` v1.2
**Especificación:** `01-spec.md` v3.1
**Plan técnico:** `02-plan.md` v0.2
**Backlog:** `03-task.md` v0.2

**Propósito:** describir cómo se implementa MySQL de forma manual. El modelo lógico y físico vive en `02-plan.md` §3; las tareas concretas viven en `03-task.md` (T-030 a T-037).

---

## 1. Decisión

MySQL 8.4 se implementa **manualmente**. El esquema, los datos iniciales, los permisos y los respaldos se ejecutan con scripts versionados en `database/manual/`.

- Los scripts son la fuente de verdad del esquema de dominio.
- Las migraciones de Laravel no son la fuente de verdad del dominio.
- La ejecución no se automatiza en el despliegue: se hace con un checklist y se registra evidencia.
- Las credenciales viven en `.env` o en el gestor de secretos, nunca en el repositorio.

**Ventaja:** control total del esquema, permisos y respaldos.
**Costo:** cada cambio exige un script nuevo, revisión y ejecución controlada.

---

## 2. Estructura de la carpeta

```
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
  erd/
    gerdis.mmd
    gerdis.svg
    gerdis-infra.mmd
    gerdis-infra.svg
  dictionary/
    data-dictionary.md
```

La carpeta `DataBase Export/`, en la raíz del repositorio, contiene una copia
autocontenida de este paquete y documentación ampliada para entrega.

---

## 3. Orden de ejecución

1. `00-create-database.sql`: base de datos y `utf8mb4`.
2. `01-schema.sql`: tablas, claves, restricciones, índices y triggers.
3. `06-laravel-infrastructure.sql`: tablas de infraestructura de Laravel.
4. `02-reference-data.sql`: Administrador inicial, porterías y calendario.
5. `03-app-users.sql`: usuario de aplicación y permisos mínimos.
6. `04-views.sql`: vistas de consulta, si se requieren.
7. `05-checks.sql`: validación de tablas, índices, permisos y datos.
8. `backup/backup.ps1` y `backup/restore.ps1`: prueba de respaldo y restauración.

> `06-laravel-infrastructure.sql` se ejecuta antes de `03-app-users.sql` porque
> los `GRANT` de la aplicación referencian esas tablas. Si el proyecto usa
> `SESSION_DRIVER=file`, `CACHE_STORE=file` y `QUEUE_CONNECTION=sync`, el script
> puede omitirse y deben retirarse los `GRANT` correspondientes.

---

## 4. Contenido mínimo de los scripts

### 4.1 `00-create-database.sql`

- Crear la base de datos con `utf8mb4`.
- Collation `utf8mb4_0900_ai_ci` (MySQL 8.4).
- Zona horaria de la sesión en `UTC`.
- No crear usuarios aquí.

### 4.2 `01-schema.sql`

- Tablas del modelo físico de `02-plan.md` §3.
- Claves primarias y foráneas.
- Restricciones únicas: correo, documento, serial, código de barras y fecha de cierre.
- Índices de consulta definidos en `02-plan.md` §3.12.
- `CHECK` cuando aplique.
- `created_at` y `updated_at` en `UTC`.
- Sin `DELETE` en cascada sobre tablas históricas.

### 4.3 `02-reference-data.sql`

- Un Administrador activo con cambio de contraseña obligatorio.
- Porterías `Portería 1` y `Portería 2`.
- Calendario operativo por defecto: lunes a sábado, 06:00–22:00, `America/Bogota`.
- Sin datos personales reales ni datos de demostración.

### 4.4 `03-app-users.sql`

- Usuario de aplicación con permisos mínimos.
- Usuario de migración o mantenimiento, separado.
- Usuario de solo lectura para reportes, si se requiere.
- Sin `DELETE` ni `UPDATE` en `movements`, `audit_logs`, `movement_corrections`, `anomaly_reviews`, `label_prints` ni `shift_closure_movements`.

### 4.5 `05-checks.sql`

- Conteo de tablas e índices.
- Verificación de claves y restricciones.
- `SHOW GRANTS` de cada usuario.
- Prueba de que un `DELETE` sobre una tabla histórica falla.
- Conteo de datos iniciales.
- Conteo de vistas y triggers.
- Verificación de integridad de movimientos y cierres.

### 4.6 `06-laravel-infrastructure.sql`

- Tablas `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`,
  `failed_jobs`, `password_reset_tokens` y `migrations`.
- Marcado de las tres migraciones base de Laravel como ejecutadas.
- Solo es necesario si se usa `database` como driver de sesión, caché o cola.

---

## 5. Permisos

El detalle está en `02-plan.md` §3.13. Resumen:

| Tabla | SELECT | INSERT | UPDATE | DELETE |
| --- | --- | --- | --- | --- |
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

### 5.1 Extensiones implementadas

Además del modelo base de `02-plan.md` §3, el esquema incluye:

| Extensión | Motivo |
| --- | --- |
| `gates` y `movements.gate_id` | Catálogo de porterías y copia histórica del nombre. |
| `operating_calendar` | Jornada semanal configurable. |
| `non_operating_days` | Festivos y cierres institucionales. |
| `pending_stay_reviews` | Evidencia de revisión de pendientes sin alterar el movimiento. |
| `shift_closures.closure_type` y `reason` | Diferencia cierre automático de manual y exige motivo. |
| `users.failed_login_attempts` y `locked_until` | Bloqueo temporal por intentos fallidos. |
| `06-laravel-infrastructure.sql` | MySQL como única fuente de persistencia. |

El detalle columna por columna está en
`database/manual/dictionary/data-dictionary.md`.

---

## 6. Ejecución manual

### 6.1 Antes de ejecutar

- [ ] Modelo validado con el SENA en G2.
- [ ] Scripts revisados por dos personas.
- [ ] Respaldo de la base actual, si existe.
- [ ] Credenciales disponibles fuera del repositorio.
- [ ] Ventana de mantenimiento acordada.

### 6.2 Durante la ejecución

- [ ] Ejecutar en el orden de la sección 3.
- [ ] Registrar la salida de cada script.
- [ ] Ejecutar `05-checks.sql` y guardar el resultado.
- [ ] Verificar `SHOW GRANTS`.
- [ ] Probar un `DELETE` y confirmar que falla.

### 6.3 Después de ejecutar

- [ ] Conectar Laravel con el usuario de aplicación.
- [ ] Ejecutar una lectura y una escritura de prueba.
- [ ] Restaurar un respaldo en una base temporal.
- [ ] Registrar el acta en `docs/evidencias/mysql/`.
- [ ] Actualizar `04-traceability.md`.

---

## 7. Respaldo y restauración

- Respaldo diario como mínimo.
- Copia cifrada y retención definida por el SENA.
- Restauración probada antes de G4 y luego mensual.
- RPO ≤ 24 h y RTO ≤ 4 h (`RNF-08`).
- El respaldo no se guarda en el mismo servidor.
- La restauración se prueba en una base temporal, nunca sobre producción.

---

## 8. Estrategia de pruebas

- Las pruebas de dominio usan una base MySQL desechable, creada desde los scripts manuales.
- No se usa SQLite para el dominio si el comportamiento difiere de MySQL.
- Cada prueba crea y destruye su base o usa transacciones con rollback.
- Las pruebas no dependen de datos de producción.
- La CI levanta MySQL 8.4 con la misma versión de producción.

---

## 9. Evidencia

| Evidencia | Ubicación |
| --- | --- |
| Acta de ejecución | `docs/evidencias/mysql/acta.md` |
| Salida de `05-checks.sql` | `docs/evidencias/mysql/checks.txt` |
| `SHOW GRANTS` | `docs/evidencias/mysql/grants.txt` |
| Prueba de restauración | `docs/evidencias/mysql/restore.md` |
| Diccionario y ERD | `database/manual/dictionary/` y `database/manual/erd/` |
| Paquete de entrega | `DataBase Export/` |

---

## 10. Decisiones abiertas

| ID | Pregunta | Recomendación | Responsable |
| --- | --- | --- | --- |
| `DT-03` | ¿Las tablas `sessions`, `cache` y `jobs` van en el esquema manual? | Incluidas en `06-laravel-infrastructure.sql` (decisión implementada) | Equipo |
| `DT-04` | ¿Las pruebas usan MySQL desechable o SQLite? | MySQL desechable | Equipo |
| `DT-05` | ¿Se usa `utf8mb4_0900_ai_ci`? | Sí, por ser MySQL 8.4 | Equipo |
| `DT-06` | ¿El respaldo se cifra con qué herramienta? | `mysqldump` + cifrado del archivo | Equipo |
| `DT-07` | ¿El Administrador inicial se crea con contraseña temporal en el script o se entrega por canal seguro? | Contraseña temporal fuera del repositorio | Usuario / equipo |

---

## 11. Relación con el backlog

Las tareas concretas son `T-030` a `T-037` en `03-task.md`. Este documento no las duplica: solo define el procedimiento y los criterios técnicos.
