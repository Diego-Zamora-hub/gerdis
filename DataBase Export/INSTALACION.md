# Instalación de la base de datos GERDIS

**Motor:** MySQL 8.4
**Base de datos:** `gerdis`
**Charset:** `utf8mb4`
**Collation:** `utf8mb4_0900_ai_ci`
**Zona horaria:** UTC (`+00:00`)

Esta guía describe la instalación manual y controlada. No automatice la
ejecución en producción sin revisión y evidencia.

---

## 1. Antes de empezar

### 1.1 Verifique las herramientas

```powershell
mysql --version
mysqldump --version
php --version
$PSVersionTable.PSVersion
```

Debe ver MySQL 8.4, `mysqldump` 8.4, PHP 8.3 o superior y PowerShell 5.1 o 7.x.

### 1.2 Verifique el servidor

```powershell
mysql -h 127.0.0.1 -P 3306 -u root -p -e "SELECT VERSION(), @@character_set_server, @@collation_server, @@global.time_zone;"
```

Requisitos:

- Versión 8.4.
- `utf8mb4` disponible.
- La sesión de los scripts se fija en `+00:00`; no es obligatorio cargar las
  tablas de zonas horarias con nombre.

### 1.3 Reglas de seguridad

- No escriba contraseñas en el repositorio.
- Use `.env` o el gestor de secretos.
- Use un usuario administrador solo para la instalación.
- La aplicación debe conectarse con `gerdis_app`, no con `root`.
- El Administrador inicial debe cambiar su contraseña en el primer ingreso.

---

## 2. Respaldo previo

Si ya existe una base `gerdis`, respáldela antes de ejecutar cualquier script:

```powershell
mysqldump -u root -p --single-transaction --routines --triggers --events `
  --default-character-set=utf8mb4 --result-file=gerdis_backup_previa.sql gerdis
```

Guarde el archivo fuera del servidor. Si la base no existe, continúe.

---

## 3. Ejecución guiada

Desde la carpeta `scripts` de este paquete:

```powershell
powershell -ExecutionPolicy Bypass -File .\apply-all.ps1 `
  -MySqlBin "C:\laragon\bin\mysql\mysql-8.4.3-winx64\bin\mysql.exe" `
  -PhpBin "C:\laragon\bin\php\php.exe" `
  -Server 127.0.0.1 -Port 3306 -User root
```

El script solicita:

1. Contraseña de MySQL del usuario administrador.
2. Contraseña para `gerdis_app`.
3. Contraseña para `gerdis_report`.
4. Contraseña para `gerdis_maint`.
5. Contraseña temporal del Administrador.

Reglas:

- Las contraseñas de base de datos deben tener al menos 12 caracteres.
- La contraseña del Administrador debe tener al menos 12 caracteres.
- Las contraseñas no se escriben en archivos del repositorio.
- El hash del Administrador se genera con PHP (`PASSWORD_BCRYPT`).

Parámetros útiles:

| Parámetro | Uso |
| --- | --- |
| `-SkipAdmin` | No crea el Administrador inicial. |
| `-SkipChecks` | Omite `05-checks.sql`. |
| `-AppPassword` | Contraseña de `gerdis_app` sin prompt. |
| `-ReportPassword` | Contraseña de `gerdis_report` sin prompt. |
| `-MaintenancePassword` | Contraseña de `gerdis_maint` sin prompt. |
| `-AdminPassword` | Contraseña temporal del Administrador sin prompt. |
| `-AdminEmail` | Correo del Administrador (por defecto `admin@sena.edu.co`). |
| `-AdminName` | Nombre visible del Administrador. |

> Pasar contraseñas por parámetro puede dejarlas en el historial de PowerShell.
> Úselo solo en automatización controlada.

---

## 4. Ejecución manual

Si prefiere ejecutar script por script:

```powershell
mysql -u root -p --default-character-set=utf8mb4 < 00-create-database.sql
mysql -u root -p --default-character-set=utf8mb4 < 01-schema.sql
mysql -u root -p --default-character-set=utf8mb4 < 06-laravel-infrastructure.sql
```

Para `02-reference-data.sql`, cree primero el Administrador de forma segura:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\create-initial-admin.ps1 `
  -MySqlBin "C:\ruta\a\mysql.exe" `
  -PhpBin "C:\ruta\a\php.exe" `
  -Server 127.0.0.1 -Port 3306 -User root
```

Luego cargue los datos de referencia:

```powershell
mysql -u root -p --default-character-set=utf8mb4 < 02-reference-data.sql
```

Para `03-app-users.sql`, pase las contraseñas en una sesión de `mysql`:

```sql
SET @app_password = '...';
SET @report_password = '...';
SET @maintenance_password = '...';
SOURCE 03-app-users.sql;
```

Finalmente:

```powershell
mysql -u root -p --default-character-set=utf8mb4 < 04-views.sql
mysql -u root -p --default-character-set=utf8mb4 < 05-checks.sql
```

---

## 5. Verificación

### 5.1 Conteos esperados

| Elemento | Esperado |
| --- | ---: |
| Tablas base | 22 |
| Tablas de dominio/soporte | 14 |
| Tablas de infraestructura | 8 |
| Vistas | 10 |
| Triggers | 20 |
| Porterías activas | 2 |
| Días de calendario | 7 |
| Días operativos | 6 |
| Administradores activos | 1 |

`05-checks.sql` muestra `PASS` cuando el valor coincide.

### 5.2 Prueba de inmutabilidad

```powershell
mysql -u root -p --default-character-set=utf8mb4 < checks/00-create-permission-procedure.sql
mysql -u gerdis_app -p gerdis < checks/checks-as-app.sql
```

Resultado esperado:

- `DELETE`/`UPDATE` sobre `movements`, `movement_corrections`,
  `anomaly_reviews`, `audit_logs`, `label_prints`,
  `shift_closure_movements`, `pending_stay_reviews`, `users`, `apprentices`,
  `devices` y `shift_closures`: `DENEGADO`.
- `SELECT` y las operaciones permitidas: `PERMITIDO`.

### 5.3 Prueba de conexión de la aplicación

```powershell
mysql -u gerdis_app -p gerdis -e "SELECT COUNT(*) AS movimientos FROM movements;"
```

Debe responder sin error. No use `root` para esta prueba.

---

## 6. Conexión de Laravel

Configure `.env`:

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

`config/database.php` debe tener:

```php
'charset' => env('DB_CHARSET', 'utf8mb4'),
'collation' => env('DB_COLLATION', 'utf8mb4_0900_ai_ci'),
'timezone' => env('DB_TIMEZONE', '+00:00'),
```

Si usa Docker/Sail, el servicio MySQL debe arrancar con zona horaria UTC. En
`compose.yaml` puede usar:

```yaml
environment:
  MYSQL_EXTRA_OPTIONS: "${MYSQL_EXTRA_OPTIONS:---default-time-zone=+00:00}"
```

Después de cambiar variables de entorno:

```powershell
php artisan config:clear
php artisan cache:clear
```

No ejecute `php artisan migrate` para las tablas de dominio. El esquema se
gestiona con estos scripts. Las tres migraciones base de Laravel ya están
marcadas en la tabla `migrations` por `06-laravel-infrastructure.sql`.

---

## 7. Respaldo y restauración

### 7.1 Respaldo

```powershell
.\backup\backup.ps1 `
  -MysqlDumpBin "C:\ruta\a\mysqldump.exe" `
  -MySqlClient "C:\ruta\a\mysql.exe" `
  -Server 127.0.0.1 -Port 3306 -User gerdis_maint
```

El script:

- Genera un dump consistente con `--single-transaction`.
- Incluye rutinas, triggers y eventos.
- Comprime con gzip.
- Cifra con AES-256-CBC y PBKDF2-SHA256.
- Crea un manifiesto con conteos y SHA-256.
- Elimina temporales.

Copie el `.sql.gz.enc` y el `.manifest.json` a un almacenamiento externo.

### 7.2 Restauración de prueba

```powershell
.\backup\restore.ps1 `
  -BackupFile .\backup\output\gerdis_20261206_120000.sql.gz.enc `
  -MySqlBin "C:\ruta\a\mysql.exe" `
  -Server 127.0.0.1 -Port 3306 -User root
```

El script restaura en `gerdis_restore_test`, nunca sobre producción, y compara
los conteos con el manifiesto.

Elimine la base temporal al terminar:

```sql
DROP DATABASE gerdis_restore_test;
```

---

## 8. Evidencia

Guarde en `docs/evidencias/mysql/`:

- Salida completa de `05-checks.sql`.
- `SHOW GRANTS` de los tres usuarios.
- Resultado de `checks-as-app.sql`.
- Manifiesto y hash del respaldo.
- Resultado de la restauración.
- Acta con fecha, responsable, versión de MySQL y cambios aplicados.

Use `CHECKLIST.md` como plantilla.

---

## 9. Errores comunes

### `ERROR 1045 (28000): Access denied`

Usuario o contraseña incorrectos, o el usuario no tiene permiso desde el host.
Verifique `-h`, `-P`, `-u` y el host del usuario (`'usuario'@'%'`).

### `ERROR 1142 (42000): DELETE command denied`

Es el comportamiento esperado en las tablas históricas. Significa que los
privilegios y triggers están protegiendo la historia.

### `ERROR 1064` cerca de `DELIMITER`

El cliente `mysql` debe ejecutar el archivo completo; no copie bloques con
`DELIMITER` en herramientas que no lo soportan. Use el cliente oficial.

### `ERROR 3823` o `ERROR 3818`

Son errores de versiones anteriores del esquema y ya están corregidos. Si
aparecen, verifique que está usando los scripts de este paquete y no una copia
antigua.

### `ERROR 1290` al respaldar

`mysqldump` necesita permisos suficientes. Use `gerdis_maint` o `root` para el
respaldo, no `gerdis_app`. El respaldo incluye `--routines`, por lo que el
usuario también requiere el privilegio global `SHOW_ROUTINE`; `03-app-users.sql`
ya lo concede a `gerdis_maint` (no forma parte de `ALL PRIVILEGES`).

### Las vistas no devuelven datos para `gerdis_report`

Las vistas son `SQL SECURITY INVOKER`. El usuario necesita `SELECT` sobre las
tablas base. `03-app-users.sql` ya lo concede.

### La hora no coincide con Colombia

Verifique que Laravel tenga `DB_TIMEZONE=+00:00` y que las vistas se consulten
con la lógica de `-05:00`. No cambie la zona horaria de la sesión a
`America/Bogota` para escribir: las marcas deben quedar en UTC.

### `php artisan migrate` intenta crear `users`, `cache` o `jobs`

Ejecute `06-laravel-infrastructure.sql`; marca las tres migraciones base como
ejecutadas. Si ya ejecutó `migrate`, revise la tabla `migrations`.

### El Administrador no se creó

`02-reference-data.sql` no crea el Administrador si no recibe
`@admin_password_hash`. Use `scripts/create-initial-admin.ps1` o pase la
variable en la sesión de `mysql`.

---

## 10. Reversión

En un entorno de prueba:

```sql
DROP DATABASE gerdis;
```

En producción:

1. No elimine la base sin respaldo verificado.
2. Restaure el respaldo previo en una base temporal.
3. Verifique conteos y aplicaciones.
4. Coordine la ventana de mantenimiento.
5. Documente el cambio y la causa.

---

## 11. Notas finales

- Los scripts son idempotentes en su creación inicial (`CREATE TABLE IF NOT
  EXISTS`, `INSERT ... ON DUPLICATE KEY UPDATE`).
- No edite un script ya ejecutado en producción; cree uno nuevo y versionado.
- Mantenga el diccionario y el ERD actualizados.
- Revise `GUIA-BASE-DE-DATOS.md` para el uso funcional y las mejoras.
