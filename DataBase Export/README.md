# GERDIS — Paquete de base de datos MySQL

**Producto:** Gestión y Registro de Dispositivos del SENA
**Motor:** MySQL 8.4
**Charset:** `utf8mb4`
**Collation:** `utf8mb4_0900_ai_ci`
**Zona horaria:** UTC (`+00:00`)
**Estado:** paquete validado sobre MySQL 8.4.3

---

## 1. Qué contiene este paquete

Este paquete es una copia autocontenida y entregable de la implementación
manual de la base de datos de GERDIS. Permite crear el esquema desde cero,
cargar los datos iniciales, crear los usuarios de base de datos, consultar las
vistas, validar el resultado, respaldar y restaurar.

La fuente de verdad del proyecto sigue siendo `database/manual/`. Este paquete
se genera a partir de ella para entrega, revisión y despliegue.

| Archivo / carpeta | Contenido |
| --- | --- |
| `README.md` | Este índice y guía rápida. |
| `INSTALACION.md` | Instalación paso a paso, variables, verificación y errores comunes. |
| `GUIA-BASE-DE-DATOS.md` | Para qué sirve la base, cómo se usa en los flujos y mejoras recomendadas. |
| `CHECKLIST.md` | Lista de verificación de ejecución y evidencia. |
| `EVIDENCIA-VALIDACION.md` | Resultados de la validación realizada sobre MySQL 8.4.3. |
| `00-create-database.sql` | Crea `gerdis`, charset, collation y sesión UTC. |
| `01-schema.sql` | 14 tablas de dominio/soporte, claves, `CHECK`, índices y 20 triggers. |
| `02-reference-data.sql` | Porterías, calendario operativo y Administrador inicial. |
| `03-app-users.sql` | Usuarios `gerdis_app`, `gerdis_report`, `gerdis_maint` y permisos. |
| `04-views.sql` | 10 vistas de consulta, dashboard y reportes. |
| `05-checks.sql` | Validación integral del esquema y los datos. |
| `06-laravel-infrastructure.sql` | 8 tablas de infraestructura de Laravel. |
| `backup/` | Respaldo cifrado, restauración y utilidades comunes. |
| `scripts/` | Instalación guiada y creación segura del Administrador. |
| `checks/` | Prueba real de inmutabilidad con el usuario de aplicación. |
| `dictionary/data-dictionary.md` | Diccionario completo de las 22 tablas y 10 vistas. |
| `erd/` | Diagramas Mermaid y SVG de dominio e infraestructura. |

**Resumen del modelo:** 22 tablas base (14 de dominio/soporte + 8 de
infraestructura), 10 vistas, 20 triggers y 3 usuarios de base de datos.

---

## 2. Inicio rápido

### 2.1 Requisitos

- MySQL Server 8.4 y cliente `mysql`.
- `mysqldump` para respaldos.
- PowerShell 5.1 o 7.x.
- PHP 8.3 para generar el hash Bcrypt del Administrador inicial.

### 2.2 Instalación guiada

Desde la carpeta `scripts` de este paquete:

```powershell
powershell -ExecutionPolicy Bypass -File .\apply-all.ps1 `
  -MySqlBin "C:\ruta\a\mysql.exe" `
  -PhpBin "C:\ruta\a\php.exe" `
  -Server 127.0.0.1 -Port 3306 -User root
```

El script solicita las contraseñas, genera el hash del Administrador y ejecuta
los scripts en el orden correcto.

### 2.3 Instalación manual

```powershell
mysql -u root -p --default-character-set=utf8mb4 < 00-create-database.sql
mysql -u root -p --default-character-set=utf8mb4 < 01-schema.sql
mysql -u root -p --default-character-set=utf8mb4 < 06-laravel-infrastructure.sql
mysql -u root -p --default-character-set=utf8mb4 < 02-reference-data.sql
mysql -u root -p --default-character-set=utf8mb4 < 03-app-users.sql
mysql -u root -p --default-character-set=utf8mb4 < 04-views.sql
mysql -u root -p --default-character-set=utf8mb4 < 05-checks.sql
```

> `02-reference-data.sql` necesita `@admin_password_hash` para crear el
> Administrador. Use `scripts/create-initial-admin.ps1` o pase la variable en
> una sesión de `mysql`.

### 2.4 Verificación

```powershell
mysql -u root -p --default-character-set=utf8mb4 < checks/00-create-permission-procedure.sql
mysql -u gerdis_app -p gerdis < checks/checks-as-app.sql
```

Todas las operaciones de `UPDATE`/`DELETE` sobre tablas históricas deben
devolver `DENEGADO`.

---

## 3. Orden de ejecución

1. `00-create-database.sql`
2. `01-schema.sql`
3. `06-laravel-infrastructure.sql`
4. `02-reference-data.sql`
5. `03-app-users.sql`
6. `04-views.sql`
7. `05-checks.sql`
8. `backup/backup.ps1`
9. `backup/restore.ps1`
10. `checks/00-create-permission-procedure.sql`
11. `checks/checks-as-app.sql`

El orden importa: `03-app-users.sql` concede permisos sobre tablas que deben
existir; `04-views.sql` concede permisos sobre las vistas; `05-checks.sql`
valida todo.

---

## 4. Seguridad

- No escriba contraseñas reales en este paquete ni en el repositorio.
- Cambie los marcadores `CHANGE_ME_*` antes de producción.
- Use `.env` o el gestor de secretos del SENA.
- El Administrador inicial debe cambiar la contraseña en el primer ingreso.
- Cifre los respaldos y guárdelos fuera del servidor de base de datos.
- No use `gerdis_maint` para la aplicación.
- Revise los privilegios de `gerdis_report`: las vistas son `INVOKER` y el
  usuario conserva lectura sobre las tablas base.

---

## 5. Documentación relacionada

- `INSTALACION.md`: procedimiento detallado.
- `GUIA-BASE-DE-DATOS.md`: propósito, flujos de uso y mejoras.
- `dictionary/data-dictionary.md`: todas las columnas y restricciones.
- `erd/gerdis.svg` y `erd/gerdis-infra.svg`: diagramas.
- `docs/06-database.md` del repositorio: decisión y procedimiento oficial.
- `docs/02-plan.md` §3: modelo físico base.

---

## 6. Estado de validación

La validación completa se ejecutó sobre MySQL 8.4.3 con resultados `PASS` en:

- 22 tablas base.
- 10 vistas.
- 20 triggers.
- 2 porterías, 7 días de calendario, 6 días operativos y 1 Administrador.
- Privilegios mínimos de `gerdis_app` y ausencia de privilegios peligrosos.
- Integridad de movimientos, barcodes, anomalías y cierres.
- Prueba de inmutabilidad con `gerdis_app`.

El detalle está en `EVIDENCIA-VALIDACION.md`.
