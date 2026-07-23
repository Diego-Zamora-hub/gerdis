<!DOCTYPE html>
<html lang="es">

<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>SISTEMA GERDIS · Acceso de portería</title>
  <link rel="preload" href="{{ Vite::asset('resources/fonts/inter-v20-latin-regular.woff2') }}" as="font" type="font/woff2" crossorigin>
  <link rel="preload" href="{{ Vite::asset('resources/fonts/inter-v20-latin-600.woff2') }}" as="font" type="font/woff2" crossorigin>
  <link rel="preload" href="{{ Vite::asset('resources/fonts/sora-v17-latin-700.woff2') }}" as="font" type="font/woff2" crossorigin>
  <link rel="preload" href="{{ Vite::asset('resources/fonts/sora-v17-latin-800.woff2') }}" as="font" type="font/woff2" crossorigin>
  <link rel="preload" href="{{ Vite::asset('resources/fonts/jetbrains-mono-v24-latin-500.woff2') }}" as="font" type="font/woff2" crossorigin>
  @php
    $loginPorteroCss = str_replace("@import './root.css';", '', file_get_contents(resource_path('css/login_portero.css')));
  @endphp
  <style>
    @font-face {
      font-display: block;
      font-family: 'Inter';
      font-style: normal;
      font-weight: 400;
      src: url('{{ Vite::asset('resources/fonts/inter-v20-latin-regular.woff2') }}') format('woff2');
    }

    @font-face {
      font-display: block;
      font-family: 'Inter';
      font-style: normal;
      font-weight: 600;
      src: url('{{ Vite::asset('resources/fonts/inter-v20-latin-600.woff2') }}') format('woff2');
    }

    @font-face {
      font-display: block;
      font-family: 'Sora';
      font-style: normal;
      font-weight: 700;
      src: url('{{ Vite::asset('resources/fonts/sora-v17-latin-700.woff2') }}') format('woff2');
    }

    @font-face {
      font-display: block;
      font-family: 'Sora';
      font-style: normal;
      font-weight: 800;
      src: url('{{ Vite::asset('resources/fonts/sora-v17-latin-800.woff2') }}') format('woff2');
    }

    @font-face {
      font-display: block;
      font-family: 'JetBrains Mono';
      font-style: normal;
      font-weight: 500;
      src: url('{{ Vite::asset('resources/fonts/jetbrains-mono-v24-latin-500.woff2') }}') format('woff2');
    }

    {!! file_get_contents(resource_path('css/root.css')) !!}
    {!! $loginPorteroCss !!}
  </style>
</head>

<body>

  <!-- Encabezado -->
  <header class="gerdis-header">
    <div class="container">
      <!-- Mensaje flotante
    <span class="gerdis-badge">
        <i class="bi bi-shield-lock-fill"></i> Acceso de portería
      </span> -->
      <h1 class="gerdis-title font-display">SISTEMA <span>GERDIS</span></h1>
      <p class="gerdis-subtitle">Verificación de identidad para el registro de equipos</p>
    </div>
  </header>

  <!-- Panel de PIN -->
  <main class="pin-section">
    <div class="container d-flex justify-content-center">
      <div class="pin-card">

        <h2 class="pin-title">Ingresa tu PIN</h2>
        <p class="pin-hint">Digita el código de 4 dígitos asignado a tu turno</p>

        <form id="pinForm" novalidate>
          <div class="pin-inputs" id="pinInputs">
            <input type="text" inputmode="numeric" pattern="[0-9]*" maxlength="1" class="pin-box" aria-label="Dígito 1 del PIN" autocomplete="off">
            <input type="text" inputmode="numeric" pattern="[0-9]*" maxlength="1" class="pin-box" aria-label="Dígito 2 del PIN" autocomplete="off">
            <input type="text" inputmode="numeric" pattern="[0-9]*" maxlength="1" class="pin-box" aria-label="Dígito 3 del PIN" autocomplete="off">
            <input type="text" inputmode="numeric" pattern="[0-9]*" maxlength="1" class="pin-box" aria-label="Dígito 4 del PIN" autocomplete="off">
          </div>

          <p class="pin-error-msg" id="pinError">El PIN debe tener 4 dígitos.</p>

          <div class="pin-actions">
            <button type="button" class="btn-gerdis-secondary" id="btnVolver">
              <i class="bi bi-arrow-left me-1"></i>Volver
            </button>
            <button type="submit" class="btn-gerdis-primary" id="btnAcceder">
              Acceder<i class="bi bi-arrow-right ms-1"></i>
            </button>
          </div>
        </form>

        <p class="pin-footnote">CONEXIÓN CIFRADA</p>
      </div>
    </div>
  </main>

  <script>
    const inputs = Array.from(document.querySelectorAll('.pin-box'));
    const form = document.getElementById('pinForm');
    const errorMsg = document.getElementById('pinError');
    const btnVolver = document.getElementById('btnVolver');

    inputs.forEach((input, index) => {
      input.addEventListener('input', (e) => {
        const value = e.target.value.replace(/[^0-9]/g, '');
        e.target.value = value.slice(-1);

        if (e.target.value) {
          e.target.classList.add('filled');
          if (index < inputs.length - 1) {
            inputs[index + 1].focus();
          }
        } else {
          e.target.classList.remove('filled');
        }
        errorMsg.classList.remove('show');
      });

      input.addEventListener('keydown', (e) => {
        if (e.key === 'Backspace' && !e.target.value && index > 0) {
          inputs[index - 1].focus();
          inputs[index - 1].value = '';
          inputs[index - 1].classList.remove('filled');
        }
        if (e.key === 'ArrowLeft' && index > 0) {
          inputs[index - 1].focus();
        }
        if (e.key === 'ArrowRight' && index < inputs.length - 1) {
          inputs[index + 1].focus();
        }
      });

      input.addEventListener('paste', (e) => {
        e.preventDefault();
        const digits = (e.clipboardData.getData('text') || '').replace(/[^0-9]/g, '').split('');
        digits.forEach((digit, i) => {
          if (inputs[i]) {
            inputs[i].value = digit;
            inputs[i].classList.add('filled');
          }
        });
        const nextEmpty = inputs.findIndex(inp => !inp.value);
        (nextEmpty === -1 ? inputs[inputs.length - 1] : inputs[nextEmpty]).focus();
      });
    });

    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const pin = inputs.map(i => i.value).join('');
      if (pin.length < 4) {
        errorMsg.classList.add('show');
        const firstEmpty = inputs.find(i => !i.value) || inputs[0];
        firstEmpty.focus();
        return;
      }
      errorMsg.classList.remove('show');
      // Aquí se conectaría la validación real del PIN contra el backend.
      alert('PIN ingresado: ' + pin);
    });

    btnVolver.addEventListener('click', () => {
      window.history.back();
    });

    inputs[0].focus();
  </script>
</body>

</html>