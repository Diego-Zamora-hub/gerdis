# Calidad y puertas de sprint — GERDIS

**Producto:** Gestión y Registro de Dispositivos del SENA
**Versión:** 0.2
**Estado:** Vigente para G3
**Fecha:** 2026-11-01
**Documento rector:** `00-constitution.md` v1.2
**Especificación:** `01-spec.md` v3.1
**Plan técnico:** `02-plan.md` v0.2
**Backlog:** `03-task.md` v0.3

**Propósito:** definir cómo se trabaja por sprints, qué significa una tarea atómica y cuándo el sistema aprueba un sprint. El backlog (`03-task.md`) solo contiene tareas; las reglas de aprobación viven aquí.

| Versión | Fecha | Cambio |
| --- | --- | --- |
| 0.1 | 2026-11-01 | Puertas `SG`, atomicidad, pruebas, CI y cobertura |
| 0.2 | 2026-11-01 | Se alinea `Hecha` con la puerta, se añaden excepciones por sprint (§3.2), se fija GitHub Actions como proveedor de CI y se documenta la ejecución local del gate |

---

## 1. Modelo de sprint

- Cada sprint tiene un objetivo único y un conjunto cerrado de tareas atómicas.
- Un sprint no mezcla frontend, backend y base de datos salvo que sea inevitable; si ocurre, se divide.
- La duración objetivo es de una a dos semanas.
- Al inicio se congela el alcance; un cambio entra al siguiente sprint.
- Al cierre se ejecuta la puerta `SG-xx` y se registra el resultado.

| Sprint | Objetivo | Gate |
| --- | --- | --- |
| S-00 | Baseline, presupuesto y control | SG-00 |
| S-01 | Fundación del frontend con CSS propio | SG-01 |
| S-02 | Pantallas operativas | SG-02 |
| S-03 | Pantallas administrativas y cierre visual | SG-03 |
| S-04 | MySQL manual | SG-04 |
| S-05 | Autenticación y usuarios | SG-05 |
| S-06 | Catálogos, movimientos y evidencia | SG-06 |
| S-07 | Anomalías, dashboard e historial | SG-07 |
| S-08 | Cierre, reportes y auditoría | SG-08 |
| S-09 | Calidad, carga y accesibilidad | SG-09 |
| S-10 | Despliegue y entrega | SG-10 |

---

## 2. Tareas atómicas

Una tarea es atómica cuando cumple todo esto:

1. Produce un cambio verificable y reversible.
2. Tiene una sola responsabilidad; no mezcla capas ni pantallas.
3. Se puede probar de forma aislada.
4. No depende de una tarea no cerrada.
5. Cabe en un pull request revisable.
6. Deja evidencia clara de qué cambió y cómo se probó.

Si una tarea no se puede probar sola, se divide. Si una tarea toca más de una capa, se separa en frontend, backend y base de datos.

---

## 3. Puerta de sprint `SG-xx`

Una tarea llega a `Hecha` cuando su verificación pasa y su evidencia está registrada; no espera a la puerta. La puerta se aprueba después, cuando **todas** estas condiciones se cumplen:

- [ ] Todas las tareas del sprint están en `Hecha`.
- [ ] Las pruebas unitarias nuevas pasan.
- [ ] Las pruebas de feature o integración del alcance pasan.
- [ ] La suite completa sigue en verde.
- [ ] La cobertura del dominio no baja del 70%.
- [ ] El lint y el análisis estático pasan.
- [ ] El build de producción se genera sin errores.
- [ ] Lighthouse cumple el presupuesto de `05-frontend.md` (sprints con interfaz).
- [ ] No hay Bootstrap, Tailwind, emojis ni assets raster de marca (desde S-01).
- [ ] La evidencia está registrada en `04-traceability.md`.
- [ ] Si hay interfaz, existe un `RV` aprobado por el usuario.
- [ ] No quedan bloqueos ni decisiones pendientes que afecten el sprint.

### 3.1 Aprobación automática

El pipeline `sprint-gate` ejecuta las verificaciones y publica un resultado:

| Resultado | Significado |
| --- | --- |
| `SG aprobado` | Todas las verificaciones automáticas pasan y no hay UI pendiente |
| `SG aprobado con RV` | Verificaciones automáticas y aprobación visual completas |
| `SG bloqueado` | Falla una prueba, el presupuesto o falta evidencia |
| `SG en revisión UI` | Todo pasa, pero falta la aprobación del usuario |

El resultado se copia en el registro de `03-task.md` §15. Un sprint no se cierra con tareas pendientes.

---

## 4. Pruebas por tipo de tarea

| Tipo | Prueba mínima | Herramienta |
| --- | --- | --- |
| Regla de negocio | Unitaria, con casos límite | PHPUnit |
| Endpoint o controlador | Feature: petición, validación, autorización y respuesta | PHPUnit |
| Persistencia | Integración contra MySQL desechable | PHPUnit + MySQL |
| Seguridad | Prueba de acceso denegado y de auditoría | PHPUnit |
| Frontend | Lighthouse, teclado y revisión visual | Lighthouse CI + revisión |
| Base de datos manual | `05-checks.sql`, `SHOW GRANTS` y restauración | Scripts + acta |
| Rendimiento | 500 escaneos y 50 concurrentes | k6 o JMeter |
| Accesibilidad | axe y prueba manual | axe + revisión |
| Usabilidad | 5 vigilantes y SUS ≥ 75 | Sesión guiada |

### 4.1 Reglas críticas con prueba obligatoria

- La hora oficial la asigna el sistema.
- Un movimiento no se elimina ni se actualiza.
- Una salida cierra exactamente una entrada abierta.
- Un doble escaneo en 5 segundos no duplica.
- El último Administrador no se desactiva.
- Un Vigilante no accede a funciones administrativas.
- El cierre de jornada es idempotente.
- Las contraseñas nunca aparecen en la auditoría.

---

## 5. Pipeline de CI

Orden mínimo:

1. Instalar dependencias (`composer install`, `npm ci`).
2. Ejecutar lint y análisis estático.
3. Ejecutar pruebas unitarias y de feature.
4. Levantar MySQL 8.4 y ejecutar pruebas de integración.
5. Compilar assets de producción.
6. Ejecutar Lighthouse CI y las guardas de frontend.
7. Publicar reportes y artefactos.
8. Ejecutar `sprint-gate`.

El pipeline no despliega si `sprint-gate` queda bloqueado. El despliegue solo ocurre desde la rama principal o una etiqueta aprobada.

---

## 6. Cobertura y calidad

- Cobertura mínima del dominio: 70%.
- Las reglas críticas de la sección 4.1 deben tener prueba explícita, aunque la cobertura global sea mayor.
- No se acepta bajar la cobertura sin justificación aprobada.
- El código nuevo no puede introducir errores de lint.
- Las consultas deben ser parametrizadas; no se acepta SQL concatenado con datos de entrada.
- Las acciones sensibles deben registrar auditoría.

---

## 7. Evidencia

Cada sprint deja una carpeta:

```
docs/evidencias/sprints/S-xx/
  resumen.md
  pruebas.txt
  cobertura.txt
  lighthouse.json
  aprobacion-ui.md
```

- `resumen.md`: qué se hizo, qué no y riesgos.
- `pruebas.txt`: salida de la suite.
- `cobertura.txt`: reporte de cobertura.
- `lighthouse.json`: reporte de las rutas de interfaz.
- `aprobacion-ui.md`: checkpoints `RV` y decisión del usuario.

La evidencia se enlaza desde `04-traceability.md`.

---

## 8. Definición de terminado

- [ ] Los criterios de aceptación de la historia pasan.
- [ ] Existe prueba automatizada o evidencia manual verificable.
- [ ] Lighthouse no baja del presupuesto.
- [ ] No hay emojis, assets raster de marca ni CSS de Bootstrap en la entrega.
- [ ] La interfaz fue revisada y aprobada por el usuario cuando aplica.
- [ ] La documentación afectada está actualizada.
- [ ] La tarea quedó registrada en `04-traceability.md`.

---

## 9. Registro de aprobación de sprint

Este registro es la fuente de verdad de la aprobación. `03-task.md` §15 solo refleja el estado resumido.

| Sprint | Gate | Pruebas | Cobertura | UI | Evidencia | Resultado | Fecha |
| --- | --- | --- | --- | --- | --- | --- | --- |
| S-00 | SG-00 | Pendiente | — | N/A | — | Pendiente | — |
| S-01 | SG-01 | Pendiente | — | Pendiente | — | Pendiente | — |
| S-02 | SG-02 | Pendiente | — | Pendiente | — | Pendiente | — |
| S-03 | SG-03 | Pendiente | — | Pendiente | — | Pendiente | — |
| S-04 | SG-04 | Pendiente | — | N/A | — | Pendiente | — |
| S-05 | SG-05 | Pendiente | — | N/A | — | Pendiente | — |
| S-06 | SG-06 | Pendiente | — | N/A | — | Pendiente | — |
| S-07 | SG-07 | Pendiente | — | N/A | — | Pendiente | — |
| S-08 | SG-08 | Pendiente | — | N/A | — | Pendiente | — |
| S-09 | SG-09 | Pendiente | — | Pendiente | — | Pendiente | — |
| S-10 | SG-10 | Pendiente | — | N/A | — | Pendiente | — |

---

## 10. Riesgos de ejecución

| ID | Riesgo | Mitigación |
| --- | --- | --- |
| `RT-01` | Retirar Bootstrap cambie el aspecto del prototipo | Migración por pantalla, con revisión `RV` y comparación visual |
| `RT-02` | El usuario no esté disponible para revisar | La tarea queda en `En revisión UI`; no se asume aprobación |
| `RT-03` | Driver.js exceda el presupuesto de JS | Se conserva la capacidad de `US-17`; se optimiza la carga bajo demanda, el CSS y el peso del tour sin eliminarla |
| `RT-04` | El esquema manual diverja del plan | `05-checks.sql`, diccionario y revisión en G2 |
| `RT-05` | MySQL manual tenga errores de permisos | Prueba de `DELETE`/`UPDATE` y `SHOW GRANTS` en T-033 |
| `RT-06` | La enmienda v1.2 no se apruebe | T-015 queda bloqueada; el prototipo sigue con Bootstrap hasta decisión |
| `RT-07` | El frontend se vuelva genérico | Checklist de identidad y aprobación visual obligatoria |
| `RT-08` | Cambios de rendimiento no medidos | Lighthouse CI y presupuesto de `05-frontend.md` |

---

## 11. Decisiones que bloquean sprints

| ID | Pregunta | Recomendación | Responsable | Sprint |
| --- | --- | --- | --- | --- |
| `DT-01` | ¿Se aprueba retirar Bootstrap de la constitución? | Sí, enmienda v1.2 | Usuario / equipo | S-00 |
| `DT-09` | ¿Qué proveedor de CI se usa? | GitHub Actions si el repositorio está en GitHub | Equipo | S-00 |
