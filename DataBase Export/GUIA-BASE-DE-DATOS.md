# Guía de uso de la base de datos GERDIS

**Producto:** Gestión y Registro de Dispositivos del SENA
**Base de datos:** `gerdis`
**Motor:** MySQL 8.4
**Audiencia:** equipo de desarrollo, operación, auditoría y soporte

---

## 1. Para qué sirve la base de datos

GERDIS registra el ingreso y la salida de equipos (computadores, tablets y
similares) que los aprendices del SENA llevan a las instalaciones. La base de
datos es el registro oficial y auditable de esos movimientos.

La base permite responder, en cualquier momento:

- Qué equipos están dentro y quién los ingresó.
- Qué equipos salieron y qué entrada cerraron.
- Qué equipos tienen una estancia abierta o pendiente de cierre.
- Qué anomalías ocurrieron y quién las revisó.
- Qué usuario registró, corrigió, revisó o imprimió cada dato.
- Qué pasó en una jornada o en un rango de fechas.
- Qué información se ha respaldado y restaurado.

La base **no** guarda contraseñas en texto plano, no confía en la hora del
navegador y no permite borrar la historia.

---

## 2. Actores y permisos de aplicación

| Actor | Uso principal | Tablas que modifica |
| --- | --- | --- |
| Administrador | Gestiona usuarios, equipos, aprendices, calendario y reportes. | `users`, `apprentices`, `devices`, `gates`, `operating_calendar`, `non_operating_days`. |
| Vigilante | Registra entradas, salidas, etiquetas, anomalías y cierres. | `movements`, `label_prints`, `anomaly_reviews`, `shift_closures`, `shift_closure_movements`, `pending_stay_reviews`. |
| Sistema | Cierra jornadas automáticamente, calcula vistas, registra auditoría. | `shift_closures` con `closed_by = NULL`, `audit_logs`. |
| Reportes | Consulta sin modificar. | Solo lectura. |
| Mantenimiento | Migraciones, respaldos y restauración controlada. | DDL y DML con privilegios elevados. |

La aplicación Laravel se conecta con `gerdis_app`. Ningún usuario de la
aplicación debe conectarse con `root` ni con `gerdis_maint`.

---

## 3. Cómo está organizada la información

### 3.1 Catálogos vivos

- `users`: administradores y vigilantes.
- `apprentices`: aprendices.
- `devices`: equipos y propietario actual.
- `gates`: porterías.
- `operating_calendar`: jornada semanal.
- `non_operating_days`: festivos y cierres.

Se actualizan con el día a día. No se borran: se desactivan o se ajustan.

### 3.2 Historia inmutable

- `movements`: entradas y salidas.
- `movement_corrections`: correcciones auditadas.
- `anomaly_reviews`: revisiones de anomalías.
- `audit_logs`: bitácora general.
- `label_prints`: impresiones de etiquetas.
- `shift_closures`: cierres de jornada.
- `shift_closure_movements`: pendientes de cada cierre.
- `pending_stay_reviews`: revisiones de pendientes.

Se agregan filas; no se actualizan ni se eliminan. Las correcciones se registran
como filas nuevas.

### 3.3 Infraestructura

- `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`, `failed_jobs`.
- `password_reset_tokens`, `migrations`.

No son datos de negocio; sostienen la operación de Laravel.

---

## 4. Flujos de uso

### 4.1 Inicio de sesión

1. La aplicación busca el usuario por `email` en `users`.
2. Verifica `active`, `locked_until` y `password_hash`.
3. Si falla, incrementa `failed_login_attempts` y bloquea si corresponde.
4. Si acierta, reinicia `failed_login_attempts`, actualiza `last_login_at` y
   registra el evento en `audit_logs`.
5. Si `must_change_password = TRUE`, obliga el cambio antes de continuar.

Tablas: `users`, `audit_logs`, `sessions`.

### 4.2 Registrar una ENTRADA

1. El vigilante escanea el código `GD-<serial>` o busca el equipo.
2. La aplicación identifica `device_id` y `apprentice_id`.
3. Inserta en `movements` con `type = 'ENTRADA'`.
4. El trigger:
   - fija `occurred_at` y `created_at` en UTC;
   - copia serial, marca, modelo, color, documento y nombre;
   - valida equipo, aprendiz y portería activos;
   - exige observaciones si la entrada se marca como `ANOMALIA_SIN_SALIDA`.

```sql
INSERT INTO movements (device_id, apprentice_id, guard_id, type, gate_id)
VALUES (?, ?, ?, 'ENTRADA', ?);
```

La aplicación no debe enviar `occurred_at`; el servidor lo genera.

### 4.3 Registrar una SALIDA

1. El vigilante escanea el equipo.
2. La aplicación busca la ENTRADA abierta (`vw_open_stays`) del mismo equipo.
3. Inserta una SALIDA con `closes_movement_id`.
4. El trigger:
   - valida que la ENTRADA exista, sea del mismo equipo y no esté cerrada;
   - impide que la salida sea anterior a la entrada;
   - copia los datos históricos del equipo y del aprendiz.

```sql
INSERT INTO movements
  (device_id, apprentice_id, guard_id, type, closes_movement_id, gate_id)
VALUES (?, ?, ?, 'SALIDA', ?, ?);
```

Si el equipo tiene más de una entrada abierta, la aplicación debe marcar
`SALIDA_CON_ENTRADAS_PENDIENTES` y registrar la observación.

### 4.4 Anomalía por salida no registrada

Cuando se intenta una nueva ENTRADA y el equipo ya tiene una estancia abierta:

1. La aplicación advierte al vigilante.
2. Si confirma, registra la ENTRADA con
   `anomaly_flag = 'ANOMALIA_SIN_SALIDA'` y observaciones obligatorias.
3. La anomalía queda visible en `vw_unreviewed_anomalies`.
4. Un usuario autorizado inserta una fila en `anomaly_reviews`; la anomalía
   pasa a revisada sin modificar el movimiento.

```sql
INSERT INTO anomaly_reviews (movement_id, user_id, notes)
VALUES (?, ?, ?);
```

### 4.5 Búsqueda manual de contingencia

Si el código no se puede escanear, la aplicación consulta
`vw_catalog_devices` o `vw_catalog_apprentices` por serial, documento, nombre,
ficha o programa. Los índices de `apprentices` y `devices` sostienen estas
búsquedas.

### 4.6 Generar o reimprimir una etiqueta

1. Se identifica el equipo.
2. Se imprime el Code128 `GD-<serial>`.
3. Se registra el motivo en `label_prints`:
   `INICIAL`, `PERDIDA`, `DETERIORO` o `CAMBIO`.
4. El historial se consulta en `vw_label_history`.

### 4.7 Corregir un registro con auditoría

Los movimientos no se actualizan. La corrección se registra en
`movement_corrections` con campo, valor anterior, valor nuevo y motivo de al
menos 10 caracteres.

```sql
INSERT INTO movement_corrections
  (movement_id, user_id, field, old_value, new_value, reason)
VALUES (?, ?, ?, ?, ?, ?);
```

La aplicación debe mostrar el valor corregido al consultar el movimiento. La
vista `vw_movement_history` muestra el conteo de correcciones; para ver el
valor efectivo se recomienda una vista adicional (ver §8).

### 4.8 Cierre de jornada

1. La aplicación calcula la fecha de negocio en `America/Bogota`.
2. Verifica que no exista un cierre para esa fecha.
3. Inserta en `shift_closures` con `closure_type`:
   - `AUTOMATICO`: `closed_by = NULL`.
   - `MANUAL`: exige usuario y motivo.
4. Inserta en `shift_closure_movements` las entradas abiertas.
5. `pending_count` refleja cuántas quedaron pendientes.

```sql
INSERT INTO shift_closures
  (business_date, closed_by, pending_count, closure_type, reason)
VALUES (?, ?, ?, 'MANUAL', ?);

INSERT INTO shift_closure_movements (shift_closure_id, movement_id)
SELECT LAST_INSERT_ID(), movement_id FROM vw_open_stays;
```

La restricción única `business_date` hace el cierre idempotente.

### 4.9 Revisar un pendiente

Un pendiente puede resolverse de dos formas:

- **Con salida:** una SALIDA posterior cierra la ENTRADA; la vista lo muestra
  como `RESUELTO`.
- **Con revisión:** se inserta en `pending_stay_reviews`; la vista lo muestra
  como `REVISADO`.

```sql
INSERT INTO pending_stay_reviews
  (shift_closure_id, movement_id, user_id, notes)
VALUES (?, ?, ?, ?);
```

### 4.10 Dashboard y reportes

| Necesidad | Vista |
| --- | --- |
| Equipos dentro | `vw_open_stays`, `vw_device_custody` |
| Pendientes de cierre | `vw_pending_stays` |
| Anomalías sin revisar | `vw_unreviewed_anomalies` |
| Actividad diaria | `vw_daily_activity` |
| Historial | `vw_movement_history` |
| Auditoría | `vw_audit_trail` |
| Etiquetas | `vw_label_history` |
| Catálogos | `vw_catalog_devices`, `vw_catalog_apprentices` |

Consultas de ejemplo:

```sql
-- Equipos dentro con minutos abiertos
SELECT movement_id, device_serial, apprentice_name, entered_at, minutes_open
FROM vw_open_stays
ORDER BY entered_at;

-- Estado de custodia distinto de FUERA
SELECT serial, custody_state, open_stays, unreviewed_anomalies
FROM vw_device_custody
WHERE custody_state <> 'FUERA';

-- Pendientes sin resolver
SELECT business_date, movement_id, device_serial, apprentice_name, status
FROM vw_pending_stays
WHERE status = 'PENDIENTE'
ORDER BY business_date, entered_at;

-- Actividad de los últimos 30 días
SELECT *
FROM vw_daily_activity
ORDER BY business_date DESC
LIMIT 30;
```

### 4.11 Auditoría

Toda acción sensible debe insertar en `audit_logs`:

```sql
INSERT INTO audit_logs
  (user_id, action, entity, entity_id, old_values, new_values, ip, user_agent)
VALUES (?, ?, ?, ?, ?, ?, ?, ?);
```

No incluya contraseñas, tokens ni datos sensibles en `old_values` o
`new_values`.

---

## 5. Propósito de cada tabla

| Tabla | Propósito | Se usa en |
| --- | --- | --- |
| `users` | Cuentas y roles. | Login, movimientos, auditoría, cierres. |
| `apprentices` | Aprendices y sus datos. | Entradas, catálogos, reportes. |
| `devices` | Equipos y propietario. | Entradas, salidas, etiquetas, custodia. |
| `gates` | Porterías. | Movimientos. |
| `operating_calendar` | Jornada semanal. | Cálculo de operación y cierres. |
| `non_operating_days` | Festivos. | Operación y reportes. |
| `movements` | Entradas y salidas. | Todo el flujo operativo. |
| `movement_corrections` | Correcciones auditadas. | Historial y auditoría. |
| `anomaly_reviews` | Revisión de anomalías. | Dashboard y auditoría. |
| `audit_logs` | Bitácora general. | Auditoría. |
| `label_prints` | Impresiones de etiquetas. | Historial de etiquetas. |
| `shift_closures` | Cierre de jornada. | Cierre y reportes. |
| `shift_closure_movements` | Pendientes del cierre. | Cierre y dashboard. |
| `pending_stay_reviews` | Revisión de pendientes. | Cierre y dashboard. |
| `sessions` | Sesiones Laravel. | Login. |
| `cache`, `cache_locks` | Caché. | Rendimiento. |
| `jobs`, `job_batches`, `failed_jobs` | Colas. | Procesos asíncronos. |
| `password_reset_tokens` | Tokens Laravel. | Compatibilidad. |
| `migrations` | Control de migraciones. | Despliegue. |

El detalle de columnas, tipos y restricciones está en
`dictionary/data-dictionary.md`.

---

## 6. Ciclo de vida y estados

### 6.1 Custodia de un equipo

| Estado | Significado |
| --- | --- |
| `FUERA` | No tiene estancia abierta. |
| `DENTRO` | Tiene una entrada abierta normal. |
| `DENTRO_CON_ANOMALIA` | Tiene más de una entrada abierta. |
| `PENDIENTE_CIERRE` | Su entrada abierta quedó en un cierre. |

### 6.2 Pendiente de cierre

| Estado | Significado |
| --- | --- |
| `PENDIENTE` | Sin salida y sin revisión. |
| `RESUELTO` | Una salida cerró la entrada. |
| `REVISADO` | Un usuario registró una revisión. |

### 6.3 Inmutabilidad

- `movements` no se actualiza ni se elimina.
- `movement_corrections`, `anomaly_reviews`, `audit_logs`, `label_prints`,
  `shift_closure_movements` y `pending_stay_reviews` son append-only.
- `users`, `apprentices` y `devices` no se eliminan; se desactivan.
- `shift_closures` no se elimina; permite actualización controlada.

---

## 7. Tiempo y fecha de negocio

- La base guarda todo en UTC.
- `movements.occurred_at` y `shift_closures.closed_at` los genera el servidor.
- `America/Bogota` es UTC−05:00 y no tiene horario de verano.
- Las vistas calculan la fecha de negocio con `occurred_at - INTERVAL 5 HOUR`.
- Laravel debe configurar `DB_TIMEZONE=+00:00`.
- No use la hora del navegador para escribir `occurred_at`.

---

## 8. Mejoras recomendadas

### 8.1 Prioridad alta (seguridad y consistencia)

1. **Endurecer `@gerdis_restore`.** Hoy cualquier sesión puede activarlo. Use
   un usuario dedicado para restaurar o valide `USER()` dentro de los triggers.
2. **Reducir privilegios de `gerdis_report`.** Las vistas `INVOKER` obligan a
   leer las tablas base, incluida `users.password_hash`. Considere un esquema
   de reportes, vistas `DEFINER` controladas o privilegios por columna.
3. **Exigir anomalía cuando ya hay estancia abierta.** Añada un trigger que
   rechace una ENTRADA con `NINGUNA` si el equipo ya tiene una entrada abierta.
4. **Mantener `pending_count` con trigger.** Evita diferencias entre el cierre
   y sus filas en `shift_closure_movements`.
5. **Auditar login fallido y bloqueo.** Registre intentos y desbloqueos en
   `audit_logs`.

### 8.2 Prioridad media (calidad y consulta)

6. **Vista de movimiento efectivo.** Aplique la última corrección por campo
   para mostrar el valor vigente sin alterar la historia.
7. **Columna generada `business_date`.** Indexarla acelera reportes y permite
   particionar por fecha.
8. **Índices según consultas reales.** Evalúe
   `movements(device_id, type, occurred_at)` y `audit_logs(entity_id)`.
9. **Validar coherencia de cierres.** Un trigger o procedimiento que verifique
   que `pending_count` coincide con las filas asociadas.
10. **Añadir `password_changed_at`.** Facilita políticas de expiración.

### 8.3 Prioridad baja (escala y operación)

11. **Particionar y archivar.** `movements` y `audit_logs` crecen de forma
    indefinida. Considere particiones anuales o tablas de archivo.
12. **Réplica de lectura para reportes.** Separa la carga analítica de la
    operación.
13. **Pruebas automatizadas en CI.** MySQL 8.4 desechable, `00`–`05`,
    `checks-as-app.sql` y una restauración.
14. **Monitoreo.** Tamaño de tablas, consultas lentas, bloqueos, fallos de
    respaldo y espacio en disco.
15. **Retención y anonimización.** Defina cuánto tiempo se guardan documentos,
    nombres, teléfonos y correos.
16. **Documentar el procedimiento de restauración.** Simulacro mensual y acta.

---

## 9. Seguridad y privacidad

- No almacene contraseñas en texto plano; use Bcrypt o Argon2id.
- No exponga `users.password_hash` en reportes.
- No guarde fotos en `public/`; use una ruta privada.
- Cifre respaldos y guárdelos fuera del servidor.
- Restrinja el acceso de red a MySQL.
- Revise trimestralmente usuarios, roles y privilegios.
- Registre el acceso a datos personales en `audit_logs`.
- Aplique el principio de mínimo privilegio.

---

## 10. Retención y tamaño

- `movements` y `audit_logs` son las tablas de mayor crecimiento.
- Estime filas por día: entradas + salidas + auditoría + etiquetas.
- Planifique archivo o partición antes de superar varios millones de filas.
- Mantenga respaldos diarios y una copia fuera del servidor.
- RPO ≤ 24 h y RTO ≤ 4 h (RNF-08).

---

## 11. Limitaciones conocidas

- No se usa SQLite para el dominio.
- Las vistas usan un desplazamiento fijo de −05:00.
- `movement_corrections` no reescribe el movimiento; la aplicación debe
  resolver el valor efectivo.
- La restauración de triggers y procedimientos requiere privilegios altos.
- `gerdis_report` conserva lectura amplia por el diseño `INVOKER` de las vistas.
- `shift_closures` permite `UPDATE`; si se requiere inmutabilidad total, agregue
  un trigger.

---

## 12. Lista para el equipo de desarrollo

- [ ] Usar `gerdis_app` en `.env`, nunca `root`.
- [ ] Configurar `DB_TIMEZONE=+00:00`.
- [ ] No escribir `occurred_at` desde el navegador.
- [ ] Resolver la entrada abierta antes de una salida.
- [ ] Marcar anomalía y observación cuando corresponda.
- [ ] Registrar correcciones en `movement_corrections`, no con `UPDATE`.
- [ ] Registrar revisiones en `anomaly_reviews` o `pending_stay_reviews`.
- [ ] Usar las vistas para dashboard y reportes.
- [ ] No exponer `password_hash` ni tokens.
- [ ] Probar el flujo con `checks/checks-as-app.sql`.
- [ ] Ejecutar y guardar `05-checks.sql` antes de cada entrega.
- [ ] Probar una restauración antes de G4 y luego mensualmente.
