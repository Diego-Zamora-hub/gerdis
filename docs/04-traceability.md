# Matriz de trazabilidad — GERDIS

**Estado:** Backlog v0.2; tareas asignadas por sprint, evidencias pendientes.
**Fuente de requisitos:** `01-spec.md` v3.1.
**Fuente de tareas:** `03-task.md` v0.2.
**Documentos de apoyo:** `05-frontend.md` (frontend), `06-database.md` (MySQL manual), `07-quality.md` (puertas `SG` y pruebas).
**Regla:** ningún requisito se considera implementado si no tiene tarea y evidencia de verificación.

---

## 1. Cómo se usa

1. Cada fila de la matriz representa una historia de usuario.
2. La columna `Tarea` se llena con `03-task.md`; la columna `Evidencia` se completa al ejecutar la tarea.
3. Una fila solo pasa a `Verificado` cuando la prueba automatizada o la evidencia manual está registrada.
4. Si cambia un requisito, se actualiza la spec y se revisa esta matriz antes de tocar el código.

## 2. Matriz principal

| US | RF | RN | RNF | CA | Tarea | Evidencia / prueba | Estado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| US-01 | RF-01 | RN-03, RN-05 | RNF-06 | 9 | T-040, T-021, T-022 | Pendiente | Pendiente |
| US-02 | RF-02, RF-04, RF-07 | RN-01, RN-06, RN-07, RN-09, RN-12, RN-18, RN-20, RN-21 | RNF-01, RNF-02 | 10 | T-044, T-052, T-023 | Pendiente | Pendiente |
| US-03 | RF-03, RF-04 | RN-02, RN-10, RN-12, RN-18, RN-20 | RNF-01, RNF-02 | 8 | T-044, T-023 | Pendiente | Pendiente |
| US-04 | RF-06 | RN-09 | RNF-01, RNF-04 | 8 | T-045, T-023 | Pendiente | Pendiente |
| US-05 | RF-05 | RN-13, RN-14 | RNF-04 | 7 | T-042, T-023 | Pendiente | Pendiente |
| US-06 | RF-08 | RN-01, RN-15, RN-22 | RNF-01 | 8 | T-046, T-023 | Pendiente | Pendiente |
| US-07 | RF-09 | RN-11, RN-20 | RNF-03, RNF-10 | 9 | T-047, T-024 | Pendiente | Pendiente |
| US-08 | RF-15 | RN-02 | RNF-01, RNF-04 | 8 | T-048, T-024 | Pendiente | Pendiente |
| US-09 | RF-10 | RN-02, RN-08, RN-15 | RNF-06, RNF-11 | 8 | T-048, T-024 | Pendiente | Pendiente |
| US-10 | RF-13 | RN-16 | RNF-01, RNF-04 | 9 | T-050, T-024 | Pendiente | Pendiente |
| US-11 | RF-12 | RN-04, RN-05, RN-19 | RNF-06 | 9 | T-041, T-024 | Pendiente | Pendiente |
| US-12 | RF-14 | RN-02 | RNF-07, RNF-10 | 7 | T-051, T-024 | Pendiente | Pendiente |
| US-13 | RF-16 | RN-08, RN-13, RN-14, RN-18, RN-22, RN-23 | RNF-06, RNF-11 | 8 | T-042, T-024 | Pendiente | Pendiente |
| US-14 | RF-17 | RN-09, RN-17 | RNF-06, RNF-12 | 7 | T-043, T-024 | Pendiente | Pendiente |
| US-15 | RF-09 | RN-11, RN-15, RN-22 | RNF-03, RNF-10 | 8 | T-049, T-024 | Pendiente | Pendiente |
| US-16 | RF-18 | RN-19 | RNF-06 | 7 | T-040, T-021, T-022 | Pendiente | Pendiente |
| US-17 | RF-19 | — | RNF-04, RNF-09 | 7 | T-016, T-020, T-023, T-024 | Pendiente | Pendiente |

**Total de criterios de aceptación:** 137.

## 3. Cobertura de requisitos

| Requisito | Historias que lo cubren | Estado |
| --- | --- | --- |
| RF-01 | US-01, US-16 | Pendiente |
| RF-02 | US-02 | Pendiente |
| RF-03 | US-03 | Pendiente |
| RF-04 | US-02, US-03, US-05 | Pendiente |
| RF-05 | US-05 | Pendiente |
| RF-06 | US-04 | Pendiente |
| RF-07 | US-02 | Pendiente |
| RF-08 | US-06 | Pendiente |
| RF-09 | US-07, US-15 | Pendiente |
| RF-10 | US-09 | Pendiente |
| RF-11 | Todas | Pendiente |
| RF-12 | US-11 | Pendiente |
| RF-13 | US-10 | Pendiente |
| RF-14 | US-12 | Pendiente |
| RF-15 | US-08 | Pendiente |
| RF-16 | US-13 | Pendiente |
| RF-17 | US-14 | Pendiente |
| RF-18 | US-16 | Pendiente |
| RF-19 | US-17 | Pendiente |

### 3.1 Requisitos transversales

Estos requisitos no pertenecen a una sola historia, pero deben verificarse en el alcance indicado.

| Requisito | Historias / alcance | Tareas | Estado |
| --- | --- | --- | --- |
| `RNF-01` | Todas las de operación | T-002, T-061 | Pendiente |
| `RNF-02` | US-02, US-03 | T-061 | Pendiente |
| `RNF-03` | US-07, US-15 | T-070 | Pendiente |
| `RNF-05` | US-15 (continuidad del cierre y recuperación sin pérdida) | T-049, T-065 | Pendiente |
| `RNF-07` | US-12 | T-033, T-051 | Pendiente |
| `RNF-08` | US-12, US-15 (retención y respaldo) | T-034, T-065 | Pendiente |
| `RNF-09` | Todas las historias con interfaz | T-018, T-026, T-063 | Pendiente |
| `RNF-10` | US-07, US-12 | T-064 | Pendiente |
| `RNF-11` | Todas | T-060, T-071 | Pendiente |
| `RNF-12` | US-02, US-14 | T-052 | Pendiente |
| `RNF-13` | Todas las historias con interfaz | T-026 | Pendiente |
| `RNF-14` | US-02, US-03, US-10, US-15 | T-035 | Pendiente |
| `RNF-15` | US-07, US-10 | T-061 | Pendiente |

### 3.2 Tareas transversales

| Bloque | Sprint | Tareas | Alcance |
| --- | --- | --- | --- |
| Control y baseline | `S-00` | T-001 a T-005 | Inventario, presupuesto, revisión visual, assets y enmienda constitucional |
| Fundación del frontend | `S-01` | T-010 a T-018 | Tokens, CSS, componentes, iconos, fuentes, JS, marca y accesibilidad |
| MySQL manual | `S-04` | T-030 a T-037 | Esquema, datos, permisos, respaldo, conexión y evidencia |
| Calidad | `S-09` | T-060 a T-066 | Pruebas, carga, seguridad, accesibilidad, observabilidad y usabilidad |

## 4. Criterios de verificación

- [x] Toda `US` tiene al menos una tarea asignada.
- [x] Toda tarea de interfaz tiene un checkpoint de revisión con el usuario.
- [ ] Toda `US` tiene al menos un `CA` ejecutado.
- [ ] Todo `RF` tiene al menos una `US` asociada.
- [ ] Todo `RN` tiene una prueba o una validación en el sistema.
- [ ] Todo `RNF` tiene una medición registrada.
- [ ] No existe eliminación de movimientos ni de auditoría.
- [ ] Las pruebas de rendimiento alcanzan el umbral de `RNF-01`.
- [ ] La restauración de respaldo se probó (`RNF-08`).
- [ ] Las historias `US-13` a `US-17` están cubiertas por al menos una prueba.
- [ ] El frontend final no contiene Bootstrap, Tailwind, emojis ni assets raster de marca (`05-frontend.md`).
- [ ] Cada sprint cerró con un resultado válido de `SG` (`07-quality.md`).
- [ ] La implementación manual de MySQL dejó acta y `SHOW GRANTS` (`06-database.md`).

## 5. Registro de evidencias

| Fecha | Requisito | Tipo de evidencia | Ubicación | Resultado |
| --- | --- | --- | --- | --- |
| — | — | — | — | — |
