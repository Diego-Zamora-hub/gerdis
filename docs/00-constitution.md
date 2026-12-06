# Constitución del proyecto — GERDIS

**Producto:** Gestión y Registro de Dispositivos del SENA
**Versión:** 1.2
**Estado:** Vigente
**Fecha de ratificación:** 2026-10-25
**Última revisión:** 2026-11-01 (enmienda 1.2)
**Método:** Spec-Driven Development (SDD)
**Documento raíz:** este documento prevalece sobre cualquier otro artefacto del proyecto.

---

## 1. Propósito y autoridad

Esta constitución define los principios no negociables que gobiernan el diseño, la implementación, el despliegue y la evolución de **GERDIS**, un sistema web cliente-servidor para controlar el ingreso y la salida de equipos de cómputo en el SENA Centro de Comercio y Servicios (Regional Tolima).

Su función es resolver conflictos antes de que lleguen al código. Cuando dos documentos o una decisión técnica se contradicen, se aplica este orden de prevalencia:

1. Constitución del proyecto.
2. Especificación funcional (`01-spec.md`).
3. Plan técnico (`02-plan.md`).
4. Tareas (`03-task.md`).
5. Código y configuración.

Si el código contradice la especificación, el código es el que está mal. Si la especificación contradice la constitución, se detiene el trabajo y se tramita una enmienda (§7).

---

## 2. Principios

### P1. La especificación manda

Ningún cambio de comportamiento se implementa sin actualizar primero la especificación, sus reglas de negocio y sus criterios de aceptación. No se aceptan funcionalidades "que aparecieron" en el código sin trazabilidad.

### P2. Trazabilidad total

Todo requisito (`RF-xx`, `RNF-xx`, `RN-xx`) debe estar vinculado a al menos una historia de usuario (`US-xx`), un criterio de aceptación (`CA-xx.y`), una tarea (`T-xxx`) y una prueba o evidencia de verificación. La matriz vive en `04-traceability.md`.

### P3. Agilidad en portería

El registro de entrada o salida no debe superar los **3 segundos** en el percentil 95 (`RNF-01`). Si el lector de código de barras falla, el sistema debe ofrecer de inmediato la búsqueda manual por serial, documento o nombre (`RF-06`) sin bloquear la fila.

### P4. Inmutabilidad y corrección auditada

Los movimientos de entrada y salida **no se eliminan nunca**, ni por el Administrador. Las correcciones se realizan únicamente mediante el módulo de edición restringida (`RF-10`), que conserva los valores anteriores, registra el motivo y genera una traza de auditoría. La prohibición se aplica también a nivel de base de datos: el usuario de aplicación no tiene permiso `DELETE` ni `UPDATE` sobre `movements`, `audit_logs`, `movement_corrections`, `anomaly_reviews`, `label_prints` ni `shift_closure_movements`.

### P5. Persistencia y despliegue reproducible

La base de datos MySQL debe vivir en volúmenes persistentes del host. El despliegue se realiza con Docker Compose en Ubuntu Server 24.04. Un reinicio o la recreación de contenedores no puede provocar pérdida de información. Debe existir una estrategia de respaldo verificada (`RNF-08`).

### P6. Protección de datos personales

Los datos de aprendices, vigilantes y equipos se tratan con finalidad institucional, acceso mínimo y almacenamiento seguro. La evidencia fotográfica es opcional, se guarda en almacenamiento privado y se sirve mediante URLs firmadas. Se cumplen la Ley 1581 de 2012, sus decretos reglamentarios y las políticas de tratamiento de datos del SENA.

### P7. Diseño adaptativo y accesible

La interfaz debe funcionar en pantallas de escritorio de portería y en tabletas o móviles. Se adopta un objetivo de accesibilidad **WCAG 2.1 nivel AA** para contraste, foco visible, navegación por teclado y etiquetado de formularios.

### P8. Separación estricta de roles

El módulo operativo de portería (Vigilante) es rápido y de alcance limitado. El módulo administrativo (Administrador) supervisa, corrige, audita y reporta. El Administrador puede operar en portería cuando sea necesario, pero el Vigilante no puede asumir funciones administrativas. La autorización se valida en el servidor, no solo en la interfaz.

### P9. Puertas de aprobación

Ninguna fase avanza sin la validación previa del equipo técnico y del cliente (SENA). Las puertas y sus criterios de salida se definen en §4.

### P10. Simplicidad mantenible

Arquitectura MVC sobre Laravel, separación de responsabilidades, pruebas automatizadas, análisis estático y control de versiones con Git. Se prefiere una solución simple y verificable sobre una solución ambiciosa sin pruebas.

---

## 3. Definición de Hecho (DoD)

Una tarea o historia de usuario se considera terminada cuando cumple **todos** estos criterios:

- [ ] Todos los criterios de aceptación (`CA`) de la historia pasan en un entorno limpio.
- [ ] Existen pruebas automatizadas del comportamiento nuevo (feature y/o unitarias) y pasan en CI.
- [ ] El rendimiento se midió contra el umbral aplicable (`RNF-01` para registro; `RNF-02` para concurrencia).
- [ ] Los permisos de los roles están aplicados y verificados en el servidor.
- [ ] Cada acción sensible genera su registro de auditoría (`RF-14`).
- [ ] No se introducen vulnerabilidades de OWASP Top 10; CSRF, validación y consultas parametrizadas están cubiertas.
- [ ] La interfaz es usable en Chrome, Edge y Brave, y responde en móvil/tableta.
- [ ] No existe ninguna ruta, botón ni consulta que elimine movimientos o auditoría.
- [ ] La documentación afectada (spec, plan, tareas, trazabilidad) está actualizada.
- [ ] El código se integró con la convención de commits (§5) y pasó el linter/formateador.

Una tarea sin pruebas o sin trazabilidad no está "casi lista": está incompleta.

---

## 4. Puertas de aprobación

| Puerta | Qué se revisa | Criterio de salida | Estado |
| --- | --- | --- | --- |
| **G0 - Constitución** | Principios, gobernanza, restricciones técnicas | Documento ratificado por el equipo | **Aprobada** (v1.1, 2026-10-25; parches v1.1.1 y enmienda v1.2, 2026-11-01) |
| **G1 — Especificación** | `01-spec.md`, anexos de equivalencia y decisiones, alcance MoSCoW | Cliente y equipo aprueban alcance, reglas y criterios de aceptación | **En revisión** (requiere re-aprobación por el cambio de alcance de eliminación) |
| **G2 — Plan y arquitectura** | `02-plan.md`: arquitectura, modelo físico, sprints, riesgos, respaldos | Plan y presupuesto aprobados; modelo de datos validado | Pendiente |
| **G3 — Implementación** | Avance por sprint, pruebas, demo funcional | Cada sprint cumple su DoD y su demostración | Pendiente |
| **G4 — Despliegue y entrega** | VPS, Docker, pruebas de carga, manuales, capacitación | Sistema operando, respaldo probado y acta de entrega | Pendiente |

---

## 5. Convenciones

### 5.1 Identificadores canónicos

| Prefijo | Uso | Ejemplo |
| --- | --- | --- |
| `US-xx` | Historia de usuario | `US-02` |
| `CA-xx.y` | Criterio de aceptación de una US | `CA-02.3` |
| `RF-xx` | Requisito funcional | `RF-02` |
| `RN-xx` | Regla de negocio | `RN-10` |
| `RNF-xx` | Requisito no funcional | `RNF-01` |
| `SM-xx` | Métrica de éxito del producto | `SM-01` |
| `T-xxx` | Tarea de implementación | `T-014` |
| `OQ-xx` | Pregunta abierta | `OQ-03` |
| `ADR-xxx` | Decisión de arquitectura o alcance | `ADR-001` |

Los identificadores de la Ficha Técnica original (`RF1`–`RF10`, `RNF-01`–`RNF-10`, `HU1`–`HU5`) se conservan **solo** en el anexo de equivalencia. No se usan en el código ni en los documentos vivos.

### 5.2 Módulos del producto

| Módulo | Alcance | Rol principal |
| --- | --- | --- |
| `porteria` | Registro de entrada/salida, contingencia manual, reimpresión de etiquetas | Vigilante |
| `admin` | Dashboard, historial, edición auditada, usuarios, reportes, auditoría | Administrador |
| `plataforma` | Autenticación, auditoría, cierre de jornada, respaldos, observabilidad | Sistema / Administrador |

### 5.3 Tecnologías y versiones

| Componente | Versión / decisión |
| --- | --- |
| PHP | Piso `^8.3`; runtime de despliegue `8.5` (Sail) |
| Laravel | `13.8` |
| MySQL | `8.4` |
| Frontend | Blade + CSS propio + JavaScript + Vite; sin Bootstrap en producción |
| Iconos | SVG propios o de Bootstrap Icons copiados como SVG; sin fuentes de iconos |
| Tours guiados | Driver.js, cargado bajo demanda solo en las pantallas que lo usan |
| Servidor web / proxy | Caddy (TLS automático) |
| Contenedores | Docker Compose sobre Ubuntu Server 24.04 |
| Control de versiones | Git |

Cualquier cambio de versión mayor requiere una enmienda a esta constitución.

### 5.4 Fechas y horas

- Base de datos: `UTC`, formato ISO 8601.
- Interfaz, reportes y etiquetas: zona `America/Bogota`.
- La hora de un movimiento la asigna el servidor. No se acepta hora enviada por el cliente ni edición manual de la marca temporal.

### 5.5 Commits

Formato: `tipo(alcance): descripción`

Tipos permitidos: `feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `docker`, `perf`, `security`.

### 5.6 Documentos

- Nombres en minúsculas, con guiones: `01-spec.md`, `04-traceability.md`.
- Anexos en `docs/anexos/`, con prefijo de letra: `A-equivalencia-requerimientos.md`.
- Los documentos fuente en `docs/documentos_requerimientos/` son **solo lectura**; no se editan.
- El índice de la metodología es `docs/README.md`.

### 5.7 Prioridades

Se usa MoSCoW: `Must`, `Should`, `Could`, `Won't (v1)`. Un `Must` no puede bajarse de un sprint sin aprobación en puerta.

---

## 6. Glosario

El glosario completo y las definiciones operativas viven en `01-spec.md` §4. Términos mínimos:

| Término | Definición |
| --- | --- |
| **Aprendiz** | Persona del SENA que ingresa un equipo tecnológico. |
| **Vigilante** | Rol operativo de portería. |
| **Administrador** | Rol de supervisión, corrección, reportes y auditoría. |
| **Movimiento** | Evento inmutable de `ENTRADA` o `SALIDA`. |
| **Estancia abierta** | Entrada sin salida que la cierre. |
| **Anomalía** | Inconsistencia detectada, por ejemplo entrada con estancia previa abierta. |
| **Jornada** | Ventana operativa diaria, por defecto 06:00–22:00, `America/Bogota`. |
| **Etiqueta** | Adhesivo con código de barras Code128 asociado a un equipo. |

---

## 7. Gobernanza

### 7.1 Ratificación

La constitución se ratifica cuando el equipo de desarrollo y el asesor del proyecto la aprueban. El cliente (SENA) la conoce en la puerta G1. Sin ratificación no se inicia la implementación.

### 7.2 Versionado

Se usa versionado semántico:

- **MAJOR:** se elimina o se invierte un principio.
- **MINOR:** se añade un principio, una sección o una restricción.
- **PATCH:** correcciones de redacción o referencias que no cambian el significado.

### 7.3 Procedimiento de enmienda

1. Registrar la propuesta con su justificación e impacto en alcance, cronograma y presupuesto.
2. Evaluar el impacto en la especificación, el plan y las tareas.
3. Aprobar la enmienda en la puerta vigente.
4. Actualizar primero la constitución y luego la especificación.
5. Registrar el cambio en §11 y comunicarlo a los interesados.

Ninguna enmienda se aplica "hacia atrás" sobre código ya desplegado sin una tarea de migración.

### 7.4 Incumplimiento

Si una tarea, un sprint o una línea de código contradice esta constitución, se detiene el avance, se documenta el conflicto y se resuelve antes de continuar. La velocidad no justifica saltarse la trazabilidad ni la inmutabilidad.

### 7.5 Revisión

La constitución se revisa al inicio de cada puerta y al cierre de cada sprint que cambie el alcance.

---

## 8. Datos y privacidad

- **Finalidad:** control institucional de ingreso y salida de equipos. Los datos no se usan para fines distintos.
- **Minimización:** solo se capturan los datos necesarios: documento, nombres, apellidos, ficha, programa y contacto del aprendiz; serial, marca, modelo y color del equipo.
- **Evidencia fotográfica:** opcional, almacenada en disco privado (`storage/app/private/evidencias`), nunca en `public/`. Se accede con URLs firmadas y temporales.
- **Acceso:** el Vigilante accede solo a los datos necesarios para operar; el Administrador accede a historial, auditoría y reportes.
- **Retención:** movimientos y auditoría se conservan por exigencia institucional. Los datos personales asociados se someten a revisión anual de necesidad y se anonimizan cuando dejen de ser necesarios, sin romper la trazabilidad del movimiento.
- **Seguridad:** contraseñas con `Argon2id` o `Bcrypt`; sesiones con expiración; límite de intentos; HTTPS obligatorio; respaldos cifrados.
- **Incidentes:** cualquier acceso o divulgación no autorizada se reporta según el procedimiento institucional del SENA y la normativa aplicable.

---

## 9. Restricciones técnicas no negociables

1. No existe eliminación física de movimientos ni de auditoría, en ningún rol ni por consola.
2. El usuario de base de datos de la aplicación no tiene `DELETE` ni `UPDATE` sobre `movements`, `audit_logs`, `movement_corrections`, `anomaly_reviews`, `label_prints` ni `shift_closure_movements`.
3. La hora de los movimientos la genera el servidor en `UTC`.
4. El identificador de hardware es el serial, único y no reutilizable. Su corrección es una excepción auditada del Administrador y obliga a regenerar la etiqueta.
5. El código de barras se genera en formato **Code128** con el patrón `GD-<serial>`.
6. Los datos de MySQL viven en un volumen persistente del host.
7. El puerto de MySQL no se expone a Internet; solo es accesible desde la red interna de Docker.
8. Toda comunicación externa usa HTTPS.
9. El despliegue se reproduce con `docker compose` y variables de entorno documentadas.
10. Los respaldos se ejecutan al menos cada 24 horas y se prueba una restauración antes de G4.
11. El frontend final no incluye Bootstrap, Tailwind, PurgeCSS ni fuentes de iconos; usa CSS propio, componentes Blade y SVG. Los tours guiados se implementan con Driver.js cargado bajo demanda.

---

## 10. Documentos del proyecto

| Documento | Propósito | Estado |
| --- | --- | --- |
| `docs/README.md` | Índice y guía de la metodología | Vigente |
| `docs/00-constitution.md` | Principios y gobernanza | Vigente v1.2 |
| `docs/01-spec.md` | Qué se construye y por qué | v3.1 en revisión (G1) |
| `docs/02-plan.md` | Cómo se construye | Borrador v0.2 (G2) |
| `docs/03-task.md` | Unidades de trabajo | Vigente v0.2 (G3) |
| `docs/04-traceability.md` | Matriz de trazabilidad | Actualizada a la spec v3.1; se completa por sprint |
| `docs/05-frontend.md` | Reglas de frontend, rendimiento y revisión visual | Vigente v0.1 |
| `docs/06-database.md` | Implementación manual de MySQL | Pendiente de G2 |
| `docs/07-quality.md` | Puertas de sprint, pruebas y CI | Vigente v0.1 |
| `docs/anexos/` | Equivalencias y decisiones | Vigente |
| `docs/documentos_requerimientos/` | Ficha Técnica y Propuesta originales | Fuente histórica |

---

## 11. Registro de cambios

| Versión | Fecha | Naturaleza del cambio | Autor |
| --- | --- | --- | --- |
| 1.0 | 2026-10-25 | Versión inicial de la constitución | Equipo GERDIS |
| 1.1 | 2026-10-25 | Se eliminan citas de NotebookLM; se prohíbe toda eliminación; se alinean IDs canónicos; se corrigen referencias RNF; se añade gobernanza, privacidad y restricciones técnicas reales | Equipo GERDIS |
| 1.1.1 | 2026-11-01 | PATCH: se actualiza el índice de documentos (§10) a la spec v3.0, al borrador del plan v0.1 y a la matriz de trazabilidad actualizada. No cambia principios, reglas ni restricciones | Equipo GERDIS |
| 1.2 | 2026-11-01 | MINOR: el frontend final usa CSS propio sin Bootstrap ni Tailwind; los iconos son SVG; los tours guiados se mantienen con Driver.js bajo demanda; se actualiza el índice a la spec v3.1, plan v0.2 y documentos 05–07 | Equipo GERDIS |
