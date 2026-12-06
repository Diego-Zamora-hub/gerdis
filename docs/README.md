# Documentación del proyecto GERDIS

Este directorio contiene la documentación viva de **GERDIS** bajo el método **Spec-Driven Development (SDD)**: primero se define el problema y el comportamiento esperado, luego la arquitectura, después las tareas y finalmente se verifica la trazabilidad.

## Orden de lectura

| # | Documento | Pregunta que responde | Estado |
| --- | --- | --- | --- |
| 00 | [`00-constitution.md`](./00-constitution.md) | ¿Qué principios son no negociables? | Vigente v1.2 |
| 01 | [`01-spec.md`](./01-spec.md) | ¿Qué construimos, para quién y con qué criterios de aceptación? | En revisión (G1) v3.1 |
| 02 | [`02-plan.md`](./02-plan.md) | ¿Cómo lo construimos y con qué arquitectura? | Borrador v0.2 (G2) |
| 03 | [`03-task.md`](./03-task.md) | ¿En qué unidades de trabajo se divide? | Vigente v0.2 (G3) |
| 04 | [`04-traceability.md`](./04-traceability.md) | ¿Cada requisito está implementado y probado? | Tareas asignadas; evidencias pendientes |
| 05 | [`05-frontend.md`](./05-frontend.md) | ¿Qué reglas rigen el diseño, el rendimiento y la revisión visual? | Vigente v0.1 |
| 06 | [`06-database.md`](./06-database.md) | ¿Cómo se implementa MySQL de forma manual? | Pendiente de G2 |
| 07 | [`07-quality.md`](./07-quality.md) | ¿Cómo se aprueba un sprint y qué pruebas exige? | Vigente v0.1 |
| — | [`anexos/`](./anexos/) | Equivalencias con la fuente original y decisiones de alcance | Vigente |
| — | [`documentos_requerimientos/`](./documentos_requerimientos/) | Ficha Técnica y Propuesta originales | Solo lectura |

## Flujo de trabajo

```text
Constitución  →  Especificación  →  Plan  →  Tareas  →  Implementación  →  Trazabilidad
     G0              G1              G2        G3            G3                 G4
```

1. **Constitución:** fija principios, gobernanza y restricciones. Prevalece sobre todo lo demás.
2. **Especificación:** define alcance, actores, historias, criterios de aceptación, reglas y requisitos no funcionales. No incluye stack, esquema físico, herramientas ni decisiones de infraestructura.
3. **Plan:** traduce la spec a arquitectura, modelo de datos físico, stack, sprints, riesgos y respaldos. Todo el contenido técnico que se retire de la spec se conserva aquí.
4. **Tareas:** descompone el plan en tareas atómicas agrupadas por sprint. El detalle técnico vive en `05-frontend.md`, `06-database.md` y `07-quality.md`.
5. **Implementación:** se ejecuta por sprints; cada sprint cierra con la puerta `SG-xx`, pruebas en verde y aprobación visual cuando hay interfaz.
6. **Trazabilidad:** demuestra que cada requisito tiene historia, criterio, tarea y evidencia.

## Puertas de aprobación

| Puerta | Qué se aprueba | Estado actual |
| --- | --- | --- |
| G0 | Constitución | Aprobada (v1.2) |
| G1 | Especificación y alcance | En revisión (v3.1) |
| G2 | Plan y arquitectura | Pendiente (borrador técnico iniciado) |
| G3 | Implementación por sprint | Backlog v0.2; sprint `S-00` pendiente |
| G4 | Despliegue y entrega | Pendiente |

## Reglas de mantenimiento

- La fuente original en `documentos_requerimientos/` no se modifica. Cualquier diferencia se documenta en `anexos/A-equivalencia-requerimientos.md`.
- Ningún cambio de alcance se implementa sin actualizar `01-spec.md` y registrar la decisión en `anexos/B-decisiones-de-alcance.md`.
- La especificación no contiene stack, esquema físico, herramientas ni decisiones de infraestructura. Ese contenido vive en `00-constitution.md` y `02-plan.md`.
- Los cambios de interfaz requieren aprobación explícita del usuario. La versión final no incluye Bootstrap, Tailwind, emojis ni assets raster de marca; usa CSS propio y SVG (pendiente de enmienda constitucional v1.2). Reglas en `05-frontend.md`.
- La base de datos MySQL se implementa manualmente desde `database/manual/`; esos scripts son la fuente de verdad del esquema de dominio. Procedimiento en `06-database.md`.
- La ayuda guiada es una capacidad del sistema (`US-17` / `RF-19`) y se implementa con Driver.js cargado bajo demanda.
- La calidad se controla por sprint: cada `SG-xx` exige pruebas, cobertura, build, Lighthouse y evidencia. Reglas en `07-quality.md`.
- Los identificadores (`US-xx`, `CA-xx.y`, `RF-xx`, `RN-xx`, `RNF-xx`, `T-xxx`) son estables y no se renumeran.
- La documentación se escribe en español; el código y los nombres técnicos siguen las convenciones de Laravel en inglés.

## Convención de nombres

- Documentos: `NN-nombre.md`, en minúsculas y con guiones.
- Anexos: `docs/anexos/<Letra>-<nombre>.md`.
- Requisitos originales: se citan como `Ficha RF1`, `Ficha RNF-03` o `HU1` solo dentro del anexo de equivalencia.
