# Especificación funcional — GERDIS

**Producto:** Gestión y Registro de Dispositivos del SENA
**Versión:** 3.1
**Estado:** En revisión — Puerta G1
**Fecha:** 2026-11-01
**Reemplaza a:** `01-spec.md` v3.0
**Documento rector:** `00-constitution.md` v1.2

**Resumen:** GERDIS registra la entrada y salida de equipos con código de barras en dos porterías. Lo usan Vigilantes y Administradores. Todo movimiento es inmutable y debe registrarse en ≤ 3 segundos (p95). La v1 no elimina registros ni opera sin conexión.

**Regla de contenido:** este documento define **qué** se necesita, **para quién** y **por qué**. No contiene stack, esquema físico, herramientas ni decisiones de infraestructura; esas viven en `00-constitution.md` y `02-plan.md`. La evidencia de verificación se registra en `04-traceability.md`.

---

## 0. Control del documento

**Documentos relacionados:** [Constitución](./00-constitution.md) · [Plan](./02-plan.md) · [Tareas](./03-task.md) · [Trazabilidad](./04-traceability.md) · [Anexo A](./anexos/A-equivalencia-requerimientos.md) · [Anexo B](./anexos/B-decisiones-de-alcance.md)

**Orden de prevalencia:** constitución → especificación → plan → tareas → código.

| Versión | Fecha | Cambio |
| --- | --- | --- |
| 1.0 | 2026-10-25 | Versión inicial |
| 2.0 | 2026-10-25 | Reestructuración: CA por historia, estados, reglas y modelo de dominio |
| 2.1 | 2026-10-25 | Pulido: se elimina redundancia, se reducen flujos y se compactan secciones |
| 3.0 | 2026-11-01 | Se separa el contenido técnico al plan; se amplían las historias con precondiciones, flujos y excepciones; se añaden US-13 a US-16; el modelo de dominio queda conceptual |
| 3.1 | 2026-11-01 | Se añade `US-17` y `RF-19` para la ayuda guiada contextual; se mantiene como capacidad del sistema y se alinea con la constitución v1.2; la herramienta se registra en `ADR-013` |

---

## 1. Problema y objetivo

El control de ingreso y salida de equipos en el SENA Centro de Comercio y Servicios (Regional Tolima) es manual. En las horas pico —6:00, 11:40 y 18:00, con cerca de 500 aprendices por jornada— se generan filas en las dos porterías, errores de digitación y falta de trazabilidad ante pérdidas.

**Objetivo:** automatizar y auditar el registro de equipos mediante código de barras, con movimientos inmutables, detección de anomalías y reportes confiables.

| ID | Métrica | Umbral |
| --- | --- | --- |
| `SM-01` | Tiempo de registro | p95 ≤ 3 s |
| `SM-02` | Integridad histórica | 100% de movimientos conservados y ediciones auditadas |
| `SM-03` | Disponibilidad | ≥ 99% mensual (06:00–22:00) |
| `SM-04` | Salidas pendientes visibles | 100% al cierre de jornada |
| `SM-05` | Calidad del registro | ≥ 90% de entradas sin anomalía |
| `SM-06` | Adopción operativa | 5 de 5 vigilantes completan las tareas tras 15 min de capacitación |
| `SM-07` | Reportes | ≤ 10 s para 10 000 movimientos |

---

## 2. Alcance

### 2.1 Incluido en v1

| Módulo | Capacidad | Historias |
| --- | --- | --- |
| `plataforma` | Autenticación, sesiones, control de acceso por rol y contraseñas | US-01, US-16 |
| `porteria` | Entrada y salida por escaneo o búsqueda manual | US-02, US-03, US-04 |
| `porteria` | Advertencia y marca de anomalías | US-06 |
| `porteria` | Etiquetas y evidencia fotográfica opcional | US-05, US-02 |
| `admin` | Dashboard, cierre de jornada y salidas pendientes | US-07, US-15 |
| `admin` | Historial, edición auditada, usuarios, reportes y auditoría | US-08 a US-12 |
| `admin` | Catálogo de equipos y aprendices | US-13, US-14 |
| `interfaz` | Ayuda guiada contextual y tours de las pantallas principales | US-17 |

### 2.2 Fuera de v1

- Eliminación física o lógica de movimientos y auditoría.
- Recuperación de contraseña por correo electrónico.
- Aplicación móvil nativa y funcionamiento offline/PWA.
- Sincronización con la red interna del SENA o con equipos de portería.
- Integración con SOFIA Plus, Zajuna, LDAP/SSO o segundo factor.
- Firma digital de PDF, notificaciones, exportación CSV/Excel y analítica predictiva.
- Inventario de activos, mantenimiento o asignación permanente de equipos.
- Biometría, multi-sede y multi-institución.

### 2.3 Supuestos y dependencias de negocio

1. Existen dos porterías y cada movimiento se asocia a una de ellas.
2. Se atienden ~500 aprendices por jornada, con picos a las 6:00, 11:40 y 18:00.
3. La jornada es 06:00–22:00 en `America/Bogota`, configurable, con calendario de días no operativos.
4. Los aprendices se identifican por documento; cada equipo genera su propio movimiento.
5. La portería cuenta con lector de código de barras y etiquetas impresas; si el lector falla, existe la búsqueda manual.
6. El SENA aprueba el retiro de la eliminación y entrega logo y lineamientos de membrete.
7. El SENA define la política de retención de datos personales.
8. El personal de portería recibe una capacitación de 15 minutos.
9. Las porterías son configurables y se identifican como `Portería 1` y `Portería 2`.
10. Existe un procedimiento manual institucional para operar si el servicio no está disponible.

---

## 3. Actores y permisos

| Acción / módulo | Administrador | Vigilante | Sistema |
| --- | :---: | :---: | :---: |
| Operar portería (entrada, salida, búsqueda, etiqueta) | ✅ | ✅ | — |
| Ver dashboard | ✅ (todas las alertas) | ✅ (su jornada y portería) | — |
| Consultar historial | ✅ | ✅ (solo lectura) | — |
| Editar datos de un movimiento | ✅ | ❌ | — |
| Eliminar movimientos o auditoría | ❌ | ❌ | ❌ |
| Crear, editar y desactivar usuarios | ✅ | ❌ | — |
| Restablecer la contraseña de otro usuario | ✅ | ❌ | — |
| Cambiar la propia contraseña | ✅ | ✅ | — |
| Gestionar equipos | ✅ | ✅ (solo alta mínima en entrada) | — |
| Gestionar aprendices | ✅ | ✅ (solo alta mínima en entrada) | — |
| Generar reportes PDF | ✅ | ❌ | — |
| Consultar auditoría | ✅ | ❌ | — |
| Ejecutar cierre de jornada | ✅ (manual) | ❌ | ✅ (automático) |
| Revisar anomalías y pendientes | ✅ | ❌ | — |
| Consultar estado de custodia | ✅ | ✅ (su portería) | — |

La autorización se valida en el sistema en cada acción. Un Vigilante que intente una acción administrativa recibe una denegación y el intento queda registrado. El Administrador puede operar en portería y sus acciones quedan registradas. El Sistema ejecuta el cierre automático y se identifica como tal en la bitácora.

---

## 4. Glosario

| Término | Definición |
| --- | --- |
| **Aprendiz** | Persona del SENA que ingresa un equipo tecnológico. |
| **Administrador** | Rol de supervisión, corrección, reportes y auditoría. |
| **Anomalía** | Entrada con estancia previa abierta, salida sin entrada o varias estancias abiertas. |
| **Bitácora de auditoría** | Registro inmutable de las acciones del sistema y de los usuarios. |
| **Calendario operativo** | Días y horario en que se ejecuta la jornada y el cierre. |
| **Cierre de jornada** | Marca histórica del final de la jornada con las estancias abiertas. |
| **Contingencia** | Búsqueda manual cuando el código de barras no se puede leer. |
| **Corrección** | Cambio controlado de un dato, con motivo y traza, sin borrar el original. |
| **Equipo** | Dispositivo tecnológico identificado por su serial. |
| **Estancia** | Periodo entre una `ENTRADA` y la `SALIDA` que la cierra. |
| **Estancia abierta** | `ENTRADA` sin `SALIDA` asociada. |
| **Etiqueta** | Adhesivo con código de barras asociado a un equipo. |
| **Evidencia** | Fotografía opcional del movimiento. |
| **Jornada** | Ventana operativa diaria, por defecto 06:00–22:00, `America/Bogota`. |
| **Movimiento** | Evento inmutable de tipo `ENTRADA` o `SALIDA`. |
| **Portería** | Punto de operación identificado como `Portería 1` o `Portería 2`. |
| **Salida pendiente** | Estancia abierta al momento del cierre de jornada. |
| **Usuario** | Persona con cuenta en el sistema; puede ser Administrador o Vigilante. |
| **Vigilante** | Rol operativo de portería. |

---

## 5. Historias de usuario y criterios de aceptación

Cada historia usa este formato: necesidad, narrativa, precondiciones, flujo principal, excepciones y criterios de aceptación. Las prioridades son MoSCoW. Los criterios existentes conservan su numeración; los nuevos se agregan al final de cada historia.

### US-01 — Iniciar sesión según el rol

**Must** · Todos · **RF:** RF-01 · **RN:** RN-03, RN-05 · **RNF:** RNF-06

**Necesidad:** que cada persona acceda solo a las funciones de su rol y que los intentos de acceso queden registrados.

**Como** usuario **quiero** iniciar sesión con mis credenciales **para** acceder únicamente a las funciones de mi rol.

**Precondiciones:**
- Cuenta activa.
- Credenciales válidas o mecanismo de restablecimiento disponible.

**Flujo principal:**
1. El usuario abre la aplicación.
2. Ingresa correo y contraseña.
3. El sistema valida credenciales y estado de la cuenta.
4. El sistema crea la sesión y registra el evento.
5. El sistema redirige al dashboard del rol.
6. Si el usuario debe cambiar la contraseña, se le solicita antes de operar.

**Excepciones:**
- Credenciales incorrectas: mensaje genérico, sin revelar si el usuario existe; el intento queda registrado.
- Cuenta desactivada: acceso denegado.
- Cinco intentos fallidos en 15 minutos: bloqueo de 15 minutos.
- Sesión inactiva durante 30 minutos: cierre y solicitud de autenticación.
- Usuario ya autenticado: redirección a su dashboard.
- Cambio de contraseña pendiente: obligatorio antes de operar.

**Criterios de aceptación:**
- Camino feliz: CA-01.1, CA-01.6.
- Validación: CA-01.2, CA-01.3, CA-01.4, CA-01.7.
- Sesión: CA-01.5.
- Cierre de sesión: CA-01.8.
- Permisos: CA-01.9.

- **CA-01.1** Dado un usuario activo con credenciales correctas, cuando inicia sesión, entonces se crea la sesión, se registra el evento y se redirige al dashboard de su rol.
- **CA-01.2** Dadas credenciales incorrectas, cuando intenta iniciar sesión, entonces recibe un mensaje genérico sin revelar si el usuario existe y el intento queda registrado.
- **CA-01.3** Dado un usuario desactivado, cuando intenta iniciar sesión, entonces se le deniega el acceso aunque la contraseña sea correcta.
- **CA-01.4** Dados 5 intentos fallidos en 15 minutos para un mismo usuario o dirección de origen, cuando intenta de nuevo, entonces el acceso se bloquea por 15 minutos.
- **CA-01.5** Dada una sesión inactiva durante 30 minutos, cuando el usuario realiza una petición, entonces se cierra la sesión y se le pide autenticarse de nuevo.
- **CA-01.6** Dado un usuario ya autenticado, cuando visita el login, entonces es redirigido a su dashboard.
- **CA-01.7** Dado un usuario con cambio de contraseña pendiente, cuando inicia sesión, entonces debe definir una nueva antes de operar.
- **CA-01.8** Dado un usuario autenticado, cuando cierra sesión, entonces la sesión se invalida y se redirige al login.
- **CA-01.9** Dado un usuario autenticado, cuando intenta acceder a una función fuera de su rol, entonces se le deniega y el intento queda registrado.

**Fuera de alcance:** SSO, LDAP, segundo factor y recuperación por correo.

---

### US-02 — Registrar entrada por escaneo

**Must** · Vigilante · **RF:** RF-02, RF-04, RF-07 · **RN:** RN-01, RN-06, RN-07, RN-09, RN-12, RN-18, RN-20, RN-21 · **RNF:** RNF-01, RNF-02

**Necesidad:** que la fila de portería no se detenga y que quede constancia de quién ingresó con qué equipo.

**Como** vigilante de portería **quiero** escanear la etiqueta del equipo y confirmar al aprendiz **para** registrar la entrada en menos de 3 segundos.

**Precondiciones:**
- Sesión activa con rol Vigilante o Administrador.
- Portería seleccionada (`Portería 1` o `Portería 2`).
- Etiqueta legible o búsqueda manual disponible.

**Flujo principal:**
1. El vigilante escanea el código del equipo.
2. El sistema identifica el equipo y muestra serial, marca, modelo, color y estado de custodia.
3. El vigilante ingresa o confirma el documento del aprendiz.
4. Si el aprendiz no existe, el sistema muestra el formulario mínimo.
5. El sistema valida documento, serial, marca y color; la foto es opcional.
6. El vigilante confirma.
7. El sistema registra la entrada con la hora oficial, aprendiz, vigilante y portería.
8. El sistema confirma visual y sonoramente en ≤ 3 s (p95) y deja listo el siguiente escaneo.

**Excepciones:**
- Código inexistente: error y opciones de buscar o registrar el equipo; no se crea un movimiento huérfano.
- Equipo inactivo: se advierte y no se permite la entrada hasta reactivarlo.
- Estancia abierta: se advierte con fecha, hora y vigilante; se permite continuar con observación y marca de anomalía.
- Doble escaneo en 5 segundos: no duplica y avisa que ya fue registrado.
- Campos obligatorios faltantes: no permite confirmar e indica el campo.
- Aprendiz no registrado: se crea con datos mínimos.
- Sin foto: se guarda normalmente.
- Lector sin lectura: se ofrece la búsqueda manual (US-04).

**Criterios de aceptación:**
- Camino feliz: CA-02.1.
- Validación: CA-02.5, CA-02.6, CA-02.7.
- Anomalía: CA-02.3.
- Duplicidad: CA-02.4.
- Código inexistente: CA-02.2.
- Permisos: CA-02.8.
- Rendimiento y experiencia: CA-02.9.
- Equipo inactivo: CA-02.10.

- **CA-02.1** Dado un código válido de un equipo sin estancia abierta, cuando el vigilante lo escanea y confirma el aprendiz, entonces se crea una `ENTRADA` con la hora oficial, aprendiz, vigilante y portería, y se confirma visualmente en ≤ 3 s (p95).
- **CA-02.2** Dado un código inexistente, cuando se escanea, entonces se muestra un error y las opciones de buscar o registrar el equipo; no se crea un movimiento huérfano.
- **CA-02.3** Dado un equipo con estancia abierta, cuando se escanea para entrar, entonces se advierte, se permite continuar y el movimiento se marca `ANOMALIA_SIN_SALIDA`.
- **CA-02.4** Dado un doble escaneo del mismo equipo en 5 segundos, cuando se procesa el segundo, entonces no se duplica el movimiento y se informa que ya fue registrado.
- **CA-02.5** Dados documento, serial, marca y color, cuando falta uno de estos campos obligatorios, entonces no se permite confirmar y se indica el campo faltante.
- **CA-02.6** Dado un documento de aprendiz no registrado, cuando se completa la entrada, entonces el aprendiz se crea con los datos mínimos y queda disponible para futuras consultas.
- **CA-02.7** Dado que no se adjunta fotografía, cuando se confirma la entrada, entonces el movimiento se guarda normalmente.
- **CA-02.8** Dado un usuario sin rol operativo o sin sesión, cuando intenta registrar una entrada, entonces se le deniega el acceso.
- **CA-02.9** Dado un escaneo válido, cuando se confirma la entrada, entonces la confirmación visual y sonora ocurre en ≤ 3 s (p95) y el foco vuelve al campo de escaneo.
- **CA-02.10** Dado un equipo inactivo, cuando se escanea, entonces se advierte y no se permite la entrada hasta reactivarlo.

**Fuera de alcance:** varios equipos en un movimiento; foto obligatoria; edición del movimiento por el Vigilante.

---

### US-03 — Registrar salida por escaneo

**Must** · Vigilante · **RF:** RF-03, RF-04 · **RN:** RN-02, RN-10, RN-12, RN-18, RN-20 · **RNF:** RNF-01, RNF-02

**Necesidad:** cerrar la estancia del equipo y liberar al aprendiz, con constancia de la salida.

**Como** vigilante **quiero** registrar la salida escaneando el código **para** cerrar la estancia y liberar al aprendiz.

**Precondiciones:**
- Sesión activa.
- Portería seleccionada.
- Equipo con estancia abierta.

**Flujo principal:**
1. El vigilante escanea el código.
2. El sistema identifica el equipo y la estancia abierta más reciente.
3. El sistema muestra el aprendiz y la entrada que se cerrará.
4. El vigilante confirma.
5. El sistema registra la salida con la hora oficial y cierra la estancia.
6. El sistema confirma visual y sonoramente y deja listo el siguiente escaneo.

**Excepciones:**
- Sin estancia abierta: se rechaza y se ofrece consultar el historial.
- Varias estancias abiertas: se cierra la más reciente y se marca `SALIDA_CON_ENTRADAS_PENDIENTES`.
- Doble escaneo en 5 segundos: no se crea una segunda salida.
- Salida después del cierre de jornada: se permite y el pendiente queda resuelto.
- Equipo inactivo con estancia abierta: se permite cerrar la estancia.
- Aprendiz distinto al de la entrada: se conserva el aprendiz de la entrada.

**Criterios de aceptación:**
- Camino feliz: CA-03.1.
- Sin estancia: CA-03.2.
- Varias estancias: CA-03.3.
- Duplicidad: CA-03.4.
- Fuera de jornada: CA-03.5.
- Permisos: CA-03.6.
- Rendimiento: CA-03.7.
- Equipo inactivo: CA-03.8.

- **CA-03.1** Dado un equipo con estancia abierta, cuando se escanea para salir, entonces se crea una `SALIDA` que cierra la estancia más reciente, conserva el aprendiz de esa entrada y se confirma en ≤ 3 s.
- **CA-03.2** Dado un equipo sin estancia abierta, cuando se intenta registrar la salida, entonces se rechaza con un mensaje que explica la situación y se ofrece consultar el historial.
- **CA-03.3** Dado un equipo con varias estancias abiertas por anomalía, cuando se registra la salida, entonces se cierra la más reciente, se marca `SALIDA_CON_ENTRADAS_PENDIENTES` y las anteriores quedan visibles para revisión.
- **CA-03.4** Dado un doble escaneo de salida en 5 segundos, cuando se procesa el segundo, entonces no se crea una segunda salida.
- **CA-03.5** Dado que la salida se registra después del cierre de jornada, cuando se confirma, entonces se permite la operación y el pendiente queda resuelto.
- **CA-03.6** Dado un usuario sin rol operativo o sin sesión, cuando intenta registrar una salida, entonces se le deniega el acceso.
- **CA-03.7** Dado un escaneo válido de salida, cuando se confirma, entonces la confirmación ocurre en ≤ 3 s (p95).
- **CA-03.8** Dado un equipo inactivo con estancia abierta, cuando se registra la salida, entonces se permite cerrar la estancia y se conserva el historial.

**Fuera de alcance:** salida sin entrada; edición del movimiento por el Vigilante.

---

### US-04 — Búsqueda manual de contingencia

**Must** · Vigilante · **RF:** RF-06 · **RN:** RN-09 · **RNF:** RNF-01, RNF-04

**Necesidad:** no bloquear la fila cuando la etiqueta está dañada o el lector falla.

**Como** vigilante **quiero** buscar por serial, documento, nombre, ficha o programa **para** continuar la operación sin el código.

**Precondiciones:**
- Sesión activa.
- Texto de búsqueda de al menos 3 caracteres.

**Flujo principal:**
1. El vigilante abre la búsqueda manual.
2. Ingresa serial, documento, nombre, ficha o programa.
3. El sistema muestra coincidencias parciales.
4. El vigilante selecciona el equipo o aprendiz.
5. Se abre el mismo flujo de entrada o salida que por escaneo.

**Excepciones:**
- Sin resultados: se ofrece registrar un equipo o aprendiz sin abandonar la pantalla.
- Varios resultados: se muestran documento, nombres, ficha y equipos asociados para desambiguar.
- Texto con mayúsculas, minúsculas o acentos: los resultados son equivalentes.
- Vigilante: solo ve los datos necesarios para operar.

**Criterios de aceptación:**
- Búsqueda: CA-04.1, CA-04.6, CA-04.7.
- Selección: CA-04.2.
- Sin resultados: CA-04.3, CA-04.8.
- Varios resultados: CA-04.4.
- Privacidad: CA-04.5.

- **CA-04.1** Dado un texto de al menos 3 caracteres, cuando se busca por serial, documento o nombre, entonces se muestran coincidencias parciales en ≤ 2 s.
- **CA-04.2** Dada una coincidencia, cuando se selecciona, entonces se abre el mismo flujo de entrada o salida que por escaneo.
- **CA-04.3** Dada una búsqueda sin resultados, entonces se ofrece registrar un equipo o aprendiz sin abandonar la pantalla.
- **CA-04.4** Dada una búsqueda por nombre con varios resultados, entonces se muestran documento, nombres, ficha y equipos asociados para desambiguar.
- **CA-04.5** Dado un Vigilante, cuando consulta resultados, entonces solo ve los datos necesarios para operar.
- **CA-04.6** Dada una búsqueda por ficha o programa, cuando se aplica, entonces se muestran las coincidencias correspondientes.
- **CA-04.7** Dado un texto con mayúsculas, minúsculas o acentos, cuando se busca, entonces los resultados son equivalentes.
- **CA-04.8** Dada una búsqueda sin resultados, entonces se muestra un estado vacío con acciones para registrar un equipo o un aprendiz.

**Fuera de alcance:** búsqueda avanzada por rangos o reportes.

---

### US-05 — Generar o reimprimir etiqueta

**Should** · Vigilante / Administrador · **RF:** RF-05 · **RN:** RN-13, RN-14 · **RNF:** RNF-04

**Necesidad:** que la etiqueta perdida o deteriorada se pueda reponer sin afectar el estado del equipo.

**Como** vigilante o administrador **quiero** generar o reimprimir la etiqueta **para** mantener el equipo identificable.

**Precondiciones:**
- Equipo registrado.
- Sesión activa.
- Impresora o etiqueta preimpresa disponible.

**Flujo principal:**
1. El usuario busca el equipo.
2. Solicita la etiqueta.
3. El sistema muestra una vista previa.
4. El usuario elige el motivo.
5. El sistema imprime y registra la generación o reimpresión.

**Excepciones:**
- Falla de impresión: se informa y se permite reintentar sin afectar el equipo.
- Usuario no autenticado: se deniega el acceso.
- Equipo inexistente: se informa y se ofrece registrarlo.
- Datos incompletos: se indica qué falta antes de imprimir.

**Criterios de aceptación:**
- Formato: CA-05.1, CA-05.5.
- Registro: CA-05.2, CA-05.7.
- Falla: CA-05.3.
- Permisos: CA-05.4.
- Vista previa: CA-05.6.

- **CA-05.1** Dado un equipo registrado, cuando se solicita la etiqueta, entonces se genera un Code128 `GD-<serial>` con los datos legibles del equipo.
- **CA-05.2** Dada una generación o reimpresión, cuando se confirma, entonces se registra el usuario, la fecha, el equipo y el motivo.
- **CA-05.3** Dada una falla de impresión, entonces se informa el error y se permite reintentar sin afectar el estado del equipo.
- **CA-05.4** Dado un usuario no autenticado, cuando intenta generar una etiqueta, entonces se le deniega el acceso.
- **CA-05.5** Dada una etiqueta, entonces incluye código de barras, serial legible, marca, modelo y color del equipo.
- **CA-05.6** Dado un equipo, cuando se solicita la etiqueta, entonces se muestra una vista previa antes de imprimir.
- **CA-05.7** Dada una reimpresión, entonces se exige un motivo de la lista definida y se registra en la bitácora.

**Fuera de alcance:** diseño gráfico de etiquetas; impresión masiva.

---

### US-06 — Advertir anomalía por salida no registrada

**Must** · Vigilante · **RF:** RF-08 · **RN:** RN-01, RN-15, RN-22 · **RNF:** RNF-01

**Necesidad:** decidir con información cuando un equipo no registró su salida previa y dejar constancia.

**Como** vigilante **quiero** que el sistema me advierta **para** decidir con información y dejar constancia.

**Precondiciones:**
- Equipo con estancia abierta de la jornada actual o anterior.

**Flujo principal:**
1. El vigilante escanea el código.
2. El sistema detecta la estancia abierta.
3. Muestra la fecha, hora y vigilante de la entrada pendiente.
4. El vigilante agrega una observación y confirma, o cancela.
5. Al confirmar, se crea la entrada con marca de anomalía.
6. La anomalía aparece en el dashboard del Administrador.

**Excepciones:**
- Cancelación: no se crea ningún movimiento.
- Varias estancias abiertas: se muestra la más reciente y se listan las anteriores.
- Estancia de jornada anterior: se advierte con la fecha.
- Anomalía histórica: el equipo muestra una insignia hasta que el Administrador la revise.

**Criterios de aceptación:**
- Advertencia: CA-06.1.
- Confirmación: CA-06.2, CA-06.6.
- Dashboard: CA-06.3.
- Revisión: CA-06.4.
- Cancelación: CA-06.5.
- Permisos: CA-06.7.
- Historial: CA-06.8.

- **CA-06.1** Dado un equipo con estancia abierta de la jornada actual o anterior, cuando se escanea para entrar, entonces se advierte antes de confirmar e indica la fecha de la entrada pendiente.
- **CA-06.2** Dada la advertencia, cuando el vigilante confirma, entonces el acceso se permite y el movimiento queda marcado `ANOMALIA_SIN_SALIDA` con las observaciones ingresadas.
- **CA-06.3** Dada una anomalía registrada, cuando el Administrador abre el dashboard, entonces la ve con equipo, aprendiz, fecha y vigilante.
- **CA-06.4** Dada una anomalía, cuando el Administrador la revisa, entonces registra la revisión con auditoría; no puede eliminarla ni modificar el movimiento.
- **CA-06.5** Dado que el vigilante cancela la operación, entonces no se crea ningún movimiento.
- **CA-06.6** Dada una anomalía, cuando el vigilante confirma, entonces la observación es obligatoria y se guarda con el movimiento.
- **CA-06.7** Dado un Vigilante, cuando intenta revisar una anomalía, entonces se le deniega el acceso.
- **CA-06.8** Dado un equipo fuera con anomalías históricas, entonces se muestra una insignia hasta que el Administrador las revise.

**Fuera de alcance:** bloqueo automático del ingreso; notificación al aprendiz.

---

### US-07 — Dashboard operativo

**Must** · Administrador / Vigilante · **RF:** RF-09 · **RN:** RN-11, RN-20 · **RNF:** RNF-03, RNF-10

**Necesidad:** ver el estado de la operación durante la jornada y actuar a tiempo.

**Como** administrador **quiero** ver los equipos dentro, las salidas pendientes y las anomalías **para** actuar durante la jornada.

**Precondiciones:**
- Sesión activa.
- Rol Administrador o Vigilante.

**Flujo principal:**
1. El usuario abre el dashboard.
2. Ve equipos dentro ahora, entradas del día, salidas del día, salidas pendientes y anomalías abiertas.
3. Aplica filtros de fecha y portería.
4. Selecciona un equipo o una anomalía para ver el detalle.
5. El dashboard se actualiza sin recargar manualmente.

**Excepciones:**
- Día sin movimientos: estado vacío sin error.
- Vigilante: solo ve su jornada y portería.
- Datos desactualizados: se indica la última actualización.
- Cierre de jornada: las estancias abiertas aparecen como pendientes.

**Criterios de aceptación:**
- Métricas: CA-07.1, CA-07.7.
- Actualización: CA-07.2.
- Anomalías: CA-07.3.
- Alcance por rol: CA-07.4.
- Filtros: CA-07.5.
- Cierre: CA-07.6.
- Estado vacío: CA-07.8.
- Detalle: CA-07.9.

- **CA-07.1** Dado el dashboard, entonces muestra equipos dentro ahora, entradas del día, salidas del día, salidas pendientes y anomalías abiertas.
- **CA-07.2** Dado que ocurre un movimiento, cuando se actualiza el dashboard, entonces el cambio se refleja en ≤ 30 s sin recargar manualmente.
- **CA-07.3** Dado un listado de anomalías, entonces muestra equipo, aprendiz, tipo, fecha/hora, portería y vigilante.
- **CA-07.4** Dado un Vigilante, entonces solo ve las alertas de su jornada y portería; el Administrador ve todas.
- **CA-07.5** Dados los filtros de fecha y portería, cuando se aplican, entonces las cifras y listados se recalculan de forma consistente.
- **CA-07.6** Dado el cierre de jornada, entonces las estancias abiertas aparecen como pendientes y permanecen visibles hasta su salida o revisión.
- **CA-07.7** Dado el dashboard, entonces cada métrica muestra su definición y el periodo que cubre.
- **CA-07.8** Dado un día sin movimientos, entonces se muestra un estado vacío sin error.
- **CA-07.9** Dado un listado del dashboard, cuando se selecciona un equipo, entonces se abre su detalle de custodia e historial.

**Fuera de alcance:** analítica predictiva; tableros personalizables.

---

### US-08 — Consultar y filtrar historial

**Must** · Administrador / Vigilante · **RF:** RF-15 · **RN:** RN-02 · **RNF:** RNF-01, RNF-04

**Necesidad:** verificar qué pasó con un equipo o un aprendiz y sustentar una investigación.

**Como** usuario **quiero** consultar y filtrar el historial **para** verificar qué pasó con un equipo o un aprendiz.

**Precondiciones:**
- Sesión activa.

**Flujo principal:**
1. El usuario abre el historial.
2. Aplica filtros de serial, documento, nombre, rango de fechas, tipo, anomalía y vigilante.
3. Navega por los resultados paginados.
4. Abre el detalle de un movimiento.
5. Consulta sus campos, correcciones y enlace a la auditoría.

**Excepciones:**
- Rango de fechas inválido: error y no se ejecuta la consulta.
- Sin resultados: estado vacío con los filtros aplicados.
- Vigilante: solo lectura, sin opciones de edición.
- Cualquier rol: no existe acción para eliminar.

**Criterios de aceptación:**
- Paginación: CA-08.1.
- Filtros: CA-08.2.
- Detalle: CA-08.3.
- Solo lectura: CA-08.4.
- Sin eliminación: CA-08.5.
- Orden: CA-08.6.
- Rango inválido: CA-08.7.
- Estado vacío: CA-08.8.

- **CA-08.1** Dado el historial, cuando se carga, entonces muestra movimientos paginados de 25 en 25, del más reciente al más antiguo.
- **CA-08.2** Dados los filtros de serial, documento, nombre, rango de fechas, tipo, anomalía y vigilante, cuando se aplican, entonces el resultado cumple todos los criterios.
- **CA-08.3** Dado un movimiento, cuando se abre su detalle, entonces se muestran todos sus campos, sus correcciones y el enlace a la auditoría.
- **CA-08.4** Dado un Vigilante, entonces consulta el historial en modo lectura y no ve opciones de edición.
- **CA-08.5** Dado cualquier rol, entonces la interfaz no presenta acción para eliminar un movimiento.
- **CA-08.6** Dado el historial, cuando se ordena por fecha, entonces el orden se mantiene al paginar.
- **CA-08.7** Dado un rango de fechas inválido, entonces se muestra un error y no se ejecuta la consulta.
- **CA-08.8** Dada una consulta sin resultados, entonces se muestra un estado vacío con los filtros aplicados.

**Fuera de alcance:** exportación CSV/Excel; borrado de registros.

---

### US-09 — Editar un registro erróneo con auditoría

**Must** · Administrador · **RF:** RF-10 · **RN:** RN-02, RN-08, RN-15 · **RNF:** RNF-06, RNF-11

**Necesidad:** corregir datos mal digitados sin borrar el original ni perder la trazabilidad.

**Como** administrador **quiero** corregir datos mal digitados **para** mantener la integridad sin borrar el original.

**Precondiciones:**
- Sesión con rol Administrador.
- Movimiento existente.

**Flujo principal:**
1. El Administrador abre el detalle de un movimiento.
2. Selecciona "Corregir".
3. Modifica solo los campos permitidos.
4. Ingresa un motivo de al menos 10 caracteres.
5. El sistema valida el rol, el motivo y que los valores mostrados sigan vigentes.
6. Guarda la corrección y registra el evento en la bitácora.
7. El movimiento original permanece intacto.

**Excepciones:**
- Vigilante: se le deniega aunque conozca la dirección de la pantalla.
- Campos no permitidos: no se pueden modificar.
- Motivo corto: no se permite guardar.
- Edición concurrente: se detecta el conflicto y se pide recargar.
- Serial duplicado: se rechaza y se explica.
- Cambio de serial: se audita y obliga a regenerar la etiqueta.

**Criterios de aceptación:**
- Permisos: CA-09.1.
- Campos permitidos: CA-09.2.
- Motivo: CA-09.3.
- Corrección y auditoría: CA-09.4.
- Conflicto: CA-09.5.
- Sin eliminación: CA-09.6.
- Historial de correcciones: CA-09.7.
- Cambio de serial: CA-09.8.

- **CA-09.1** Dado un Vigilante, cuando intenta acceder a la edición, entonces recibe una denegación aunque conozca la dirección de la pantalla.
- **CA-09.2** Dado un movimiento, cuando el Administrador lo edita, entonces puede cambiar los datos del aprendiz, el serial y los datos del equipo tal como quedaron registrados, la portería y las observaciones; no puede cambiar el tipo, la fecha/hora ni el vigilante original.
- **CA-09.3** Dada una edición, cuando se guarda, entonces se exige un motivo de al menos 10 caracteres.
- **CA-09.4** Dada una edición confirmada, entonces se conserva el movimiento, se registra la corrección con valor anterior y nuevo, y se crea un evento en la bitácora de auditoría.
- **CA-09.5** Dada una edición concurrente, cuando el valor actual difiere del mostrado al abrir el formulario, entonces se detecta el conflicto y se pide recargar.
- **CA-09.6** Dado cualquier movimiento, entonces no existe opción de eliminarlo.
- **CA-09.7** Dado un movimiento corregido, cuando se abre su detalle, entonces se muestra el historial de correcciones con usuario, fecha, campo y motivo.
- **CA-09.8** Dado un cambio de serial, entonces se exige motivo, se audita y se obliga a regenerar la etiqueta.

**Fuera de alcance:** edición de la hora, del tipo o del vigilante original; eliminación.

---

### US-10 — Generar reportes PDF

**Must** · Administrador · **RF:** RF-13 · **RN:** RN-16 · **RNF:** RNF-01, RNF-04

**Necesidad:** analizar el flujo y sustentar auditorías con un documento institucional.

**Como** administrador **quiero** generar reportes PDF con membrete **para** analizar el flujo y sustentar auditorías.

**Precondiciones:**
- Sesión con rol Administrador.
- Periodo o filtros seleccionados.

**Flujo principal:**
1. El Administrador elige el tipo de reporte y el periodo.
2. Aplica filtros de portería si aplica.
3. Solicita la generación.
4. El sistema genera el PDF con membrete y métricas.
5. El Administrador lo descarga.
6. La generación queda registrada en auditoría.

**Excepciones:**
- Periodo sin movimientos: PDF con métricas en cero y mensaje, sin error.
- Volumen alto: se mantiene el umbral de tiempo.
- Periodo inválido: se informa y no se genera.
- Vigilante: se le deniega el acceso.

**Criterios de aceptación:**
- Periodos: CA-10.1.
- Membrete: CA-10.2.
- Métricas: CA-10.3.
- Sin datos: CA-10.4.
- Auditoría: CA-10.5.
- Rendimiento: CA-10.6.
- Archivo: CA-10.7.
- Filtros: CA-10.8.
- Permisos: CA-10.9.

- **CA-10.1** Dado un periodo (diario, semanal, mensual, anual, rango libre o histórico), cuando se solicita, entonces se genera un PDF con ese alcance.
- **CA-10.2** Dado el PDF, entonces incluye logo y nombre del SENA, regional, título, periodo, fecha/hora de generación, usuario y numeración de páginas.
- **CA-10.3** Dado el reporte, entonces incluye total de movimientos, entradas, salidas, equipos dentro al corte, pendientes, anomalías por tipo, estancia promedio, top 10 de equipos y distribución por hora y portería.
- **CA-10.4** Dado un periodo sin movimientos, entonces se genera el PDF con métricas en cero y un mensaje, sin error.
- **CA-10.5** Dada una generación, entonces queda registrada en auditoría con usuario, periodo y filtros.
- **CA-10.6** Dado un volumen de hasta 10 000 movimientos, entonces el PDF se genera en ≤ 10 s.
- **CA-10.7** Dado el archivo, entonces se descarga como `GERDIS_<tipo>_<desde>_<hasta>.pdf`.
- **CA-10.8** Dado el reporte, cuando se filtra por portería, entonces las métricas y listados se recalculan.
- **CA-10.9** Dado un Vigilante, cuando intenta generar un reporte, entonces se le deniega el acceso.

**Fuera de alcance:** firma digital; exportación CSV/Excel; envío automático por correo.

---

### US-11 — Gestionar usuarios y roles

**Must** · Administrador · **RF:** RF-12 · **RN:** RN-04, RN-05, RN-19 · **RNF:** RNF-06

**Necesidad:** mantener el control de acceso y evitar cuentas huérfanas o sin supervisión.

**Como** administrador **quiero** crear, editar, desactivar y restablecer cuentas **para** mantener el control de acceso.

**Precondiciones:**
- Sesión con rol Administrador.

**Flujo principal:**
1. El Administrador abre la gestión de usuarios.
2. Crea una cuenta con nombre, correo único, rol y contraseña temporal.
3. Edita nombre, correo o rol.
4. Desactiva o reactiva cuentas.
5. Restablece la contraseña de un usuario.
6. Cada operación queda auditada.

**Excepciones:**
- Correo duplicado: se rechaza.
- Contraseña débil: se rechaza con mensaje claro.
- Último Administrador activo: no se puede desactivar ni cambiar de rol.
- Autodesactivación: se bloquea.
- Vigilante: se le deniega el acceso.

**Criterios de aceptación:**
- Creación: CA-11.1.
- Contraseña: CA-11.2.
- Edición: CA-11.3.
- Desactivación: CA-11.4.
- Último Administrador: CA-11.5.
- Sin eliminación: CA-11.6.
- Auditoría sin contraseñas: CA-11.7.
- Restablecimiento: CA-11.8.
- Autodesactivación: CA-11.9.

- **CA-11.1** Dado el formulario de creación, cuando se guarda con nombre, correo único, rol y contraseña temporal, entonces la cuenta queda activa y debe cambiar la contraseña en el primer ingreso.
- **CA-11.2** Dada una contraseña, cuando no cumple 12 caracteres con mayúscula, minúscula, número y símbolo, entonces se rechaza con un mensaje claro.
- **CA-11.3** Dado un usuario existente, cuando el Administrador cambia nombre, correo o rol, entonces el cambio se guarda y se audita.
- **CA-11.4** Dado un usuario, cuando se desactiva, entonces no puede iniciar sesión y su historial se conserva.
- **CA-11.5** Dado el último Administrador activo, cuando se intenta desactivar o cambiar de rol, entonces la operación se bloquea.
- **CA-11.6** Dado un usuario, entonces no existe opción de eliminación física.
- **CA-11.7** Dada cualquier operación sobre usuarios, entonces la contraseña nunca aparece en la auditoría.
- **CA-11.8** Dado un usuario, cuando el Administrador restablece su contraseña, entonces se asigna una temporal y se obliga el cambio en el siguiente ingreso.
- **CA-11.9** Dado el Administrador autenticado, cuando intenta desactivarse a sí mismo, entonces la operación se bloquea.

**Fuera de alcance:** eliminación de usuarios; autenticación externa.

---

### US-12 — Consultar la auditoría

**Should** (la consulta; el registro es `Must`) · Administrador · **RF:** RF-14 · **RN:** RN-02 · **RNF:** RNF-07, RNF-10

**Necesidad:** investigar incidentes y demostrar cumplimiento institucional.

**Como** administrador **quiero** revisar la auditoría **para** investigar incidentes y demostrar cumplimiento.

**Precondiciones:**
- Sesión con rol Administrador.

**Flujo principal:**
1. El Administrador abre el módulo de auditoría.
2. Aplica filtros de usuario, acción, entidad y rango de fechas.
3. Navega por los eventos paginados.
4. Abre el detalle de un evento.
5. Consulta valores anteriores y nuevos, sin datos sensibles.

**Excepciones:**
- Sin resultados: estado vacío con los filtros aplicados.
- Datos sensibles: se enmascaran.
- Cualquier rol: no existe acción para editar o eliminar.

**Criterios de aceptación:**
- Paginación: CA-12.1.
- Filtros: CA-12.2.
- Detalle: CA-12.3.
- Sin edición ni eliminación: CA-12.4.
- Login fallido: CA-12.5.
- Retención: CA-12.6.
- Datos sensibles: CA-12.7.

- **CA-12.1** Dado el módulo de auditoría, cuando se carga, entonces muestra eventos paginados con usuario, acción, entidad, fecha/hora y dirección de origen.
- **CA-12.2** Dados los filtros de usuario, acción, entidad y rango de fechas, cuando se aplican, entonces el resultado es consistente.
- **CA-12.3** Dado un evento, cuando se abre, entonces se ven los valores anteriores y nuevos, sin datos sensibles como contraseñas.
- **CA-12.4** Dado cualquier rol, entonces no existe acción para editar o eliminar un evento de auditoría.
- **CA-12.5** Dado un inicio de sesión fallido, entonces queda registrado con dirección de origen y fecha/hora.
- **CA-12.6** Dado un evento de auditoría, entonces se conserva por el periodo institucional definido y no se elimina.
- **CA-12.7** Dado un evento con datos personales, entonces se muestran solo los necesarios y se enmascaran los sensibles.

**Fuera de alcance:** exportación de auditoría; edición de eventos.

---

### US-13 — Gestionar equipos

**Must** · Administrador · **RF:** RF-16 · **RN:** RN-08, RN-13, RN-14, RN-18, RN-22, RN-23 · **RNF:** RNF-06, RNF-11

**Necesidad:** mantener actualizado el catálogo de equipos y su etiqueta para que la operación de portería no falle.

**Como** administrador **quiero** registrar, editar y desactivar equipos **para** que el catálogo refleje la realidad y las etiquetas sean confiables.

**Precondiciones:**
- Sesión con rol Administrador.
- Datos del equipo.
- Etiqueta disponible.

**Flujo principal:**
1. El Administrador abre el catálogo.
2. Busca o lista equipos.
3. Crea un equipo con serial, marca y color; modelo y propietario son opcionales.
4. Edita los datos permitidos.
5. Genera o regenera la etiqueta.
6. Desactiva equipos fuera de servicio.

**Excepciones:**
- Serial duplicado: se rechaza.
- Datos obligatorios faltantes: no se permite guardar.
- Cambio de serial con movimientos: se audita y obliga a regenerar la etiqueta.
- Equipo con estancia abierta: se advierte antes de desactivar.
- Vigilante: solo puede dar de alta el equipo mínimo durante una entrada.

**Criterios de aceptación:**
- Listado: CA-13.1.
- Alta: CA-13.2.
- Unicidad: CA-13.3.
- Edición: CA-13.4.
- Desactivación: CA-13.5.
- Estancia abierta: CA-13.6.
- Cambio de serial: CA-13.7.
- Permisos: CA-13.8.

- **CA-13.1** Dado el catálogo de equipos, cuando se carga, entonces muestra equipos paginados con filtros por serial, marca, estado y propietario.
- **CA-13.2** Dado el formulario de alta, cuando se guarda con serial, marca y color, entonces el equipo queda activo; modelo y propietario son opcionales.
- **CA-13.3** Dado un serial existente, cuando se intenta registrar de nuevo, entonces se rechaza por duplicado.
- **CA-13.4** Dado un equipo, cuando el Administrador edita sus datos, entonces el cambio se guarda y se audita.
- **CA-13.5** Dado un equipo, cuando se desactiva, entonces no se elimina y su historial se conserva.
- **CA-13.6** Dado un equipo con estancia abierta, cuando se intenta desactivar, entonces se advierte y se exige confirmación.
- **CA-13.7** Dado un cambio de serial, cuando se guarda, entonces se exige motivo, se audita y se obliga a regenerar la etiqueta.
- **CA-13.8** Dado un Vigilante, cuando intenta editar o desactivar un equipo, entonces se le deniega; solo puede dar de alta el equipo mínimo durante una entrada.

**Fuera de alcance:** inventario, mantenimiento y asignación permanente.

---

### US-14 — Gestionar aprendices

**Should** · Administrador · **RF:** RF-17 · **RN:** RN-09, RN-17 · **RNF:** RNF-06, RNF-12

**Necesidad:** mantener los datos del aprendiz actualizados sin perder el histórico.

**Como** administrador **quiero** consultar, editar y desactivar aprendices **para** que los datos de contacto y formación estén vigentes.

**Precondiciones:**
- Sesión con rol Administrador.
- Aprendiz existente.

**Flujo principal:**
1. El Administrador abre el catálogo de aprendices.
2. Busca por documento, nombre o ficha.
3. Consulta el detalle y los equipos asociados.
4. Edita los datos permitidos.
5. Desactiva aprendices cuando corresponda.

**Excepciones:**
- Documento duplicado: se rechaza.
- Datos obligatorios faltantes: no se permite guardar.
- Vigilante: solo alta mínima en entrada.
- Aprendiz con estancia abierta: se advierte antes de desactivar.

**Criterios de aceptación:**
- Búsqueda: CA-14.1.
- Detalle: CA-14.2.
- Edición: CA-14.3.
- Desactivación: CA-14.4.
- Permisos: CA-14.5.
- Datos obligatorios: CA-14.6.
- Privacidad: CA-14.7.

- **CA-14.1** Dado el catálogo de aprendices, cuando se busca por documento, nombre o ficha, entonces se muestran las coincidencias.
- **CA-14.2** Dado un aprendiz, cuando se abre su detalle, entonces se muestran sus datos y los equipos asociados.
- **CA-14.3** Dado un aprendiz, cuando el Administrador edita sus datos, entonces el cambio se guarda y se audita.
- **CA-14.4** Dado un aprendiz, cuando se desactiva, entonces no puede registrar nuevos movimientos y su historial se conserva.
- **CA-14.5** Dado un Vigilante, cuando registra una entrada de un aprendiz no existente, entonces solo puede crear el registro mínimo; la edición posterior es del Administrador.
- **CA-14.6** Dado el formulario, cuando faltan documento, nombres o apellidos, entonces no se permite guardar; ficha, programa y contacto son opcionales.
- **CA-14.7** Dado un Vigilante, cuando consulta un aprendiz, entonces solo ve los datos necesarios para operar.

**Fuera de alcance:** integración con SOFIA Plus o Zajuna; eliminación de aprendices.

---

### US-15 — Cierre de jornada y pendientes

**Must** · Administrador / Sistema · **RF:** RF-09 · **RN:** RN-11, RN-15, RN-22 · **RNF:** RNF-03, RNF-10

**Necesidad:** saber qué equipos quedaron dentro al finalizar la jornada y dejar constancia para gestionarlos.

**Como** administrador **quiero** que el sistema cierre la jornada y me muestre los pendientes **para** gestionar su salida o revisión.

**Precondiciones:**
- Jornada y calendario configurados.
- Proceso automático activo o sesión de Administrador.

**Flujo principal:**
1. A la hora de cierre, el Sistema identifica las estancias abiertas.
2. Registra el cierre del día y marca las estancias como pendientes.
3. El dashboard muestra las salidas pendientes.
4. El Administrador puede ejecutar el cierre manualmente con un motivo.
5. El Administrador revisa los pendientes y registra notas.

**Excepciones:**
- Cierre ya ejecutado: repetirlo no duplica registros ni pendientes.
- Día no operativo: no se genera cierre automático.
- Fallo del proceso: se alerta y el dashboard puede recalcular los pendientes.
- Sin pendientes: el cierre se registra con cero pendientes.
- Vigilante: no puede ejecutar el cierre.

**Criterios de aceptación:**
- Cierre automático: CA-15.1.
- Cierre manual: CA-15.2.
- Pendientes: CA-15.3.
- Repetición: CA-15.4.
- Revisión: CA-15.5.
- Calendario: CA-15.6.
- Fallo: CA-15.7.
- Permisos: CA-15.8.

- **CA-15.1** Dada la jornada configurada, cuando llega la hora de cierre, entonces el Sistema registra el cierre y marca las estancias abiertas como pendientes.
- **CA-15.2** Dado el Administrador, cuando ejecuta el cierre manual, entonces se solicita un motivo y la acción queda auditada.
- **CA-15.3** Dado un cierre, entonces las salidas pendientes quedan visibles en el dashboard hasta su salida o revisión.
- **CA-15.4** Dado un cierre ya ejecutado, cuando se repite el proceso, entonces no se duplican registros ni pendientes.
- **CA-15.5** Dado un pendiente, cuando el Administrador lo revisa, entonces registra una nota y la revisión queda auditada sin modificar el movimiento.
- **CA-15.6** Dado un día no operativo, cuando se configura en el calendario, entonces no se genera cierre automático.
- **CA-15.7** Dado un fallo del proceso automático, entonces se alerta al Administrador y el dashboard puede recalcular los pendientes.
- **CA-15.8** Dado un Vigilante, cuando intenta ejecutar el cierre, entonces se le deniega el acceso.

**Fuera de alcance:** cierre por sede; cierre automático de estancias.

---

### US-16 — Cambiar o restablecer contraseña

**Must** · Todos · **RF:** RF-18 · **RN:** RN-19 · **RNF:** RNF-06

**Necesidad:** proteger las cuentas y permitir el cambio obligatorio sin depender del correo electrónico.

**Como** usuario **quiero** cambiar mi contraseña **para** mantener mi cuenta segura. **Como** administrador **quiero** restablecer la contraseña de un usuario **para** devolverle el acceso.

**Precondiciones:**
- Sesión activa para el cambio propio.
- Cuenta existente para el restablecimiento por Administrador.

**Flujo principal:**
1. El usuario cambia su contraseña con la actual.
2. El sistema valida la política de contraseña.
3. El sistema guarda la nueva y audita el cambio.
4. Si el cambio es obligatorio, se solicita al iniciar sesión.
5. El Administrador puede restablecer una contraseña temporal.
6. El usuario debe cambiarla en el siguiente ingreso.

**Excepciones:**
- Contraseña actual incorrecta: se rechaza.
- Contraseña débil: se rechaza con mensaje claro.
- Reutilización de la última contraseña: se rechaza.
- Usuario no autenticado: no puede cambiar la contraseña.
- Vigilante: no puede restablecer la contraseña de otro usuario.

**Criterios de aceptación:**
- Cambio propio: CA-16.1.
- Política: CA-16.2.
- Primer ingreso: CA-16.3.
- Restablecimiento: CA-16.4.
- Reutilización: CA-16.5.
- Auditoría: CA-16.6.
- Sesiones: CA-16.7.

- **CA-16.1** Dado un usuario autenticado, cuando cambia su contraseña con la actual, entonces se guarda la nueva y se audita el cambio.
- **CA-16.2** Dada una contraseña nueva, cuando no cumple 12 caracteres con mayúscula, minúscula, número y símbolo, entonces se rechaza con un mensaje claro.
- **CA-16.3** Dado un usuario con cambio pendiente, cuando inicia sesión, entonces debe definir una nueva contraseña antes de operar.
- **CA-16.4** Dado un usuario, cuando el Administrador restablece su contraseña, entonces se asigna una temporal y se obliga el cambio.
- **CA-16.5** Dada una contraseña nueva, cuando coincide con la última usada, entonces se rechaza.
- **CA-16.6** Dada cualquier operación de contraseña, entonces la contraseña nunca aparece en la bitácora.
- **CA-16.7** Dado un cambio de contraseña, entonces se cierran las demás sesiones activas del usuario.

**Fuera de alcance:** recuperación por correo electrónico; segundo factor; preguntas de seguridad.

---

### US-17 — Recibir ayuda guiada en la interfaz

**Should** · Todos · **RF:** RF-19 · **RN:** — · **RNF:** RNF-04, RNF-09

**Necesidad:** comprender cada pantalla sin depender de capacitación permanente y sin interrumpir la operación.

**Como** usuario nuevo **quiero** un recorrido guiado por la pantalla **para** aprender a usarla sin ayuda externa. **Como** usuario recurrente **quiero** activar y cerrar la ayuda **para** consultar un paso sin perder mi trabajo.

**Precondiciones:**
- La pantalla de acceso o una pantalla principal está visible.
- La ayuda está disponible en el selector de rol, los accesos y los paneles de portería y administración.

**Flujo principal:**
1. El usuario activa la ayuda desde un botón visible o un atajo de teclado.
2. El sistema resalta el elemento correspondiente y muestra una explicación breve en español.
3. El usuario avanza, retrocede o cierra el recorrido.
4. Al cerrar, el foco vuelve al elemento desde donde inició.
5. El sistema recuerda que el recorrido ya se vio, sin impedir repetirlo.

**Excepciones:**
- El usuario cierra la ayuda a mitad del recorrido: no se altera ningún dato.
- El recorrido se activa con teclado: se puede completar sin ratón.
- La ventana cambia de tamaño: el resaltado se recalcula.
- `prefers-reduced-motion` activo: el recorrido no anima.
- La ayuda no está disponible en una pantalla: el botón no se muestra.

**Criterios de aceptación:**
- Activación: CA-17.1.
- Navegación: CA-17.2.
- No bloqueo: CA-17.3.
- Foco: CA-17.4.
- Persistencia: CA-17.5.
- Movimiento: CA-17.6.
- Rendimiento: CA-17.7.

- **CA-17.1** Dada una pantalla con ayuda disponible, cuando el usuario activa el botón o el atajo, entonces el recorrido inicia en el primer paso y resalta el elemento correspondiente.
- **CA-17.2** Dado un recorrido activo, cuando el usuario usa siguiente, anterior o cerrar con ratón o teclado, entonces el recorrido responde sin recargar la página.
- **CA-17.3** Dado un recorrido activo, cuando el usuario lo completa o lo cierra, entonces no se envía, guarda ni modifica ningún dato del sistema.
- **CA-17.4** Dado un recorrido cerrado, entonces el foco vuelve al elemento que lo activó.
- **CA-17.5** Dado un usuario que ya completó un recorrido, cuando vuelve a la pantalla, entonces puede repetirlo y el sistema recuerda que ya lo vio.
- **CA-17.6** Dado `prefers-reduced-motion` activo, cuando se inicia el recorrido, entonces no hay animación y el contenido sigue siendo legible.
- **CA-17.7** Dada la carga inicial de una pantalla, cuando el usuario no activa la ayuda, entonces la librería del recorrido no se descarga ni afecta el primer render.

**Fuera de alcance:** tutoriales en video; ayuda colaborativa; traducción a otros idiomas.

---

## 6. Requisitos funcionales

| ID | Nombre | Prioridad | US |
| --- | --- | --- | --- |
| `RF-01` | Autenticación y sesiones | Must | US-01, US-16 |
| `RF-02` | Registro de entrada | Must | US-02 |
| `RF-03` | Registro de salida | Must | US-03 |
| `RF-04` | Lectura de código de barras 1D/2D | Must | US-02, US-03, US-05 |
| `RF-05` | Etiquetas Code128 y reimpresión | Should | US-05 |
| `RF-06` | Búsqueda de contingencia | Must | US-04 |
| `RF-07` | Evidencia fotográfica opcional | Could | US-02 |
| `RF-08` | Anomalías por salida no registrada | Must | US-06 |
| `RF-09` | Cierre de jornada y pendientes (automático y manual) | Must | US-07, US-15 |
| `RF-10` | Edición auditada | Must | US-09 |
| `RF-11` | Prohibición de eliminación | Must | Todas |
| `RF-12` | Gestión de usuarios y roles | Must | US-11 |
| `RF-13` | Reportes PDF | Must | US-10 |
| `RF-14` | Auditoría inmutable | Must | US-12 |
| `RF-15` | Consulta y filtrado de historial | Must | US-08 |
| `RF-16` | Gestión de equipos | Must | US-13 |
| `RF-17` | Gestión de aprendices | Should | US-14 |
| `RF-18` | Cambio y restablecimiento de contraseña | Must | US-16 |
| `RF-19` | Ayuda guiada contextual | Should | US-17 |

La correspondencia con la Ficha Técnica original está en el [Anexo A](./anexos/A-equivalencia-requerimientos.md).

---

## 7. Reglas de negocio

| ID | Regla | Verificación |
| --- | --- | --- |
| `RN-01` | Ninguna anomalía bloquea el ingreso: se advierte, se permite y se marca. | CA-02.3, CA-06.2 |
| `RN-02` | Movimientos y auditoría no se eliminan ni modifican; las correcciones son registros nuevos. | Permisos y pruebas |
| `RN-03` | La hora oficial de todo movimiento la asigna el sistema; nadie puede enviarla ni editarla. | CA-02.1, CA-03.1 |
| `RN-04` | Siempre debe existir al menos un Administrador activo. | CA-11.5 |
| `RN-05` | Los usuarios retirados se desactivan; nunca se borran. | CA-11.4, CA-11.9 |
| `RN-06` | Para entrar se requieren documento, serial, marca y color; la foto es opcional. | CA-02.5 |
| `RN-07` | La evidencia se guarda en almacenamiento privado y se accede con un enlace temporal autorizado. | Revisión de privacidad |
| `RN-08` | El serial es único y no se reutiliza; su corrección es auditada y obliga a regenerar la etiqueta. | CA-13.3, CA-13.7 |
| `RN-09` | El aprendiz se identifica por documento: si no existe se crea, si existe se actualizan sus datos. | CA-02.6, CA-14.1 |
| `RN-10` | Toda `SALIDA` cierra exactamente una `ENTRADA` abierta, la más reciente. | CA-03.1, CA-03.2 |
| `RN-11` | A las 22:00 se marcan las estancias abiertas como pendientes; el cierre puede repetirse sin duplicar registros. | CA-07.6, CA-15.1, CA-15.4 |
| `RN-12` | Un segundo escaneo del mismo equipo y tipo en 5 segundos no crea otro movimiento. | CA-02.4, CA-03.4 |
| `RN-13` | La etiqueta es Code128 `GD-<serial>` y muestra el serial legible. | CA-05.1 |
| `RN-14` | Toda impresión o reimpresión queda registrada con motivo. | CA-05.2, CA-05.7 |
| `RN-15` | Solo el Administrador revisa anomalías y pendientes; la acción se audita y no borra nada. | CA-06.4, CA-15.5 |
| `RN-16` | El reporte refleja los datos al momento de generación y no altera registros. | CA-10.5 |
| `RN-17` | Solo el Administrador edita los datos maestros del aprendiz; el Vigilante solo crea el registro mínimo. | CA-14.5 |
| `RN-18` | Un equipo inactivo no registra movimientos, salvo la salida que cierre una estancia abierta. | CA-02.10, CA-03.8 |
| `RN-19` | El restablecimiento de contraseña lo hace el Administrador; el usuario debe cambiarla en el siguiente ingreso. | CA-16.3, CA-16.4 |
| `RN-20` | La portería se selecciona al iniciar sesión y queda registrada en cada movimiento. | CA-02.1, CA-03.1 |
| `RN-21` | La evidencia fotográfica es siempre opcional y no bloquea la operación. | CA-02.7 |
| `RN-22` | En operación normal hay como máximo una estancia abierta por equipo; las anomalías pueden dejar estancias adicionales. | CA-06.1, CA-13.6 |
| `RN-23` | Un equipo con estancia abierta puede desactivarse con advertencia; la salida posterior se permite para cerrar la estancia. | CA-13.6, CA-03.8 |

---

## 8. Requisitos no funcionales

| ID | Atributo | Requisito y umbral |
| --- | --- | --- |
| `RNF-01` | Rendimiento | Registro de entrada/salida con p95 ≤ 3 s de extremo a extremo. |
| `RNF-02` | Concurrencia | 50 peticiones simultáneas desde 2 porterías y 500 aprendices/día sin degradación > 20%. |
| `RNF-03` | Disponibilidad | ≥ 99% mensual entre 06:00 y 22:00. |
| `RNF-04` | Usabilidad | 5/5 vigilantes completan entrada, salida y búsqueda tras 15 min; SUS ≥ 75. |
| `RNF-05` | Continuidad | Los registros confirmados no se pierden; ante una caída existe un procedimiento manual institucional y el servicio se recupera sin pérdida de datos. |
| `RNF-06` | Seguridad | Protección contra las vulnerabilidades más comunes de aplicaciones web, comunicación cifrada, autorización en el sistema, sesión de 30 min y límite de intentos. |
| `RNF-07` | Retención | Movimientos y auditoría se conservan de forma indefinida; no se eliminan ni se alteran; las correcciones se agregan. |
| `RNF-08` | Respaldo | RPO ≤ 24 h y RTO ≤ 4 h; restauración probada antes de G4 y luego mensual. |
| `RNF-09` | Accesibilidad | WCAG 2.1 AA en contraste, foco, teclado y etiquetado. |
| `RNF-10` | Observabilidad | Registros de operación consultables con retención de 90 días y alertas ante errores, saturación o caída del servicio. |
| `RNF-11` | Mantenibilidad | Pruebas automatizadas y cobertura ≥ 70% de la lógica de negocio. |
| `RNF-12` | Privacidad | Ley 1581, minimización, evidencia privada con acceso temporal autorizado y sin datos personales en los registros de operación. |
| `RNF-13` | Compatibilidad | Chrome, Edge y Brave en sus dos últimas versiones; 1366×768 y 768×1024. |
| `RNF-14` | Zona horaria | Interfaz, reportes y etiquetas en `America/Bogota`; la hora oficial la asigna el sistema. |
| `RNF-15` | Escalabilidad | Soportar el 200% de la carga de v1 sin degradación > 20%. |

---

## 9. Modelo conceptual del dominio

El modelo físico se define en `02-plan.md`. Aquí viven las entidades, sus relaciones y las invariantes de negocio.

### 9.1 Entidades

| Entidad | Qué representa | Datos clave |
| --- | --- | --- |
| **Usuario** | Persona con cuenta en el sistema. | Nombre, correo, rol, estado, último acceso. |
| **Aprendiz** | Persona que ingresa equipos. | Documento, nombres, apellidos, ficha, programa, contacto, estado. |
| **Equipo** | Dispositivo tecnológico. | Serial, código de barras, marca, modelo, color, propietario, estado. |
| **Movimiento** | Evento de entrada o salida. | Equipo, aprendiz, vigilante, tipo, hora oficial, portería, foto opcional, anomalía, observaciones, entrada que cierra. |
| **Corrección** | Cambio controlado de un dato de un movimiento. | Movimiento, usuario, campo, valor anterior, valor nuevo, motivo, fecha. |
| **Revisión de anomalía** | Nota del Administrador sobre una anomalía. | Movimiento, usuario, notas, fecha. |
| **Bitácora de auditoría** | Registro de acciones del sistema y de los usuarios. | Usuario o Sistema, acción, entidad, valores anteriores y nuevos, fecha, dirección de origen. |
| **Impresión de etiqueta** | Registro de generación o reimpresión. | Equipo, usuario, motivo, fecha. |
| **Cierre de jornada** | Marca histórica del final de la jornada. | Fecha operativa, hora, responsable, pendientes, notas. |
| **Calendario operativo** | Días y horario de operación. | Días no operativos, hora de inicio y fin. |

### 9.2 Relaciones

- Un Usuario registra muchos Movimientos como vigilante.
- Un Aprendiz tiene muchos Movimientos.
- Un Equipo tiene muchos Movimientos.
- Un Movimiento tiene muchas Correcciones y muchas Revisiones de anomalía.
- Un Movimiento de salida referencia el Movimiento de entrada que cierra.
- Un Equipo tiene muchas Impresiones de etiqueta.
- Un Cierre de jornada agrupa muchos Movimientos pendientes.
- La Bitácora referencia cualquier entidad por su identificador.

### 9.3 Invariantes

1. El serial, el código de barras y el documento del aprendiz son únicos.
2. La hora oficial la asigna el sistema; ninguna persona puede enviarla o editarla.
3. Un movimiento es inmutable: no se actualiza ni se elimina.
4. Toda salida referencia una entrada abierta.
5. Una entrada solo puede ser cerrada por una salida.
6. En operación normal hay como máximo una estancia abierta por equipo; las anomalías pueden dejar estancias adicionales.
7. Las correcciones crean registros nuevos; no modifican el movimiento.
8. Las revisiones crean registros nuevos; no modifican el movimiento.
9. El cierre crea registros nuevos; no actualiza movimientos.
10. La bitácora solo agrega registros y no contiene contraseñas ni tokens.
11. La evidencia vive en almacenamiento privado y se accede de forma temporal.
12. Un equipo inactivo no registra movimientos, salvo la salida que cierre una estancia abierta.
13. La foto es siempre opcional.
14. Un movimiento corresponde a un solo equipo.

---

## 10. Estados y transiciones de custodia

El estado de custodia se deriva de los movimientos y no se almacena como un campo editable.

### 10.1 Estados

| Estado | Derivación |
| --- | --- |
| `FUERA` | Sin movimientos o último movimiento `SALIDA`. Puede conservar anomalías históricas. |
| `DENTRO` | Último movimiento `ENTRADA`, sin estancias abiertas anteriores y dentro de la jornada vigente. |
| `DENTRO_CON_ANOMALIA` | Último movimiento `ENTRADA` y existe al menos una estancia abierta anterior. |
| `PENDIENTE_CIERRE` | Último movimiento `ENTRADA` anterior al inicio de la jornada o marcado por un cierre. |

Si coinciden anomalía y pendiente, prevalece `PENDIENTE_CIERRE` y la anomalía se muestra como insignia.

### 10.2 Transiciones

| Desde | Evento | Condición | Hacia | Efecto |
| --- | --- | --- | --- | --- |
| `FUERA` | `ENTRADA` | Sin estancias abiertas | `DENTRO` | Crea la entrada. |
| `FUERA` | `ENTRADA` | Con estancia histórica | `DENTRO_CON_ANOMALIA` | Crea la entrada con `ANOMALIA_SIN_SALIDA`. |
| `DENTRO` | `ENTRADA` | — | `DENTRO_CON_ANOMALIA` | Crea la entrada con anomalía; la anterior queda abierta. |
| `DENTRO` | `SALIDA` | Estancia abierta | `FUERA` | Cierra la estancia más reciente. |
| `DENTRO_CON_ANOMALIA` | `SALIDA` | Al menos una estancia abierta | `FUERA` | Cierra la más reciente y marca `SALIDA_CON_ENTRADAS_PENDIENTES` si quedan otras. |
| `PENDIENTE_CIERRE` | `SALIDA` | Estancia abierta | `FUERA` | Cierra la estancia y resuelve el pendiente. |
| `PENDIENTE_CIERRE` | `ENTRADA` | — | `DENTRO_CON_ANOMALIA` | Crea la entrada con anomalía. |
| `FUERA` | `SALIDA` | Sin estancia abierta | `FUERA` | Rechaza la operación. |
| Cualquiera | `REIMPRESIÓN` | — | Sin cambio | Registra la impresión. |
| Cualquiera | `EDICIÓN` | Administrador | Sin cambio | Registra la corrección y la auditoría. |
| `DENTRO` / `DENTRO_CON_ANOMALIA` | `CIERRE_JORNADA` | Hora de cierre | `PENDIENTE_CIERRE` | Registra el cierre y los pendientes. |

### 10.3 Invariantes de estado

1. No hay salida sin entrada abierta.
2. Una salida cierra exactamente una entrada.
3. Un doble escaneo en 5 segundos no cambia el estado.
4. La edición y la reimpresión no alteran la custodia.
5. El cierre no cierra estancias; solo las marca como pendientes.
6. Un equipo fuera con anomalías históricas muestra la insignia hasta que el Administrador las revise.

---

## 11. Flujos críticos

### 11.1 Entrada con anomalía

1. El vigilante escanea el código.
2. El sistema busca el equipo y detecta una estancia abierta.
3. Muestra la fecha, hora y vigilante de la entrada pendiente.
4. El vigilante confirma y agrega una observación, o cancela.
5. Al confirmar, se crea la entrada con `ANOMALIA_SIN_SALIDA`.
6. El dashboard del Administrador recibe la anomalía.

### 11.2 Salida con estancias pendientes

1. El vigilante escanea el código.
2. El sistema busca la estancia abierta más reciente.
3. Si no hay estancia, rechaza y ofrece el historial.
4. Si hay una, registra la salida con la hora oficial.
5. Si hay varias, cierra la más reciente y marca `SALIDA_CON_ENTRADAS_PENDIENTES`.
6. Las estancias antiguas quedan visibles para revisión.

### 11.3 Cierre de jornada

1. A la hora de cierre se ejecuta el proceso automático.
2. Identifica todas las estancias abiertas.
3. Registra el cierre del día o reutiliza el existente.
4. Marca cada estancia como pendiente.
5. El dashboard muestra las salidas pendientes.
6. Repetir la ejecución no duplica registros.

### 11.4 Corrección auditada

1. El Administrador abre el detalle de un movimiento.
2. Selecciona "Corregir".
3. Modifica solo los campos permitidos e ingresa el motivo.
4. El sistema valida el rol, el motivo y que los valores mostrados sigan vigentes.
5. Guarda la corrección y un evento en la bitácora.
6. El movimiento original permanece intacto.

### 11.5 Gestión de equipos

1. El Administrador abre el catálogo.
2. Busca o lista equipos.
3. Crea o edita un equipo.
4. Genera o regenera la etiqueta.
5. Desactiva equipos fuera de servicio.
6. Cada cambio queda auditado.

### 11.6 Gestión de aprendices

1. El Administrador abre el catálogo.
2. Busca por documento, nombre o ficha.
3. Consulta el detalle y los equipos asociados.
4. Edita los datos permitidos.
5. Desactiva aprendices cuando corresponda.
6. Cada cambio queda auditado.

### 11.7 Cambio o restablecimiento de contraseña

1. El usuario cambia su contraseña con la actual o el Administrador la restablece.
2. El sistema valida la política de contraseña.
3. Se guarda la nueva contraseña y se audita el cambio.
4. Si es un restablecimiento, el usuario debe cambiarla en el siguiente ingreso.
5. Se cierran las demás sesiones activas.

---

## 12. Preguntas abiertas y decisiones cerradas

### 12.1 Decisiones cerradas en v3.1

| ID | Pregunta | Decisión |
| --- | --- | --- |
| `OQ-01` | ¿La jornada es 06:00–22:00? ¿Qué pasa en festivos? | 06:00–22:00 configurable, con calendario de días no operativos. |
| `OQ-03` | ¿La foto debe ser obligatoria para equipos de alto valor? | Opcional siempre; no bloquea la operación. |
| `OQ-07` | ¿Varios equipos por aprendiz en un movimiento? | Un movimiento por equipo. |
| `OQ-08` | ¿Cómo se identifican las porterías? | `Portería 1` y `Portería 2`, configurables; el Vigilante elige al iniciar sesión. |
| `OQ-09` | ¿Notificar al aprendiz por salida pendiente? | Fuera de v1. |
| `OQ-10` | ¿El Administrador opera en remoto? | Sí, con acceso remoto seguro. |
| `OQ-11` | ¿El PDF lleva firma digital? | No; solo membrete y numeración. |
| `OQ-12` | ¿Quién da de alta un equipo nuevo? | El Administrador en el catálogo; el Vigilante solo si el equipo no existe al registrar la entrada. |
| `OQ-13` | ¿Qué datos del aprendiz son obligatorios? | Documento, nombres y apellidos; ficha, programa y contacto son opcionales. |
| `OQ-14` | ¿Recuperación de contraseña por correo? | No en v1; el Administrador restablece y obliga el cambio. |
| `OQ-15` | ¿El cierre de jornada puede ser manual? | Sí, con motivo y auditoría, además del automático. |
| `OQ-16` | ¿Quién edita los datos del aprendiz? | Solo el Administrador; el Vigilante solo crea el registro mínimo. |
| `OQ-19` | ¿La ayuda guiada forma parte de v1? | Sí: tours contextuales en las pantallas principales, cargados bajo demanda; no bloquean la operación ni modifican datos. La herramienta se registra en el plan técnico (`ADR-013`). |

### 12.2 Preguntas abiertas

| ID | Pregunta | Propuesta inicial | Responsable |
| --- | --- | --- | --- |
| `OQ-02` | ¿Dimensiones y material de la etiqueta? | 50 × 30 mm, adhesivo térmico | SENA |
| `OQ-04` | ¿Cuánto se conservan los datos personales? | Revisión anual y anonimización | SENA / jurídica |
| `OQ-05` | ¿Qué logo y texto lleva el membrete? | Logo y nombre oficial del centro | SENA |
| `OQ-06` | ¿Qué métricas adicionales exige el reporte? | Las de CA-10.3 como mínimo | SENA |
| `OQ-17` | ¿Se deben marcar los movimientos fuera de jornada? | Permitirlos y marcarlos si el SENA lo requiere | SENA |
| `OQ-18` | ¿Qué pasa si se desactiva un aprendiz con estancia abierta? | Advertir y permitir la salida posterior | Equipo |

---

## 13. Anexos

- [Anexo A — Equivalencia de requerimientos](./anexos/A-equivalencia-requerimientos.md)
- [Anexo B — Decisiones de alcance](./anexos/B-decisiones-de-alcance.md)
- [Ficha Técnica y Propuesta originales](./documentos_requerimientos/) (solo lectura)
