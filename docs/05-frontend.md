# Estándares de frontend — GERDIS

**Producto:** Gestión y Registro de Dispositivos del SENA
**Versión:** 0.1
**Estado:** Vigente para G3
**Fecha:** 2026-11-01
**Documento rector:** `00-constitution.md` v1.2
**Especificación:** `01-spec.md` v3.1
**Plan técnico:** `02-plan.md` v0.2
**Backlog:** `03-task.md` v0.2
**Calidad:** `07-quality.md` v0.1

**Propósito:** concentrar las reglas de diseño, rendimiento y revisión del frontend. El backlog (`03-task.md`) solo lista tareas; este documento explica cómo se hacen y qué no se permite.

---

## 1. Punto de partida

El repositorio contiene un prototipo **solo de frontend** sobre Laravel. No hay autenticación real, dominio, MySQL ni pruebas de negocio.

### 1.1 Inventario

| Elemento | Estado actual | Implicación |
| --- | --- | --- |
| Rutas | `/`, `/a`, `/p`, `/portero`, `/administrador` | Vistas de demostración, sin controladores de dominio |
| Vistas | `home`, `portero`, `administrador`, dos logins y `welcome` | `welcome` es la página por defecto de Laravel y no se usa |
| CSS | `root`, `home`, `portero`, `login_portero`, `login_administrador`, `fonts`, `app` y `driver` | Varias vistas leen el CSS con `file_get_contents` y lo incrustan en `<style>` |
| JavaScript | `app.js` (Bootstrap), `driver_home.js`, `driver_portero.js` y scripts en línea | Tours con Driver.js, dependencia de Bootstrap y lógica duplicada |
| Fuentes | Inter, Sora y JetBrains Mono en `woff2` local | `administrador` y `login_administrador` usan Google Fonts; `login_administrador` usa Space Grotesk |
| Iconos | SVG inline copiados de Bootstrap Icons | Dirección correcta; falta un sistema único y solo los iconos usados |
| Marca | `sena-logo.svg` en la raíz y `favicon.ico` | Los logos deben vivir en el sistema de assets y servirse como SVG |
| Backend | Solo el esqueleto de Laravel | Sin autenticación, permisos, movimientos ni auditoría |
| Base de datos | SQLite de ejemplo y migraciones por defecto | MySQL se implementa manualmente; ver `06-database.md` |
| Pruebas | PHPUnit sin pruebas de negocio | No hay red de seguridad para refactorizar |
| CI | No existe | Sin control automático de calidad ni rendimiento |
| Lighthouse | Valores cercanos a 100 | Es la línea base que no se debe degradar |

### 1.2 Deuda detectada

| ID | Hallazgo | Impacto | Se atiende en |
| --- | --- | --- | --- |
| `D-01` | CSS embebido en tiempo de ejecución con `file_get_contents` | No se cachea, bloquea el render y duplica HTML | T-011 |
| `D-02` | Bootstrap CSS y JS completos | Peso innecesario y estilos genéricos | T-015 |
| `D-03` | Tailwind, PurgeCSS y `welcome.blade.php` | Dependencias y código muerto | T-015 |
| `D-04` | Google Fonts y Space Grotesk en dos vistas | Dependencia externa, latencia y tipografía inconsistente | T-014 |
| `D-05` | Driver.js cargado dinámicamente para los tours | Se conserva como capacidad del sistema; falta controlar su peso y su CSS | T-016 |
| `D-06` | Script de tema duplicado en `portero.blade.php` | Código muerto y riesgo de doble listener | T-016 |
| `D-07` | Reloj, tema y sidebar en scripts inline | Difícil de probar y de cachear | T-016 |
| `D-08` | Clases utilitarias de Bootstrap (`container`, `btn`, `ms-1`, `page-item`, etc.) | Acoplamiento al prototipo | T-015 |
| `D-09` | Logo en la raíz y favicon `.ico` | Assets fuera del flujo de build | T-017 |
| `D-10` | Sin esquema MySQL ni usuarios de base de datos | No se puede implementar el dominio | `06-database.md` |
| `D-11` | Sin pruebas ni CI | Cada cambio es una regresión potencial | T-002, T-060 |
| `D-12` | Datos quemados en las vistas | No hay integración con el backend | T-040 a T-052 |
| `D-13` | Sin presupuesto de rendimiento | No hay forma objetiva de evitar el lag | T-002 |

### 1.3 Lo que se conserva

- Identidad visual: paleta verde, azul marino y arena; tono "sala de vigilancia".
- Tipografías Sora, Inter y JetBrains Mono, siempre servidas localmente.
- Estructura de las pantallas: selector de rol, login de portería, login de administrador, panel de portería y panel de administrador.
- Tours guiados, atajos de teclado, reloj en vivo y tema claro/oscuro.
- Los SVG de Bootstrap Icons que ya se usan, sin la fuente ni el paquete completo.

---

## 2. Reglas no negociables

1. **CSS propio al 100%.** Bootstrap se usa solo como referencia de prototipo. La versión final no incluye Bootstrap CSS, Bootstrap JS ni Popper.
2. **Sin Tailwind ni PurgeCSS.** El CSS se escribe a mano, con tokens y componentes propios; se elimina lo que no se use.
3. **Sin emojis.** Ni en la interfaz, ni en el contenido, ni en los mensajes, ni como iconos.
4. **Todo logo e icono de marca en SVG.** No se aceptan PNG, JPG ni fuentes de iconos para la interfaz. Las fotos de evidencia son otra categoría y no son assets de diseño.
5. **Bootstrap Icons solo como SVG.** Se copian únicamente los iconos usados, en un sprite o componente Blade; no se instala la fuente.
6. **Nada genérico.** Se conserva la identidad del prototipo: jerarquía, densidad, microcopy en español y lenguaje visual propio. No se sustituye por una plantilla.
7. **Aprobación del usuario para todo cambio visual.** El agente propone, muestra el antes y el después y espera aprobación. Sin aprobación no hay merge.
8. **Rendimiento primero.** Cada cambio debe mantener o mejorar Lighthouse y el presupuesto de la sección 4.
9. **Sin regresiones de layout.** No se aceptan saltos, parpadeos, dobles listeners ni animaciones que bloqueen el hilo principal.
10. **Accesibilidad WCAG 2.1 AA.** Foco visible, teclado, contraste, etiquetas y respeto a `prefers-reduced-motion`.

---

## 3. Arquitectura objetivo

### 3.1 CSS

```
resources/css/
  tokens.css          variables de color, tipo, espacio, radios, sombras, movimiento
  base.css            reset, tipografía, foco, formularios, accesibilidad
  layout.css          contenedores, grid, cabeceras, navegación
  components/         botones, campos, tablas, badges, modales, toasts, estados
  pages/              home, login-portero, login-administrador, portero, administrador
```

Reglas:

- Una entrada de Vite por página; cada página carga solo su CSS.
- Sin `file_get_contents` en las vistas; se usa `@vite` con el manifest.
- Nombres de clase estables y semánticos; se permite BEM (`bloque__elemento--modificador`).
- Sin utilidades genéricas al estilo Bootstrap. Las utilidades propias son mínimas y con prefijo `g-`.
- Sin `!important`, salvo utilidades de accesibilidad o `prefers-reduced-motion`.
- Sin anidamiento profundo; máximo dos niveles.
- El CSS crítico se decide en build: se incrusta solo lo necesario para el primer render o se sirve con `preload`.
- No se carga CSS de una página en otra.

### 3.2 Blade

- `layouts/base.blade.php`: `lang`, metadatos, `skip link`, landmarks y assets.
- Componentes en `resources/views/components/`: botón, campo, etiqueta, insignia, tarjeta, tabla, modal, alerta, toast, estado vacío y paginación.
- Los componentes reciben datos y slots; no consultan la base de datos ni contienen reglas de negocio.
- Las pantallas se arman con componentes; no se copian bloques completos.
- El HTML debe ser semántico: `header`, `nav`, `main`, `section`, `table`, `form`, `label`.

### 3.3 Iconos

- Un sprite SVG (`public/icons/sprite.svg`) o un componente `<x-icon name="...">`.
- Solo los iconos usados; se conservan los nombres de Bootstrap Icons.
- Tamaño, color y alineación por token.
- Licencia MIT de Bootstrap Icons incluida.
- Prohibido usar `bi bi-*` con fuente o cargar `bootstrap-icons.css`.

### 3.4 Fuentes

- Inter, Sora y JetBrains Mono desde `resources/fonts` en `woff2`.
- `font-display: swap`; `preload` solo de la fuente crítica de la primera pantalla.
- Subset latino; sin pesos que no se usen.
- Sin Google Fonts, sin `fonts.gstatic.com` y sin el plugin `bunny`.
- `login_administrador` usa la misma tipografía que el resto.

### 3.5 JavaScript

- Módulos ES propios, cargados solo en la página que los usa y con `defer`.
- Reloj, tema, sidebar, atajos y tours en módulos separados; sin scripts inline duplicados.
- Sin listeners globales innecesarios; delegación de eventos cuando aplique.
- Driver.js se conserva: es la capacidad de ayuda guiada de `US-17` / `RF-19` (`ADR-013`). Se carga bajo demanda, solo al activar el tour, con su CSS incluido en el presupuesto.
- La interacción de escaneo no espera al servidor para dar feedback visual; la confirmación real se hace cuando responde el backend.

### 3.6 Assets

- Logos, iconos y favicon en SVG.
- `sena-logo.svg` vive en `resources/images/` o `public/brand/`.
- Sin imágenes raster de marca; las fotos de evidencia no son assets de interfaz.
- Texto alternativo en logos e iconos con significado.

---

## 4. Presupuesto de rendimiento

| Métrica | Presupuesto | Medición |
| --- | --- | --- |
| Lighthouse Performance | ≥ 98 en escritorio y ≥ 95 en móvil, y nunca por debajo del baseline de T-001 | Lighthouse CI por ruta |
| Lighthouse Accessibility | 100 | Lighthouse CI y auditoría manual |
| Lighthouse Best Practices | 100 | Lighthouse CI |
| Lighthouse SEO | 100 | Lighthouse CI |
| LCP | ≤ 1,2 s en escritorio y ≤ 2,0 s en móvil | Lighthouse / WebPageTest |
| INP | ≤ 100 ms | Medición en navegador |
| CLS | ≤ 0,01 | Lighthouse |
| TBT | ≤ 50 ms | Lighthouse |
| CSS por página | ≤ 20 KB gzip | Build de Vite |
| JS por página | ≤ 25 KB gzip | Build de Vite |
| Fuentes iniciales | ≤ 120 KB y solo las usadas | Build de Vite |
| Peticiones iniciales | ≤ 20 | DevTools / Lighthouse |
| Peticiones externas | 0 | DevTools |
| Tareas largas | Ninguna > 50 ms en interacción de escaneo | Performance panel |

**Regla:** si un cambio empeora una métrica sin justificación aprobada, no se mergea.

---

## 5. Protocolo de revisión visual

### 5.1 Checkpoints

| Checkpoint | Pantalla | Se revisa |
| --- | --- | --- |
| `RV-01` | Selector de rol | Composición, copy, foco, atajos y tour |
| `RV-02` | Login de portería | Formulario, errores, foco y autocompletado |
| `RV-03` | Login de administrador | Tipografía, composición y coherencia |
| `RV-04` | Panel de portería (escritorio) | Escaneo, alertas, tabla y densidad |
| `RV-05` | Panel de portería (tableta) | Táctil, scroll y legibilidad |
| `RV-06` | Panel de administrador (dashboard) | Métricas, jerarquía y filtros |
| `RV-07` | Panel de administrador (módulos) | Historial, usuarios, reportes, auditoría y catálogos |
| `RV-08` | Estados y feedback | Carga, vacío, error, éxito y toasts |
| `RV-09` | Responsive | 1366×768, 768×1024 y móvil |
| `RV-10` | Cierre de frontend | Deuda visual, iconos, SVG y consistencia |

### 5.2 Qué se presenta

1. Enlace de vista previa o captura del antes y el después.
2. Capturas en 1366×768 y 768×1024.
3. Resultado de Lighthouse con la comparación contra el baseline.
4. Resumen de cambios y de lo que no cambió.
5. Pregunta concreta: aprobar, aprobar con ajustes o rechazar.

### 5.3 Registro de aprobación

| Fecha | Checkpoint | Decisión | Observaciones | Aprobado por |
| --- | --- | --- | --- | --- |
| — | — | — | — | — |

### 5.4 Regla de cambio

- Un ajuste visual se implementa, se vuelve a medir y se vuelve a presentar.
- No se acumulan cambios sin revisión.
- Si el usuario no está disponible, la tarea queda en `En revisión UI`; no se asume aprobación.
- Un cambio que altere la identidad visual requiere justificación y aprobación explícita.

---

## 6. Retiro de Bootstrap

### 6.1 Dependencias y archivos

- Quitar `bootstrap`, `bootstrap-icons`, `@popperjs/core`, `tailwindcss`, `@tailwindcss/vite` y `@fullhuman/postcss-purgecss`.
- Quitar `import 'bootstrap'` de `app.js` y el `@import` de Bootstrap en `app.css`.
- Eliminar `welcome.blade.php`, `resources/css/driver.css` y assets sin uso.
- Actualizar `package.json`, `vite.config.js` y `postcss.config.js`.

### 6.2 Equivalencias de clases

| Bootstrap | Propio |
| --- | --- |
| `container` | `g-container` |
| `btn`, `btn-primary` | `g-btn`, `g-btn--primary` |
| `form-control` | `g-field__input` |
| `d-flex`, `justify-content-*` | `g-flex`, `g-flex--between` |
| `ms-1`, `me-1` | `g-space-inline-1` |
| `page-item`, `page-link` | `g-pagination__item`, `g-pagination__link` |
| `modal`, `dropdown` | componentes propios |

La tabla es una guía; cada pantalla se revisa para no arrastrar clases heredadas.

### 6.3 Verificación

- `npm ls` sin Bootstrap, Bootstrap Icons ni Tailwind.
- Búsqueda sin `bootstrap`, `bi bi-` con fuente ni `container` heredado.
- Build limpio y comparación de pesos contra el baseline.
- Revisión visual de cada pantalla.

---

## 7. Criterios por pantalla

| Pantalla | Debe conservar | Debe mejorar |
| --- | --- | --- |
| Selector de rol | Identidad, dos tarjetas, atajos 1 y 2, tour | CSS propio, foco, contraste y peso |
| Login de portería | Formulario y tono visual | Errores claros, autocompletado y teclado |
| Login de administrador | Composición | Tipografía unificada y cero Google Fonts |
| Panel de portería | Escaneo, alertas, tabla, reloj, tema y tour | Densidad, paginación propia y feedback inmediato |
| Panel de administrador | Dashboard, módulos y jerarquía | Tablas, filtros, estados y legibilidad |
| Estados | — | Carga, vacío, error, éxito y toasts sin saltos |
| Ayuda guiada | — | Tours con teclado, foco, carga bajo demanda y `prefers-reduced-motion` |
| Responsive | — | 1366×768, 768×1024 y móvil sin scroll horizontal |

---

## 8. Accesibilidad

- Foco visible y orden de tabulación lógico.
- `skip link` y landmarks.
- Contraste AA en tema claro y oscuro.
- Etiquetas de formulario y errores asociados con `aria-describedby`.
- `prefers-reduced-motion` para reloj, tour y transiciones.
- Objetivos táctiles de al menos 44 px.
- Prueba con teclado y lector de pantalla básico.

---

## 9. Decisiones abiertas

| ID | Pregunta | Recomendación | Responsable |
| --- | --- | --- | --- |
| `DT-08` | ¿Se mantiene el tema oscuro en v1? | Sí, ya existe y no rompe el presupuesto | Usuario |

---

## 10. Referencias

- [Especificación](./01-spec.md)
- [Plan técnico](./02-plan.md)
- [Backlog](./03-task.md)
- [Calidad y puertas de sprint](./07-quality.md)
- [Base de datos](./06-database.md)
- [Decisiones de alcance](./anexos/B-decisiones-de-alcance.md)
