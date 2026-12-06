# Checklist de instalación y evidencia — GERDIS

**Base de datos:** `gerdis`
**Versión de MySQL:** ______
**Fecha:** ______
**Responsable:** ______
**Ambiente:** ______

Marque cada punto y adjunte la salida correspondiente.

---

## 1. Antes de ejecutar

- [ ] Modelo validado con el SENA en G2.
- [ ] Scripts revisados por dos personas.
- [ ] Respaldo de la base actual, si existe.
- [ ] Contraseñas disponibles fuera del repositorio.
- [ ] Ventana de mantenimiento acordada.
- [ ] Versión de MySQL confirmada: 8.4.
- [ ] Cliente `mysql`, `mysqldump`, PowerShell y PHP disponibles.
- [ ] Se confirmó que no se usará SQLite para el dominio.
- [ ] Se confirmó el estado de `SESSION_DRIVER`, `CACHE_STORE` y
      `QUEUE_CONNECTION` para decidir si se ejecuta
      `06-laravel-infrastructure.sql`.

---

## 2. Ejecución

- [ ] `00-create-database.sql` ejecutado sin error.
- [ ] `01-schema.sql` ejecutado sin error.
- [ ] `06-laravel-infrastructure.sql` ejecutado sin error.
- [ ] `02-reference-data.sql` ejecutado sin error.
- [ ] `03-app-users.sql` ejecutado sin error.
- [ ] `04-views.sql` ejecutado sin error.
- [ ] `05-checks.sql` ejecutado sin error.
- [ ] Se registró la salida de cada script.

Orden correcto:

```text
00 → 01 → 06 → 02 → 03 → 04 → 05
```

---

## 3. Verificación del esquema

- [ ] 22 tablas base.
- [ ] 14 tablas de dominio/soporte.
- [ ] 8 tablas de infraestructura.
- [ ] 10 vistas.
- [ ] 20 triggers.
- [ ] Charset `utf8mb4`.
- [ ] Collation `utf8mb4_0900_ai_ci`.
- [ ] Zona horaria de sesión `+00:00`.
- [ ] `05-checks.sql` muestra `PASS` en tablas, vistas y triggers.

Evidencia:

- [ ] Salida de `05-checks.sql` guardada en
      `docs/evidencias/mysql/checks.txt`.

---

## 4. Datos iniciales

- [ ] 2 porterías activas.
- [ ] 7 días de calendario.
- [ ] 6 días operativos.
- [ ] 1 Administrador activo.
- [ ] Administrador con `must_change_password = TRUE`.
- [ ] No hay datos personales reales ni datos de demostración.

Evidencia:

- [ ] Salida de la sección 9 y 10 de `05-checks.sql`.

---

## 5. Usuarios y permisos

- [ ] `gerdis_app` creado con contraseña personalizada.
- [ ] `gerdis_report` creado con contraseña personalizada.
- [ ] `gerdis_maint` creado con contraseña personalizada.
- [ ] `gerdis_app` no tiene privilegios peligrosos.
- [ ] `gerdis_app` no puede `UPDATE` ni `DELETE` en tablas históricas.
- [ ] `gerdis_app` puede `INSERT` en `movements`.
- [ ] `gerdis_app` puede `SELECT` en las vistas.
- [ ] `gerdis_report` es solo lectura.
- [ ] `gerdis_maint` se usa solo para mantenimiento.

Evidencia:

- [ ] `SHOW GRANTS` de los tres usuarios guardado en
      `docs/evidencias/mysql/grants.txt`.
- [ ] Salida de `checks/checks-as-app.sql`.

---

## 6. Prueba de inmutabilidad

- [ ] `DELETE movements` devuelve `DENEGADO`.
- [ ] `UPDATE movements` devuelve `DENEGADO`.
- [ ] `DELETE movement_corrections` devuelve `DENEGADO`.
- [ ] `UPDATE movement_corrections` devuelve `DENEGADO`.
- [ ] `DELETE anomaly_reviews` devuelve `DENEGADO`.
- [ ] `UPDATE anomaly_reviews` devuelve `DENEGADO`.
- [ ] `DELETE audit_logs` devuelve `DENEGADO`.
- [ ] `UPDATE audit_logs` devuelve `DENEGADO`.
- [ ] `DELETE label_prints` devuelve `DENEGADO`.
- [ ] `UPDATE label_prints` devuelve `DENEGADO`.
- [ ] `DELETE shift_closure_movements` devuelve `DENEGADO`.
- [ ] `UPDATE shift_closure_movements` devuelve `DENEGADO`.
- [ ] `DELETE pending_stay_reviews` devuelve `DENEGADO`.
- [ ] `UPDATE pending_stay_reviews` devuelve `DENEGADO`.
- [ ] `DELETE users`, `apprentices`, `devices` y `shift_closures` devuelve
      `DENEGADO`.
- [ ] Las operaciones permitidas devuelven `PERMITIDO`.

---

## 7. Integridad de movimientos

- [ ] Una ENTRADA no puede cerrar otro movimiento.
- [ ] Una SALIDA exige una ENTRADA existente.
- [ ] Una SALIDA debe ser del mismo equipo.
- [ ] Una ENTRADA no puede cerrarse dos veces.
- [ ] Una SALIDA no puede ser anterior a la ENTRADA.
- [ ] Una portería inactiva es rechazada.
- [ ] Un equipo inactivo no puede registrar ENTRADA.
- [ ] Un aprendiz inactivo no puede registrar ENTRADA.
- [ ] `ANOMALIA_SIN_SALIDA` exige observaciones.
- [ ] `barcode` cumple `GD-<serial>`.
- [ ] `occurred_at` se genera en UTC.

---

## 8. Cierre de jornada

- [ ] `business_date` es único.
- [ ] Un cierre `AUTOMATICO` tiene `closed_by = NULL`.
- [ ] Un cierre `MANUAL` exige usuario y motivo de al menos 10 caracteres.
- [ ] `pending_count` es coherente con `shift_closure_movements`.
- [ ] Los pendientes se ven en `vw_pending_stays`.
- [ ] Una salida posterior resuelve el pendiente.
- [ ] Una revisión registra `pending_stay_reviews`.

---

## 9. Vistas

- [ ] `vw_open_stays` devuelve entradas abiertas.
- [ ] `vw_device_custody` devuelve estados válidos.
- [ ] `vw_pending_stays` devuelve pendientes y estados.
- [ ] `vw_unreviewed_anomalies` devuelve anomalías sin revisar.
- [ ] `vw_daily_activity` agrupa por fecha de negocio.
- [ ] `vw_movement_history` muestra historial.
- [ ] `vw_audit_trail` muestra auditoría.
- [ ] `vw_label_history` muestra etiquetas.
- [ ] `vw_catalog_devices` muestra propietario.
- [ ] `vw_catalog_apprentices` muestra nombre completo.

---

## 10. Laravel

- [ ] `DB_CONNECTION=mysql`.
- [ ] `DB_DATABASE=gerdis`.
- [ ] `DB_USERNAME=gerdis_app`.
- [ ] `DB_CHARSET=utf8mb4`.
- [ ] `DB_COLLATION=utf8mb4_0900_ai_ci`.
- [ ] `DB_TIMEZONE=+00:00`.
- [ ] `config:clear` ejecutado.
- [ ] Lectura de prueba correcta.
- [ ] Escritura de prueba correcta.
- [ ] `php artisan migrate` no intenta recrear `users`, `cache` o `jobs`.
- [ ] No se usa `root` en la aplicación.

---

## 11. Respaldo y restauración

- [ ] Respaldo generado con `backup/backup.ps1`.
- [ ] Respaldo cifrado.
- [ ] Manifiesto con conteos y SHA-256 generado.
- [ ] Respaldo copiado a almacenamiento externo.
- [ ] Restauración probada en base temporal.
- [ ] Conteos restaurados coinciden con el manifiesto.
- [ ] Base temporal eliminada al terminar.
- [ ] RPO ≤ 24 h y RTO ≤ 4 h documentados.

Evidencia:

- [ ] `docs/evidencias/mysql/restore.md`.
- [ ] Manifiesto y hash del respaldo.

---

## 12. Después de ejecutar

- [ ] Acta de ejecución creada en `docs/evidencias/mysql/acta.md`.
- [ ] `docs/04-traceability.md` actualizado.
- [ ] Diccionario y ERD actualizados.
- [ ] Contraseñas de marcador cambiadas.
- [ ] Administrador obligado a cambiar contraseña.
- [ ] Privilegios revisados.
- [ ] Responsable y fecha registrados.

---

## 13. Firmas

| Rol | Nombre | Fecha | Firma |
| --- | --- | --- | --- |
| Ejecutor |  |  |  |
| Revisor 1 |  |  |  |
| Revisor 2 |  |  |  |
| Responsable SENA |  |  |  |
