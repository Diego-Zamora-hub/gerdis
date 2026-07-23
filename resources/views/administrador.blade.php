<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Panel de Administrador</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Sora:wght@400;500;600;700;800&family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>

/* ============================================================
   GERDIS · Sistema de Gestión y Registro de Dispositivos SENA
   Panel de Administrador — Design system: "Sala de vigilancia"
   ============================================================ */

:root {
    /* Paleta corporativa (fuente de la verdad) */
    --gerdis-green: #39a900;
    --gerdis-green-dark: #2c8300;
    --gerdis-secondary: #7e986f;
    --gerdis-descripcion: #0a4a6e;
    --gerdis-accent: #f6edd9;
    --gerdis-bg: #f5fbf0;
    --gerdis-navy: #04324d;
    --gerdis-navy-soft: #0a4a6e;
    --gerdis-sage: #7e986f;
    --gerdis-sand: #f6edd9;
    --gerdis-navy-2: #062f47;
    --gerdis-scrollbar: #1e5474;

    /* Derivados funcionales */
    --gerdis-navy-3: #082b40;
    --gerdis-green-glow: rgba(57, 169, 0, 0.35);
    --gerdis-red: #c23b3b;
    --gerdis-red-soft: #fbe9e7;
    --gerdis-amber: #b9791f;
    --gerdis-line: #e3ecdd;
    --gerdis-white: #ffffff;
    --gerdis-ink: #12251d;
    --gerdis-ink-soft: #4c5f56;

    /* Tipografía */
    --font-display: 'Sora', sans-serif;
    --font-body: 'Inter', sans-serif;
    --font-mono: 'JetBrains Mono', monospace;

    /* Layout */
    --sidebar-w: 264px;
    --topbar-h: 72px;
    --radius-lg: 20px;
    --radius-md: 14px;
    --radius-sm: 9px;
    --shadow-soft: 0 2px 4px rgba(4, 50, 77, 0.04), 0 12px 32px -16px rgba(4, 50, 77, 0.14);
    --shadow-card: 0 1px 2px rgba(4, 50, 77, 0.05), 0 1px 0 rgba(4, 50, 77, 0.03);
}

* { box-sizing: border-box; }

html, body {
    margin: 0;
    padding: 0;
    background: var(--gerdis-bg);
    color: var(--gerdis-ink);
    font-family: var(--font-body);
    -webkit-font-smoothing: antialiased;
}

img, svg { display: block; max-width: 100%; }

::selection { background: var(--gerdis-green-glow); color: var(--gerdis-navy); }

/* Scrollbar sutil */
::-webkit-scrollbar { width: 8px; height: 10px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: var(--gerdis-scrollbar); border-radius: 15px;}

a { color: inherit; text-decoration: none; }

button { font-family: inherit; cursor: pointer; }

/* ============================================================
   ESTRUCTURA GENERAL
   ============================================================ */

.app-shell {
    display: grid;
    grid-template-columns: var(--sidebar-w) 1fr;
    min-height: 100vh;
}

/* ============================================================
   SIDEBAR
   ============================================================ */

.app-sidebar {
    background: linear-gradient(185deg, var(--gerdis-navy) 0%, var(--gerdis-navy-2) 55%, var(--gerdis-navy-3) 100%);
    color: #d7e6dd;
    padding: 28px 18px 22px;
    display: flex;
    flex-direction: column;
    position: sticky;
    top: 0;
    height: 100vh;
    overflow-y: auto;
    z-index: 40;
}

.sidebar-overlay {
    display: none;
    position: fixed;
    inset: 0;
    background: rgba(4,50,77,0.45);
    z-index: 39;
}
.sidebar-overlay.is-open { display: block; }

.brand {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 0 8px 26px;
    margin-bottom: 10px;
    border-bottom: 1px solid rgba(255,255,255,0.08);
}

.brand__mark {
    width: 40px;
    height: 40px;
    border-radius: 11px;
    background: linear-gradient(135deg, var(--gerdis-green) 0%, var(--gerdis-green-dark) 100%);
    display: flex;
    align-items: center;
    justify-content: center;
    font-family: var(--font-display);
    font-weight: 800;
    font-size: 15px;
    color: white;
    letter-spacing: -0.5px;
    flex-shrink: 0;
    box-shadow: 0 4px 14px -4px var(--gerdis-green-glow);
}

.brand__text h1 {
    font-family: var(--font-display);
    font-size: 16.5px;
    font-weight: 700;
    margin: 0;
    color: #ffffff;
    letter-spacing: -0.2px;
}

.brand__text p {
    margin: 2px 0 0;
    font-size: 11.5px;
    color: #8fa89c;
    font-weight: 500;
}

.nav-group {
    margin-top: 22px;
}

.nav-group__label {
    font-size: 10.5px;
    text-transform: uppercase;
    letter-spacing: 1.2px;
    font-weight: 600;
    color: #5f7d70;
    padding: 0 12px;
    margin-bottom: 8px;
}

.nav-list {
    list-style: none;
    margin: 0 0 6px;
    padding: 0;
    display: flex;
    flex-direction: column;
    gap: 2px;
}

.nav-link {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 10px 12px;
    border-radius: var(--radius-sm);
    font-size: 14px;
    font-weight: 500;
    color: #c3d6cb;
    transition: background 0.15s ease, color 0.15s ease, transform 0.15s ease;
    position: relative;
}

.nav-link:hover {
    background: rgba(255,255,255,0.06);
    color: #ffffff;
}

.nav-link .ico {
    width: 18px;
    height: 18px;
    flex-shrink: 0;
    opacity: 0.85;
}

.nav-link.is-active {
    background: rgba(57, 169, 0, 0.16);
    color: #ffffff;
}

.nav-link.is-active::before {
    content: "";
    position: absolute;
    left: -18px;
    top: 8px;
    bottom: 8px;
    width: 3px;
    border-radius: 4px;
    background: var(--gerdis-green);
}

.nav-link.is-active .ico { opacity: 1; color: var(--gerdis-green); }

.nav-badge {
    margin-left: auto;
    background: var(--gerdis-red);
    color: white;
    font-family: var(--font-mono);
    font-size: 10.5px;
    font-weight: 700;
    padding: 1px 7px;
    border-radius: 20px;
}

.sidebar-footer {
    margin-top: auto;
    padding-top: 18px;
    border-top: 1px solid rgba(255,255,255,0.08);
    display: flex;
    align-items: center;
    gap: 11px;
}

.user-avatar {
    width: 38px;
    height: 38px;
    border-radius: 50%;
    background: var(--gerdis-sand);
    color: var(--gerdis-navy);
    display: flex;
    align-items: center;
    justify-content: center;
    font-family: var(--font-display);
    font-weight: 700;
    font-size: 14px;
    flex-shrink: 0;
}

.user-meta p { margin: 0; }
.user-meta .user-name { font-size: 13.5px; font-weight: 600; color: #fff; }
.user-meta .user-role { font-size: 11.5px; color: #8fa89c; }

.icon-btn {
    margin-left: auto;
    width: 30px;
    height: 30px;
    border-radius: 8px;
    border: none;
    background: rgba(255,255,255,0.06);
    color: #b9d1c4;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: background 0.15s ease;
}
.icon-btn:hover { background: rgba(255,255,255,0.14); color: white; }
.icon-btn svg { width: 15px; height: 15px; }

.sidebar-close {
    display: none;
    margin-left: auto;
    width: 32px;
    height: 32px;
    border-radius: var(--radius-sm);
    border: none;
    background: rgba(255,255,255,0.06);
    color: #b9d1c4;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
    transition: background 0.15s ease, color 0.15s ease;
}
.sidebar-close:hover { background: rgba(255,255,255,0.14); color: #ffffff; }
.sidebar-close svg { width: 16px; height: 16px; }

/* ============================================================
   CONTENIDO PRINCIPAL
   ============================================================ */

.app-main { display: flex; flex-direction: column; min-width: 0; }

.app-topbar {
    height: var(--topbar-h);
    display: flex;
    align-items: center;
    gap: 18px;
    padding: 0 32px;
    background: rgba(245, 251, 240, 0.85);
    backdrop-filter: blur(10px);
    position: sticky;
    top: 0;
    z-index: 30;
    border-bottom: 1px solid var(--gerdis-line);
}

.menu-toggle {
    display: none;
    width: 38px;
    height: 38px;
    border-radius: var(--radius-sm);
    border: 1px solid var(--gerdis-line);
    background: white;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}
.menu-toggle svg { width: 18px; height: 18px; color: var(--gerdis-navy); }

.topbar-heading h2 {
    font-family: var(--font-display);
    font-size: 18px;
    font-weight: 700;
    margin: 0;
    color: var(--gerdis-navy);
    letter-spacing: -0.2px;
}
.topbar-heading p {
    margin: 1px 0 0;
    font-size: 12.5px;
    color: var(--gerdis-ink-soft);
}

.topbar-search {
    margin-left: auto;
    display: flex;
    align-items: center;
    gap: 9px;
    width: 320px;
    max-width: 38vw;
    background: white;
    border: 1px solid var(--gerdis-line);
    border-radius: 999px;
    padding: 9px 16px;
}
.topbar-search svg { width: 16px; height: 16px; color: var(--gerdis-sage); flex-shrink: 0; }
.topbar-search input {
    border: none;
    outline: none;
    font-family: var(--font-body);
    font-size: 13.5px;
    width: 100%;
    background: transparent;
    color: var(--gerdis-ink);
}
.topbar-search input::placeholder { color: #9fb0a8; }

@keyframes pulse-dot {
    0% { box-shadow: 0 0 0 0 rgba(57,169,0,0.55); }
    70% { box-shadow: 0 0 0 7px rgba(57,169,0,0); }
    100% { box-shadow: 0 0 0 0 rgba(57,169,0,0); }
}

.content {
    padding: 28px 32px 48px;
    display: flex;
    flex-direction: column;
    gap: 24px;
}

/* ============================================================
   HERO — FRANJA DE MONITOREO EN VIVO (elemento firma)
   ============================================================ */

.monitor-strip {
    background: linear-gradient(120deg, var(--gerdis-navy) 0%, var(--gerdis-navy-2) 100%);
    border-radius: var(--radius-lg);
    padding: 26px 30px;
    position: relative;
    overflow: hidden;
    box-shadow: var(--shadow-soft);
}

.monitor-strip::before {
    content: "";
    position: absolute;
    inset: 0;
    background-image: radial-gradient(circle at 15% 20%, rgba(57,169,0,0.14), transparent 45%),
                       radial-gradient(circle at 85% 80%, rgba(57,169,0,0.10), transparent 40%);
    pointer-events: none;
}

.monitor-strip__head {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: 14px;
    position: relative;
    margin-bottom: 18px;
    flex-wrap: wrap;
}

.monitor-strip__title {
    display: flex;
    align-items: center;
    gap: 10px;
}
.monitor-strip__title .dot {
    width: 9px; height: 9px; border-radius: 50%;
    background: var(--gerdis-green);
    animation: pulse-dot 2s infinite;
}
.monitor-strip__title span {
    font-family: var(--font-mono);
    font-size: 11.5px;
    letter-spacing: 1.4px;
    text-transform: uppercase;
    color: #9fe482;
    font-weight: 600;
}

.monitor-strip__title h2 {
    font-family: var(--font-display);
    font-size: 20px;
    color: white;
    margin: 4px 0 0;
    font-weight: 700;
    letter-spacing: -0.3px;
    flex-basis: 100%;
}

.monitor-strip__updated {
    font-family: var(--font-mono);
    font-size: 11.5px;
    color: #7f9c8f;
}

/* Línea de pulso animada, tipo monitor de seguridad */
.pulse-line-wrap {
    width: 100%;
    height: 54px;
    position: relative;
    margin-bottom: 20px;
    border-radius: var(--radius-sm);
    background: rgba(255,255,255,0.03);
    overflow: hidden;
}
.pulse-line-wrap svg { width: 200%; height: 100%; animation: scroll-pulse 6s linear infinite; }
@keyframes scroll-pulse {
    from { transform: translateX(0); }
    to { transform: translateX(-50%); }
}

.monitor-readouts {
    position: relative;
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 16px;
}

.readout {
    background: rgba(255,255,255,0.05);
    border: 1px solid rgba(255,255,255,0.08);
    border-radius: var(--radius-md);
    padding: 15px 18px;
}
.readout__label {
    font-size: 11.5px;
    color: #9fb3ab;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.6px;
    display: flex;
    align-items: center;
    justify-content: space-between;
}
.readout__value {
    font-family: var(--font-mono);
    font-size: 30px;
    font-weight: 700;
    color: white;
    margin-top: 6px;
    letter-spacing: -1px;
}
.readout__delta {
    margin-top: 4px;
    font-size: 12px;
    font-weight: 600;
    display: flex;
    align-items: center;
    gap: 5px;
}
.readout__delta.up { color: #8fe36e; }
.readout__delta.flat { color: #9fb3ab; }
.readout__delta svg { width: 13px; height: 13px; }

/* ============================================================
   TARJETAS KPI
   ============================================================ */

.kpi-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 18px;
}

.kpi-card {
    background: white;
    border: 1px solid var(--gerdis-line);
    border-radius: var(--radius-lg);
    padding: 22px 24px;
    box-shadow: var(--shadow-card);
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
    transition: transform 0.18s ease, box-shadow 0.18s ease;
}
.kpi-card:hover { transform: translateY(-2px); box-shadow: var(--shadow-soft); }

.kpi-card__label {
    font-size: 12.5px;
    font-weight: 600;
    color: var(--gerdis-ink-soft);
    text-transform: uppercase;
    letter-spacing: 0.6px;
    margin: 0 0 8px;
}
.kpi-card__value {
    font-family: var(--font-mono);
    font-size: 34px;
    font-weight: 700;
    color: var(--gerdis-green-dark);
    letter-spacing: -1px;
}
.kpi-card__icon {
    width: 52px; height: 52px;
    border-radius: 14px;
    background: var(--gerdis-bg);
    display: flex; align-items: center; justify-content: center;
    flex-shrink: 0;
}
.kpi-card__icon svg { width: 24px; height: 24px; color: var(--gerdis-green-dark); }

/* ============================================================
   FRANJA DE ESTADO (entradas/salidas/dentro/alertas)
   ============================================================ */

.status-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 18px;
}

.status-card {
    background: white;
    border: 1px solid var(--gerdis-line);
    border-radius: var(--radius-lg);
    padding: 20px 22px;
    box-shadow: var(--shadow-card);
    position: relative;
    overflow: hidden;
}

.status-card__label {
    font-size: 12px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.6px;
    color: var(--gerdis-ink-soft);
    display: flex;
    align-items: center;
    gap: 7px;
}

.status-card__value {
    font-family: var(--font-mono);
    font-size: 30px;
    font-weight: 700;
    color: var(--gerdis-navy);
    margin-top: 10px;
    letter-spacing: -1px;
}

.status-card__meta {
    margin-top: 6px;
    font-size: 12px;
    font-weight: 600;
    display: flex;
    align-items: center;
    gap: 5px;
    color: var(--gerdis-sage);
}
.status-card__meta svg { width: 13px; height: 13px; }
.status-card__meta.positive { color: var(--gerdis-green-dark); }
.status-card__meta.neutral { color: var(--gerdis-ink-soft); }

.status-card--alert {
    background: linear-gradient(160deg, var(--gerdis-red) 0%, #9e2f2f 100%);
    border: none;
}
.status-card--alert .status-card__label { color: rgba(255,255,255,0.85); }
.status-card--alert .status-card__value { color: white; }
.status-card--alert .status-card__meta { color: #ffd9d3; }
.status-card--alert::after {
    content: "";
    position: absolute;
    top: 16px; right: 16px;
    width: 10px; height: 10px;
    border-radius: 50%;
    background: white;
    animation: pulse-dot-white 1.6s infinite;
}
@keyframes pulse-dot-white {
    0% { box-shadow: 0 0 0 0 rgba(255,255,255,0.6); }
    70% { box-shadow: 0 0 0 8px rgba(255,255,255,0); }
    100% { box-shadow: 0 0 0 0 rgba(255,255,255,0); }
}

/* ============================================================
   SECCIÓN INFERIOR: BITÁCORA + GRÁFICO
   ============================================================ */

.lower-grid {
    display: grid;
    grid-template-columns: 1.6fr 1fr;
    gap: 18px;
    align-items: start;
}

.panel {
    background: white;
    border: 1px solid var(--gerdis-line);
    border-radius: var(--radius-lg);
    box-shadow: var(--shadow-card);
    overflow: hidden;
}

.panel__head {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 20px 24px 16px;
}
.panel__head h3 {
    font-family: var(--font-display);
    font-size: 15.5px;
    font-weight: 700;
    color: var(--gerdis-navy);
    margin: 0;
}
.panel__head p {
    margin: 2px 0 0;
    font-size: 12px;
    color: var(--gerdis-ink-soft);
}
.panel__link {
    font-size: 12.5px;
    font-weight: 600;
    color: var(--gerdis-green-dark);
    display: flex;
    align-items: center;
    gap: 4px;
}
.panel__link svg { width: 14px; height: 14px; }

/* Bitácora de movimientos */
.log-table {
    width: 100%;
    border-collapse: collapse;
}
.log-table thead th {
    text-align: left;
    font-size: 10.5px;
    text-transform: uppercase;
    letter-spacing: 0.6px;
    color: var(--gerdis-ink-soft);
    font-weight: 700;
    padding: 10px 24px;
    background: var(--gerdis-bg);
    border-top: 1px solid var(--gerdis-line);
    border-bottom: 1px solid var(--gerdis-line);
}
.log-table tbody td {
    padding: 12px 24px;
    font-size: 13.5px;
    border-bottom: 1px solid var(--gerdis-line);
    color: var(--gerdis-ink);
}
.log-table tbody tr:last-child td { border-bottom: none; }
.log-table tbody tr:hover { background: #fbfdf8; }

.log-table .hora { font-family: var(--font-mono); color: var(--gerdis-ink-soft); font-size: 12.5px; }
.log-table .serial { font-family: var(--font-mono); font-size: 12.5px; color: var(--gerdis-navy-soft); }

.tag {
    display: inline-flex;
    align-items: center;
    gap: 5px;
    font-size: 11.5px;
    font-weight: 700;
    padding: 3px 10px;
    border-radius: 999px;
}
.tag--entrada { background: var(--gerdis-green-dark); color: #ffffff; }
.tag--salida { background: var(--gerdis-navy-soft); color: #ffffff; }
.tag--ok { background: var(--gerdis-green-dark); color: #ffffff; }
.tag--alerta { background: var(--gerdis-red); color: #ffffff; }

.panel__foot {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    padding: 16px;
    border-top: 1px solid var(--gerdis-line);
}
.page-btn {
    width: 32px; height: 32px;
    border-radius: 8px;
    border: 1px solid var(--gerdis-line);
    background: white;
    display: flex; align-items: center; justify-content: center;
    color: var(--gerdis-navy-soft);
    transition: background 0.15s ease;
}
.page-btn:hover { background: var(--gerdis-bg); }
.page-btn svg { width: 14px; height: 14px; }

/* Gráfico de entradas por día — barras CSS puras */
.chart-body { padding: 6px 24px 26px; }
.bar-row {
    display: grid;
    grid-template-columns: 46px 1fr 34px;
    align-items: center;
    gap: 12px;
    margin-bottom: 14px;
}
.bar-row:last-child { margin-bottom: 0; }
.bar-row__day {
    font-size: 11.5px;
    font-weight: 600;
    color: var(--gerdis-ink-soft);
    text-transform: uppercase;
}
.bar-track {
    height: 12px;
    background: var(--gerdis-bg);
    border-radius: 20px;
    overflow: hidden;
}
.bar-fill {
    height: 100%;
    border-radius: 20px;
    background: linear-gradient(90deg, var(--gerdis-green) 0%, var(--gerdis-green-dark) 100%);
}
.bar-fill.is-muted { background: linear-gradient(90deg, #b9c9b1 0%, #9fb397 100%); }
.bar-row__value {
    font-family: var(--font-mono);
    font-size: 12.5px;
    font-weight: 700;
    color: var(--gerdis-navy);
    text-align: right;
}

/* ============================================================
   RESPONSIVE — TABLET
   ============================================================ */

@media (max-width: 1180px) {
    .status-grid { grid-template-columns: repeat(2, 1fr); }
    .lower-grid { grid-template-columns: 1fr; }
    .monitor-readouts { grid-template-columns: 1fr; }
}

@media (max-width: 960px) {
    :root { --sidebar-w: 240px; }
    .kpi-grid { grid-template-columns: 1fr; }
    .topbar-search { display: none; }
}

/* ============================================================
   RESPONSIVE — MÓVIL (sidebar colapsable)
   ============================================================ */

@media (max-width: 760px) {
    .app-shell { grid-template-columns: 1fr; }

    .app-sidebar {
        position: fixed;
        left: 0; top: 0;
        width: 82vw;
        max-width: 300px;
        transform: translateX(-100%);
        transition: transform 0.25s ease;
    }
    .app-sidebar.is-open { transform: translateX(0); }

    .sidebar-overlay {
    display: none;
    position: fixed;
    inset: 0;
    background: rgba(4,50,77,0.45);
    z-index: 39;
    }
    .sidebar-overlay.is-open { display: block; }

    .menu-toggle { display: flex; }
    .sidebar-close { display: flex; }

    .content { padding: 20px 16px 36px; }
    .app-topbar { padding: 0 16px; gap: 12px; }

    .status-grid { grid-template-columns: 1fr 1fr; }
    .monitor-strip { padding: 20px; }
    .monitor-strip__head { flex-direction: column; align-items: flex-start; gap: 4px; }

    .log-table thead { display: none; }
    .log-table tbody tr {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 4px 10px;
        padding: 14px 16px;
        border-bottom: 1px solid var(--gerdis-line);
    }
    .log-table tbody td {
        border: none;
        padding: 2px 0;
        font-size: 13px;
    }
    .log-table tbody td:nth-child(1) { grid-column: 1 / 2; font-weight: 700; color: var(--gerdis-navy); }
    .log-table tbody td:nth-child(2) { grid-column: 2 / 3; text-align: right; }
    .log-table tbody td:nth-child(3) { grid-column: 1 / 2; }
    .log-table tbody td:nth-child(4) { grid-column: 2 / 3; text-align: right; }
    .log-table tbody td:nth-child(5) { grid-column: 1 / 3; margin-top: 4px; }

    .panel__head { padding: 16px 16px 12px; }
    .chart-body { padding: 4px 16px 20px; }
}

@media (max-width: 480px) {
    .status-grid { grid-template-columns: 1fr; }
}

/* Respeto de preferencia de movimiento reducido */
@media (prefers-reduced-motion: reduce) {
    * { animation-duration: 0.001ms !important; animation-iteration-count: 1 !important; }
}
</style>
</head>
<body>

<div class="app-shell">

    {{-- ============================================================
         SIDEBAR
    ============================================================= --}}
    <div class="sidebar-overlay" id="sidebarOverlay"></div>

    <aside class="app-sidebar" id="appSidebar">
        <div class="brand">
            <div class="brand__mark">GD</div>
            <div class="brand__text">
                <h1>Sistema GERDIS</h1>
                <p>Control de dispositivos · SENA</p>
            </div>
            <button class="sidebar-close" id="sidebarClose" aria-label="Cerrar menú">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 6 6 18M6 6l12 12"/></svg>
            </button>
        </div>

        <nav class="nav-group">
            <p class="nav-group__label">General</p>
            <ul class="nav-list">
                <li><a href="#" class="nav-link is-active">
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="3" width="7" height="9" rx="1.5"/><rect x="14" y="3" width="7" height="5" rx="1.5"/><rect x="14" y="12" width="7" height="9" rx="1.5"/><rect x="3" y="16" width="7" height="5" rx="1.5"/></svg>
                    Dashboard
                </a></li>
            </ul>
        </nav>

        <nav class="nav-group">
            <p class="nav-group__label">Gestión</p>
            <ul class="nav-list">
                <li><a href="#" class="nav-link">
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M12 9v4M12 17h.01M10.3 3.86 1.82 18a2 2 0 0 0 1.72 3h16.92a2 2 0 0 0 1.72-3L14.7 3.86a2 2 0 0 0-3.4 0Z"/></svg>
                    Alertas
                    <span class="nav-badge">2</span>
                </a></li>
                <li><a href="#" class="nav-link">
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                    Aprendices
                </a></li>
                <li><a href="#" class="nav-link">
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="2" y="4" width="20" height="14" rx="2"/><path d="M8 21h8M12 18v3"/></svg>
                    Equipos
                </a></li>
                <li><a href="#" class="nav-link">
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M17 3 21 7l-4 4M21 7H9a4 4 0 0 0-4 4v1M7 21 3 17l4-4M3 17h12a4 4 0 0 0 4-4v-1"/></svg>
                    Movimientos
                </a></li>
                <li><a href="#" class="nav-link">
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M3 3v18h18"/><path d="M18 17V9M13 17V5M8 17v-4"/></svg>
                    Reportes
                </a></li>
            </ul>
        </nav>

        <nav class="nav-group">
            <p class="nav-group__label">Sistema</p>
            <ul class="nav-list">
                <li><a href="#" class="nav-link">
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20 21a8 8 0 1 0-16 0"/><circle cx="12" cy="7" r="4"/><path d="m17 8 2 2 3-3"/></svg>
                    Gestión de trabajador
                </a></li>
                <li><a href="#" class="nav-link">
                    <svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
                    Auditoría
                </a></li>
            </ul>
        </nav>

        <div class="sidebar-footer">
            <div class="user-avatar">{{ Str::of(auth()->user()->name ?? 'Carlos M')->explode(' ')->map(fn($n) => $n[0])->join('') }}</div>
            <div class="user-meta">
                <p class="user-name">{{ auth()->user()->name ?? 'Carlos M' }}</p>
                <p class="user-role">Administrador</p>
            </div>
            <button class="icon-btn" title="Cerrar sesión">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="M16 17l5-5-5-5"/><path d="M21 12H9"/></svg>
            </button>
        </div>
    </aside>

    {{-- ============================================================
         CONTENIDO PRINCIPAL
    ============================================================= --}}
    <div class="app-main">

        <header class="app-topbar">
            <button class="menu-toggle" id="menuToggle" aria-label="Abrir menú">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 6h16M4 12h16M4 18h16"/></svg>
            </button>

            <div class="topbar-heading">
                <h2>Dashboard</h2>
                <p>Vista general del sistema</p>
            </div>

            <div class="topbar-search">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg>
                <input type="text" placeholder="Buscar aprendiz, serial o equipo…">
            </div>

        </header>

        <main class="content">

            {{-- FRANJA DE MONITOREO EN VIVO --}}
            <section class="monitor-strip">
                <div class="monitor-strip__head">
                    <div class="monitor-strip__title">
                        <span class="dot"></span>
                        <span>Monitoreo en vivo</span>
                        <h2>Actividad de porterías en tiempo real</h2>
                    </div>
                    <span class="monitor-strip__updated">Última sincronización: hace {{ $segundosSync ?? 3 }}seg</span>
                </div>

                <div class="pulse-line-wrap">
                    <svg viewBox="0 0 600 54" preserveAspectRatio="none">
                        <polyline fill="none" stroke="#39a900" stroke-width="2" stroke-linejoin="round" stroke-linecap="round" opacity="0.9"
                            points="0,27 40,27 55,10 70,44 85,27 300,27 340,27 355,10 370,44 385,27 600,27
                                    600,27 640,27 655,10 670,44 685,27 900,27 940,27 955,10 970,44 985,27 1200,27" />
                    </svg>
                </div>

                <div class="monitor-readouts">
                    <div class="readout">
                        <div class="readout__label">Entradas hoy</div>
                        <div class="readout__value">{{ $entradasHoy ?? '06' }}</div>
                        <div class="readout__delta up">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 19V5M5 12l7-7 7 7"/></svg>
                            3 vs. ayer
                        </div>
                    </div>
                    <div class="readout">
                        <div class="readout__label">Salidas hoy</div>
                        <div class="readout__value">{{ $salidasHoy ?? '07' }}</div>
                        <div class="readout__delta flat">Sin cambios</div>
                    </div>
                    <div class="readout">
                        <div class="readout__label">Equipos dentro</div>
                        <div class="readout__value">{{ $equiposDentro ?? '20' }}</div>
                        <div class="readout__delta up">Actualizado hace 3seg</div>
                    </div>
                </div>
            </section>

            {{-- TARJETAS KPI PRINCIPALES --}}
            <section class="kpi-grid">
                <div class="kpi-card">
                    <div>
                        <p class="kpi-card__label">Aprendices registrados</p>
                        <div class="kpi-card__value">{{ $aprendicesRegistrados ?? 248 }}</div>
                    </div>
                    <div class="kpi-card__icon">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                    </div>
                </div>
                <div class="kpi-card">
                    <div>
                        <p class="kpi-card__label">Equipos registrados</p>
                        <div class="kpi-card__value">{{ $equiposRegistrados ?? 248 }}</div>
                    </div>
                    <div class="kpi-card__icon">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="2" y="4" width="20" height="14" rx="2"/><path d="M8 21h8M12 18v3"/></svg>
                    </div>
                </div>
            </section>

            {{-- FRANJA DE ESTADO OPERATIVO --}}
            <section class="status-grid">
                <div class="status-card">
                    <p class="status-card__label">Entradas hoy</p>
                    <div class="status-card__value">{{ $entradasHoy ?? '06' }}</div>
                    <div class="status-card__meta positive">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 19V5M5 12l7-7 7 7"/></svg>
                        3 vs. ayer
                    </div>
                </div>
                <div class="status-card">
                    <p class="status-card__label">Salidas hoy</p>
                    <div class="status-card__value">{{ $salidasHoy ?? '07' }}</div>
                    <div class="status-card__meta neutral">Sin cambios</div>
                </div>
                <div class="status-card">
                    <p class="status-card__label">Equipos dentro</p>
                    <div class="status-card__value">{{ $equiposDentro ?? 20 }}</div>
                    <div class="status-card__meta positive">Actualizado hace 3seg</div>
                </div>
                <div class="status-card status-card--alert">
                    <p class="status-card__label">Alertas</p>
                    <div class="status-card__value">{{ $alertas ?? 2 }}</div>
                    <div class="status-card__meta">Hoy</div>
                </div>
            </section>

            {{-- BITÁCORA + GRÁFICO --}}
            <section class="lower-grid">

                <div class="panel">
                    <div class="panel__head">
                        <div>
                            <h3>Movimientos recientes</h3>
                            <p>Hoy · {{ $totalMovimientos ?? 20 }} registros</p>
                        </div>
                        <a href="#" class="panel__link">
                            Ver todos
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M9 6l6 6-6 6"/></svg>
                        </a>
                    </div>

                    <table class="log-table">
                        <thead>
                            <tr>
                                <th>Hora</th>
                                <th>Aprendiz</th>
                                <th>Serial</th>
                                <th>Tipo</th>
                                <th>Estado</th>
                            </tr>
                        </thead>
                        <tbody>
                            @php
                                $movimientos = $movimientos ?? [
                                    ['hora' => '9:47', 'aprendiz' => 'Yojan Diaz', 'serial' => 'HP-2024-007', 'tipo' => 'Entrada', 'estado' => 'OK'],
                                    ['hora' => '9:31', 'aprendiz' => 'Laura Torres', 'serial' => 'LEN-2024-012', 'tipo' => 'Salida', 'estado' => 'OK'],
                                    ['hora' => '9:15', 'aprendiz' => 'Carlos Rojas', 'serial' => 'DEL-2023-041', 'tipo' => 'Entrada', 'estado' => 'Alerta'],
                                    ['hora' => '8:58', 'aprendiz' => 'David Pardo', 'serial' => 'LEN-2024-001', 'tipo' => 'Salida', 'estado' => 'OK'],
                                    ['hora' => '8:46', 'aprendiz' => 'Maria López', 'serial' => 'HP-2023-099', 'tipo' => 'Entrada', 'estado' => 'OK'],
                                ];
                            @endphp
                            @foreach ($movimientos as $mov)
                                <tr>
                                    <td class="hora">{{ $mov['hora'] }}</td>
                                    <td>{{ $mov['aprendiz'] }}</td>
                                    <td class="serial">{{ $mov['serial'] }}</td>
                                    <td>
                                        <span class="tag {{ $mov['tipo'] === 'Entrada' ? 'tag--entrada' : 'tag--salida' }}">{{ $mov['tipo'] }}</span>
                                    </td>
                                    <td>
                                        <span class="tag {{ $mov['estado'] === 'OK' ? 'tag--ok' : 'tag--alerta' }}">{{ $mov['estado'] }}</span>
                                    </td>
                                </tr>
                            @endforeach
                        </tbody>
                    </table>

                    <div class="panel__foot">
                        <button class="page-btn" title="Primera página">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="m18 17-5-5 5-5M11 17l-5-5 5-5"/></svg>
                        </button>
                        <button class="page-btn" title="Anterior">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="m15 18-6-6 6-6"/></svg>
                        </button>
                        <button class="page-btn" title="Siguiente">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="m9 18 6-6-6-6"/></svg>
                        </button>
                        <button class="page-btn" title="Última página">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4"><path d="m6 17 5-5-5-5M13 17l5-5-5-5"/></svg>
                        </button>
                    </div>
                </div>

                <div class="panel">
                    <div class="panel__head">
                        <div>
                            <h3>Entradas por día</h3>
                            <p>Últimos 7 días</p>
                        </div>
                    </div>
                    <div class="chart-body">
                        @php
                            $entradasSemana = $entradasSemana ?? [
                                ['dia' => 'Lun', 'valor' => 14, 'max' => 22],
                                ['dia' => 'Mar', 'valor' => 19, 'max' => 22],
                                ['dia' => 'Mié', 'valor' => 9,  'max' => 22],
                                ['dia' => 'Jue', 'valor' => 21, 'max' => 22],
                                ['dia' => 'Vie', 'valor' => 17, 'max' => 22],
                                ['dia' => 'Sáb', 'valor' => 6,  'max' => 22],
                                ['dia' => 'Hoy', 'valor' => 6,  'max' => 22],
                            ];
                        @endphp
                        @foreach ($entradasSemana as $i => $d)
                            <div class="bar-row">
                                <span class="bar-row__day">{{ $d['dia'] }}</span>
                                <div class="bar-track">
                                    <div class="bar-fill {{ $i === count($entradasSemana) - 1 ? 'is-muted' : '' }}" style="width: {{ round(($d['valor'] / $d['max']) * 100) }}%;"></div>
                                </div>
                                <span class="bar-row__value">{{ $d['valor'] }}</span>
                            </div>
                        @endforeach
                    </div>
                </div>

            </section>

        </main>
    </div>
</div>

<script>
(function () {
    const sidebar = document.getElementById('appSidebar');
    const overlay = document.getElementById('sidebarOverlay');
    const toggle = document.getElementById('menuToggle');
    const closeBtn = document.getElementById('sidebarClose');

    function openSidebar() {
        sidebar.classList.add('is-open');
        overlay.classList.add('is-open');
    }
    function closeSidebar() {
        sidebar.classList.remove('is-open');
        overlay.classList.remove('is-open');
    }

    toggle?.addEventListener('click', () => {
        sidebar.classList.contains('is-open') ? closeSidebar() : openSidebar();
    });
    overlay?.addEventListener('click', closeSidebar);
    closeBtn?.addEventListener('click', closeSidebar);
})();
</script>

</body>
</html>
