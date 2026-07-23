<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>GERDIS · Acceso de Administrador</title>

<!-- Google Fonts -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;600;700&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
@vite(['resources/css/app.css', 'resources/js/app.js'])
<style>
  
</style>
</head>
<body>

<div class="brand-wrap">

  <!-- Encabezado -->
  <header class="gerdis-header">
    <div class="container">
      <!-- Mensaje flotante
    <span class="gerdis-badge">
        <i class="bi bi-shield-lock-fill"></i> Acceso de portería
      </span> -->
      <h1 class="gerdis-title font-display">SISTEMA <span>GERDIS</span></h1>
      <p class="gerdis-subtitle">Verificación de identidad para administradores</p>
    </div>
  </header>

  <div class="auth-card">
    <div class="auth-card-inner">

      <span class="auth-eyebrow"><i class="bi bi-shield-lock-fill"></i> Acceso de Administrador</span>

      <h2>Iniciar sesión</h2>
      <p class="subtitle">Ingresa tus credenciales institucionales para continuar.</p>

      <form novalidate>

        <div class="input-icon-group">
          <div class="form-floating">
            <input type="text" class="form-control" id="usuario" placeholder="Usuario" autocomplete="username" required>
            <i class="bi bi-person-fill field-icon"></i>
            <label for="usuario">Usuario</label>
          </div>
        </div>

        <div class="input-icon-group">
          <div class="form-floating">
            <input type="password" class="form-control" id="password" placeholder="Contraseña" autocomplete="current-password" required>
            <i class="bi bi-lock-fill field-icon"></i>
            <label for="password">Contraseña</label>
            <button type="button" class="toggle-pw" id="togglePw" aria-label="Mostrar contraseña">
              <i class="bi bi-eye-fill" id="togglePwIcon"></i>
            </button>
          </div>
        </div>

        <div class="extra-row">
          <div class="form-check">
            <input class="form-check-input" type="checkbox" id="recordar">
            <label class="form-check-label" for="recordar">Recordarme</label>
          </div>
          <a href="#">¿Olvidó su contraseña?</a>
        </div>

        <div class="btn-group-actions">
          <button type="button" class="btn btn-volver">
            <i class="bi bi-arrow-left"></i> Volver
          </button>
          <button type="submit" class="btn btn-acceder">
            Acceder <i class="bi bi-box-arrow-in-right"></i>
          </button>
        </div>

      </form>

      <div class="security-footer">
        <i class="bi bi-shield-check"></i>
        <span>Conexión cifrada · Acceso monitoreado</span>
      </div>

    </div>
  </div>

</div>

<script>
  const pwInput = document.getElementById('password');
  const toggleBtn = document.getElementById('togglePw');
  const toggleIcon = document.getElementById('togglePwIcon');

  toggleBtn.addEventListener('click', () => {
    const isPassword = pwInput.type === 'password';
    pwInput.type = isPassword ? 'text' : 'password';
    toggleIcon.classList.toggle('bi-eye-fill', !isPassword);
    toggleIcon.classList.toggle('bi-eye-slash-fill', isPassword);
  });

  document.querySelector('form').addEventListener('submit', function(e){
    e.preventDefault();
  });
</script>

</body>
</html>
