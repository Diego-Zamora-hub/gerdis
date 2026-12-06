# Anexo A — Equivalencia de requerimientos

**Propósito:** demostrar que ningún requisito de la Ficha Técnica ni de la Propuesta original se perdió al reescribir la especificación. También registra los cambios de alcance y las diferencias de numeración.

**Fuentes:** `documentos_requerimientos/Ficha Tecnica.docx` y `documentos_requerimientos/Propuesta Tecnica.docx`.
**Destino:** `01-spec.md` v3.1.

---

## 1. Requisitos funcionales originales

La Ficha Técnica usa `RF1`–`RF10`. La especificación viva usa `RF-01`–`RF-19`. Esta tabla es la única fuente de conversión.

| Original | Nombre original | Destino en v3.1 | Historia | Estado |
| --- | --- | --- | --- | --- |
| Ficha RF1 | Registrar equipo | `RF-02` | US-02 | Cubierto y ampliado con escaneo, portería, aprendiz y anomalías |
| Ficha RF2 | Registrar usuario (aprendiz) | `RF-02` + `RN-09` | US-02 | Cubierto como alta/actualización automática por documento, sin módulo separado |
| Ficha RF3 | Registrar salida | `RF-03` | US-03 | Cubierto y ampliado con cierre de estancia y anomalías |
| Ficha RF4 | Consultar registros | `RF-15` | US-08 | Cubierto y ampliado con filtros, detalle y correcciones |
| Ficha RF5 | Generar reportes | `RF-13` | US-10 | Cubierto y ampliado con periodos, métricas y membrete |
| Ficha RF6 | Login | `RF-01` | US-01 | Cubierto y ampliado con bloqueo por intentos y sesión |
| Ficha RF7 | Editar registros | `RF-10` | US-09 | Cubierto, restringido a Administrador y con auditoría obligatoria |
| Ficha RF8 | Eliminar registros | `RF-11` | Todas | **Excluido por decisión de alcance** (`ADR-001`); se prohíbe la eliminación |
| Ficha RF9 | Buscar registros | `RF-06` + `RF-15` | US-04, US-08 | Cubierto: búsqueda de contingencia y filtros de historial |
| Ficha RF10 | Validar datos | `RN-06`, `RN-08`, `RF-02`, `RF-12` | US-02, US-11 | Cubierto como validación del sistema y reglas de negocio |

### Requisitos funcionales nuevos

| ID | Requisito | Origen | Justificación |
| --- | --- | --- | --- |
| `RF-05` | Reimpresión de etiquetas | Análisis | La Ficha menciona el código de barras, pero no la pérdida o el deterioro de la etiqueta |
| `RF-08` | Manejo de anomalías | Análisis / `RN-01` | La operación real exige continuidad aunque falte una salida previa |
| `RF-09` | Cierre de jornada y pendientes | Análisis | Necesidad de detectar equipos que quedan dentro |
| `RF-12` | Gestión de usuarios y roles | Análisis | La Ficha no detalla la administración de cuentas |
| `RF-14` | Auditoría interna | Análisis | Requisito de trazabilidad institucional |
| `RF-15` | Historial y filtros | Derivado de Ficha RF4 | Se separa la consulta del reporte PDF |
| `RF-16` | Gestión de equipos | Análisis operativo | El catálogo de equipos no tenía historia propia en v2.1 |
| `RF-17` | Gestión de aprendices | Análisis operativo | El aprendiz se creaba automáticamente, pero no se gestionaba |
| `RF-18` | Cambio y restablecimiento de contraseña | Análisis de seguridad | El cambio obligatorio existía, pero no la historia de contraseña |

---

## 2. Requisitos no funcionales originales

| Original | Tema | Destino en v3.1 | Observación |
| --- | --- | --- | --- |
| Ficha RNF-01 | Autenticación | `RNF-06`, `RF-01` | Se concreta en seguridad de sesión y credenciales |
| Ficha RNF-02 | Protección de información | `RNF-06`, `RNF-12`, `RN-07` | Se añade privacidad y evidencia privada |
| Ficha RNF-03 | Registro en máximo 3 segundos | `RNF-01` | **Cambia de número:** en la spec el rendimiento es `RNF-01` |
| Ficha RNF-04 | Concurrencia en horas pico | `RNF-02` | Se añade umbral medible (50 simultáneas) |
| Ficha RNF-05 | Interfaz intuitiva | `RNF-04`, `RNF-09` | Se añade prueba de usabilidad y WCAG AA |
| Ficha RNF-06 | Escaneo o búsqueda manual | `RF-04`, `RF-06` | Se convierte en requisito funcional verificable |
| Ficha RNF-07 | Disponibilidad 99% | `RNF-03` | Se limita al horario 06:00–22:00 |
| Ficha RNF-08 | Web y móvil / "WPA" | `RNF-13` | Se interpreta como diseño adaptativo; PWA/offline queda fuera (`ADR-006`) |
| Ficha RNF-09 | Escalabilidad | `RNF-15` | Se añade prueba al 200% |
| Ficha RNF-10 | Integración futura con el SENA | Fuera de v1 | Se mantiene como intención, no como requisito de v1 |

### Requisitos no funcionales nuevos

| ID | Requisito | Origen | Justificación |
| --- | --- | --- | --- |
| `RNF-05` | Continuidad operativa | Análisis | La spec v3.0 define el procedimiento manual y la recuperación sin pérdida de datos |
| `RNF-08` | Respaldo con RPO ≤ 24 h y RTO ≤ 4 h | Análisis | La continuidad operativa y la auditoría exigen recuperación verificable |
| `RNF-10` | Observabilidad y alertas | Análisis | Sin monitoreo no se puede sostener el 99% de disponibilidad |
| `RNF-11` | Mantenibilidad y cobertura de pruebas | Análisis | La calidad del código condiciona la evolución del sistema |
| `RNF-12` | Privacidad y Ley 1581 | Normativa | Protección de datos personales de aprendices |
| `RNF-14` | Zona horaria `America/Bogota` | Operación | Evita ambigüedad en cierres y reportes |

---

## 3. Historias de usuario originales

| Original | Título | Destino en v3.1 | Cobertura |
| --- | --- | --- | --- |
| HU1 | Registrar computadoras | US-02 | Cubierta y ampliada con escaneo, campos obligatorios y anomalías |
| HU2 | Registrar salida de computadoras | US-03 | Cubierta y ampliada con cierre de estancia |
| HU3 | Consultar registros | US-08 | Cubierta y ampliada con filtros y detalle |
| HU4 | Generar reportes | US-10 | Cubierta y ampliada con periodos y membrete |
| HU5 | Iniciar sesión | US-01 | Cubierta y ampliada con roles y bloqueo |

### Historias nuevas

| ID | Historia | Prioridad | Origen |
| --- | --- | --- | --- |
| US-04 | Búsqueda manual de contingencia | Must | Ficha RNF-06 y RF9 |
| US-05 | Generar o reimprimir etiqueta | Should | Análisis operativo |
| US-06 | Advertir anomalía por salida no registrada | Must | Análisis operativo |
| US-07 | Dashboard operativo | Must | Análisis operativo |
| US-09 | Editar con auditoría | Must | Ficha RF7 |
| US-11 | Gestionar usuarios y roles | Must | Análisis operativo |
| US-12 | Consultar auditoría | Should | Análisis operativo |
| US-13 | Gestionar equipos | Must | Análisis operativo |
| US-14 | Gestionar aprendices | Should | Análisis operativo |
| US-15 | Cierre de jornada y pendientes | Must | Análisis operativo |
| US-16 | Cambiar o restablecer contraseña | Must | Análisis de seguridad |
| US-17 | Recibir ayuda guiada en la interfaz | Should | Prototipo actual (ayuda guiada) |

---

## 4. Conflictos detectados y resolución

| # | Conflicto | Fuente | Resolución |
| --- | --- | --- | --- |
| 1 | La Ficha permite eliminar registros (RF8); la especificación v3.0 lo prohíbe | Ficha vs. `01-spec` | Se prohíbe. Cambio de alcance aprobado en `ADR-001` y sujeto a ratificación del SENA en G1 |
| 2 | Numeración distinta entre Ficha y spec | Ambas | Se fija `RF-01`–`RF-19`, `RNF-01`–`RNF-15`, `US-01`–`US-17`. La numeración original solo vive en este anexo |
| 3 | `RNF-03` significa "3 segundos" en la Ficha y "disponibilidad" en la spec | Ficha vs. spec | Se usa `RNF-01` para rendimiento y `RNF-03` para disponibilidad; se documenta aquí |
| 4 | "Arquitectura WPA" | Ficha | Se interpreta como diseño web adaptativo. PWA y offline quedan fuera de v1 (`ADR-006`) |
| 5 | La Ficha habla de PHP 8.3 y Nginx; el repositorio usa runtime 8.5 y Caddy | Ficha vs. código | La constitución fija piso PHP 8.3, runtime 8.5 y Caddy; el detalle vive en `00-constitution.md` §5.3 y `02-plan.md`. No afecta la especificación funcional. |
| 6 | La Ficha menciona "registrar usuario" sin módulo | Ficha RF2 | Se resuelve con alta automática del aprendiz por documento (`RN-09`) y gestión posterior en `US-14` |
| 7 | La Propuesta estima 14 semanas y la Constitución 12 | Propuesta vs. constitución | Se unifica en `02-plan.md`; la estimación se valida en G2 |

---

## 5. Requisitos que quedan fuera de v1

| Requisito | Motivo |
| --- | --- |
| Eliminación de registros | Contradice la inmutabilidad y la auditoría |
| Firma digital de PDF | No es necesaria para la operación ni para la auditoría interna |
| Integración con SOFIA Plus / Zajuna | Sin API ni alcance acordado en v1 |
| Aplicación móvil nativa | La web adaptativa cubre la necesidad |
| Funcionamiento offline / PWA | Aumenta complejidad y riesgo; la contingencia es manual |
| Autenticación SSO / LDAP | Fuera del alcance institucional de v1 |
| Exportación CSV/Excel | Los reportes PDF cubren la necesidad inicial |
| Multi-sede | El piloto es un solo centro de formación |

---

## 6. Verificación

- [ ] Cada `RF-01`–`RF-19` aparece en al menos una `US`.
- [ ] Cada `US-01`–`US-17` tiene al menos un `CA`.
- [ ] Cada `RF` tiene un `RN` o un `RNF` asociado cuando aplica.
- [ ] Ningún requisito original queda sin destino.
- [ ] Las historias `US-13` a `US-17` están registradas en la spec v3.1.
- [ ] El cambio de alcance de eliminación está aprobado por el SENA antes de G2.
