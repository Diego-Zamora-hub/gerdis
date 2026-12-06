<#
.SYNOPSIS
    Crea o restablece el Administrador inicial de GERDIS sin escribir la
    contraseña en el repositorio.

.DESCRIPTION
    Solicita la contraseña del Administrador, genera un hash Bcrypt con PHP y
    ejecuta un INSERT/UPDATE idempotente en la tabla users. El usuario queda
    con must_change_password = TRUE.

    Requiere:
      * MySQL 8.4 y el cliente mysql.
      * PHP 8.3+ con password_hash disponible.

.EXAMPLE
    .\create-initial-admin.ps1 -Server 127.0.0.1 -Port 3306 -User root
#>
[CmdletBinding()]
param(
    [string]$MySqlBin = 'mysql',
    [string]$PhpBin = 'php',
    [string]$Server = '127.0.0.1',
    [int]$Port = 3306,
    [string]$User = 'root',
    [string]$Password,
    [string]$AdminEmail = 'admin@sena.edu.co',
    [string]$AdminName = 'Administrador GERDIS',
    [string]$AdminPassword
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\backup\common.ps1')

function ConvertTo-SqlLiteral {
    param([string]$Value)
    return "'" + $Value.Replace("'", "''") + "'"
}

if ([string]::IsNullOrWhiteSpace($AdminEmail)) {
    $AdminEmail = Read-Host -Prompt 'Correo del Administrador'
}
if ([string]::IsNullOrWhiteSpace($AdminName)) {
    $AdminName = Read-Host -Prompt 'Nombre del Administrador'
}

$plainAdminPassword = Read-PlainPassword -Password $AdminPassword -Prompt 'Contraseña temporal del Administrador'
if ($plainAdminPassword.Length -lt 12) {
    throw 'La contraseña temporal debe tener al menos 12 caracteres.'
}

$plainMySqlPassword = Read-PlainPassword -Password $Password -Prompt "Contraseña MySQL para $User"

$env:GERDIS_ADMIN_PASSWORD = $plainAdminPassword
try {
    $hash = & $PhpBin -r 'echo password_hash(getenv("GERDIS_ADMIN_PASSWORD"), PASSWORD_BCRYPT);'
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($hash)) {
        throw 'No fue posible generar el hash con PHP. Verifique que php esté en PATH.'
    }
}
finally {
    Remove-Item Env:\GERDIS_ADMIN_PASSWORD -ErrorAction SilentlyContinue
}

$hash = $hash.Trim()
$emailSql = ConvertTo-SqlLiteral $AdminEmail
$nameSql = ConvertTo-SqlLiteral $AdminName
$hashSql = ConvertTo-SqlLiteral $hash

$sql = @"
USE ``gerdis``;
INSERT INTO ``users``
  (``name``, ``email``, ``password_hash``, ``role``, ``active``, ``must_change_password``, ``failed_login_attempts``, ``locked_until``)
VALUES
  ($nameSql, $emailSql, $hashSql, 'ADMINISTRADOR', TRUE, TRUE, 0, NULL)
ON DUPLICATE KEY UPDATE
  ``name`` = VALUES(``name``),
  ``password_hash`` = VALUES(``password_hash``),
  ``role`` = 'ADMINISTRADOR',
  ``active`` = TRUE,
  ``must_change_password`` = TRUE,
  ``failed_login_attempts`` = 0,
  ``locked_until`` = NULL;

SELECT ``id``, ``name``, ``email``, ``role``, ``active``, ``must_change_password``
FROM ``users``
WHERE ``email`` = $emailSql;
"@

$defaultsFile = $null
try {
    $defaultsFile = New-MySqlDefaultsFile -User $User -Password $plainMySqlPassword -HostName $Server -Port $Port
    & $MySqlBin "--defaults-extra-file=$defaultsFile" '--default-character-set=utf8mb4' "--execute=$sql"
    if ($LASTEXITCODE -ne 0) {
        throw "No fue posible crear el Administrador (código $LASTEXITCODE)."
    }
    Write-Host ''
    Write-Host 'Administrador creado o actualizado.' -ForegroundColor Green
    Write-Host 'La contraseña debe cambiarse en el primer ingreso.' -ForegroundColor Yellow
}
finally {
    Remove-TempFile -Path $defaultsFile
}
