<!DOCTYPE html>
<html lang="es">

<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="description" content="SISTEMA GERDIS: Plataforma avanzada para la gestión de equipos y recursos tecnológicos. Selecciona tu rol de Portero o Administrador para continuar.">
  <title>SISTEMA GERDIS</title>
  <link rel="preload" href="{{ Vite::asset('resources/fonts/sora-v17-latin-800.woff2') }}" as="font" type="font/woff2" crossorigin>
  @php
    $homeCss = str_replace("@import './root.css';", '', file_get_contents(resource_path('css/home.css')));
  @endphp
  <style>
    @font-face {
      font-display: block;
      font-family: 'Sora';
      font-style: normal;
      font-weight: 800;
      src: url('{{ Vite::asset('resources/fonts/sora-v17-latin-800.woff2') }}') format('woff2');
    }

    {!! file_get_contents(resource_path('css/root.css')) !!}
    {!! $homeCss !!}
  </style>
</head>
<body>

  <!-- Encabezado -->
  <header class="gerdis-header">
    <div class="gerdis-container">
      <h1 id="titulo" class="gerdis-title font-display">SISTEMA <span>GERDIS</span></h1>
      <p class="gerdis-subtitle">Selecciona tu rol para continuar. El sistema adapta las herramientas disponibles según el tipo de acceso.</p>
    </div>
  </header>

  <!-- Tarjetas de acceso -->
  <main class="access-section">
    <div class="gerdis-container">
      <div class="access-grid">

        <a id="btnPortero" href="portero" class="access-card card-portero">
          <div class="access-card-top">
            <div class="access-icon-wrap">
              <svg xmlns="http://www.w3.org/2000/svg" width="50%" height="50%" fill="currentColor" class="bi bi-shield-lock-fill" viewBox="0 0 16 16">
                <path fill-rule="evenodd" d="M8 0c-.69 0-1.843.265-2.928.56-1.11.3-2.229.655-2.887.87a1.54 1.54 0 0 0-1.044 1.262c-.596 4.477.787 7.795 2.465 9.99a11.8 11.8 0 0 0 2.517 2.453c.386.273.744.482 1.048.625.28.132.581.24.829.24s.548-.108.829-.24a7 7 0 0 0 1.048-.625 11.8 11.8 0 0 0 2.517-2.453c1.678-2.195 3.061-5.513 2.465-9.99a1.54 1.54 0 0 0-1.044-1.263 63 63 0 0 0-2.887-.87C9.843.266 8.69 0 8 0m0 5a1.5 1.5 0 0 1 .5 2.915l.385 1.99a.5.5 0 0 1-.491.595h-.788a.5.5 0 0 1-.49-.595l.384-1.99A1.5 1.5 0 0 1 8 5"/>
              </svg>
            </div>
            <span class="access-role-label">Acceso operativo</span>
            <h2 class="access-title">Portero</h2>
            <p class="access-desc">
              Registra el ingreso y salida de equipos tecnológicos, valida credenciales y consulta el estado de los dispositivos en portería.
            </p>
            
          </div>
          <span class="access-cta">Ingresar como portero <i class="bi bi-arrow-right"></i></span>
          <span class="kbd-badge kbd-badge-success">Tecla 1</span>
        </a>

        <a id="btnAdministrador" href="administrador" class="access-card card-admin">
          <div class="access-card-top">
            <div class="access-icon-wrap">
              <svg xmlns="http://www.w3.org/2000/svg" width="50%" height="50%" fill="currentColor" class="bi bi-person-gear" viewBox="0 0 16 16">
                <path d="M11 5a3 3 0 1 1-6 0 3 3 0 0 1 6 0M8 7a2 2 0 1 0 0-4 2 2 0 0 0 0 4m.256 7a4.5 4.5 0 0 1-.229-1.004H3c.001-.246.154-.986.832-1.664C4.484 10.68 5.711 10 8 10q.39 0 .74.025c.226-.341.496-.65.804-.918Q8.844 9.002 8 9c-5 0-6 3-6 4s1 1 1 1zm3.63-4.54c.18-.613 1.048-.613 1.229 0l.043.148a.64.64 0 0 0 .921.382l.136-.074c.561-.306 1.175.308.87.869l-.075.136a.64.64 0 0 0 .382.92l.149.045c.612.18.612 1.048 0 1.229l-.15.043a.64.64 0 0 0-.38.921l.074.136c.305.561-.309 1.175-.87.87l-.136-.075a.64.64 0 0 0-.92.382l-.045.149c-.18.612-1.048.612-1.229 0l-.043-.15a.64.64 0 0 0-.921-.38l-.136.074c-.561.305-1.175-.309-.87-.87l.075-.136a.64.64 0 0 0-.382-.92l-.148-.045c-.613-.18-.613-1.048 0-1.229l.148-.043a.64.64 0 0 0 .382-.921l-.074-.136c-.306-.561.308-1.175.869-.87l.136.075a.64.64 0 0 0 .92-.382zM14 12.5a1.5 1.5 0 1 0-3 0 1.5 1.5 0 0 0 3 0"/>
              </svg>
            </div>
            <span class="access-role-label">Acceso administrativo</span>
            <h2 class="access-title">Administrador</h2>
            <p class="access-desc">
              Administra usuarios, inventario, reportes y configuración general del sistema GERDIS con permisos completos.
            </p>
            
          </div>
          <span class="access-cta">Ingresar como administrador <i class="bi bi-arrow-right"></i></span>
          <span class="kbd-badge kbd-badge-primary">Tecla 2</span>
        </a>

      </div>
    </div>
  </main>

  <button class="help-tour-btn" id="helpTour" aria-label="Ayuda">
    <svg xmlns="http://www.w3.org/2000/svg" width="50%" height="50%" fill="currentColor" class="bi bi-question-lg" viewBox="0 0 16 16" style="display: block; stroke: currentColor; stroke-width: 1px;">
      <path fill-rule="evenodd" d="M4.475 5.458c-.284 0-.514-.23-.514-.514C3.96 2.58 5.766 1 8.14 1c2.26 0 3.931 1.38 3.931 3.422 0 1.547-.96 2.385-2.36 3.32-.423.284-.814.59-1.12.923A2.8 2.8 0 0 0 8 9.583a.514.514 0 0 1-1.028 0c0-1.011.453-1.673 1.01-2.14.364-.306.776-.595 1.184-.87 1.258-.847 1.938-1.42 1.938-2.305 0-1.458-1.164-2.316-2.903-2.316-1.742 0-2.81 1.03-2.81 2.49 0 .284-.23.514-.514.514M8 14a1 1 0 1 1 0-2 1 1 0 0 1 0 2"/>
    </svg>
  </button>

  <script>
    document.addEventListener("keydown", function(e) {

      if (e.key === "1") {
        document.getElementById("btnPortero").focus();
        setTimeout(() => {
          document.getElementById("btnPortero").click();
        }, 150);
      }

      if (e.key === "2") {
        document.getElementById("btnAdministrador").focus();
        setTimeout(() => {
          document.getElementById("btnAdministrador").click();
        }, 150);
      }

    });
  </script>
  @vite(['resources/js/driver_home.js'])
</body>
</html>