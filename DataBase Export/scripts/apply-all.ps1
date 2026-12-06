<#
.SYNOPSIS
    Aplica los scripts manuales de GERDIS en el orden documentado.

.DESCRIPTION
    Ejecuta 00, 01, 06, 02, 03, 04 y opcionalmente 05. Solicita las
    contraseñas y no las escribe en el repositorio. El Administrador inicial
    se crea con un hash Bcrypt generado por PHP.

    La ejecución sigue siendo manual y controlada: este script solo evita
    errores de orden y de tipeo. Revise el README y el checklist antes de
    usarlo en producción.

.EXAMPLE
    .\apply-all.ps1 -Server 127.0.0.1 -Port 3306 -User root
#>
[CmdletBinding()]
param(
    [string]$MySqlBin = 'mysql',
    [string]$PhpBin = 'php',
    [string]$Server = '127.0.0.1',
    [int]$Port = 3306,
    [string]$User = 'root',
    [string]$Password,
    [string]$AppPassword,
    [string]$ReportPassword,
    [string]$MaintenancePassword,
    [string]$AdminEmail = 'admin@sena.edu.co',
    [string]$AdminName = 'Administrador GERDIS',
    [string]$AdminPassword,
    [switch]$SkipAdmin,
    [switch]$SkipChecks
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\backup\common.ps1')

function ConvertTo-SqlLiteral {
    param([string]$Value)
    return "'" + $Value.Replace("'", "''") + "'"
}

$manualDir = Split-Path -Parent $PSScriptRoot
$scripts = @(
    '00-create-database.sql',
    '01-schema.sql',
    '06-laravel-infrastructure.sql',
    '02-reference-data.sql',
    '03-app-users.sql',
    '04-views.sql'
)
if (-not $SkipChecks) {
    $scripts += '05-checks.sql'
}

$plainMySqlPassword = Read-PlainPassword -Password $Password -Prompt "Contraseña MySQL para $User"
$plainAppPassword = Read-PlainPassword -Password $AppPassword -Prompt 'Contraseña para gerdis_app'
$plainReportPassword = Read-PlainPassword -Password $ReportPassword -Prompt 'Contraseña para gerdis_report'
$plainMaintenancePassword = Read-PlainPassword -Password $MaintenancePassword -Prompt 'Contraseña para gerdis_maint'

if ($plainAppPassword.Length -lt 12 -or $plainReportPassword.Length -lt 12 -or $plainMaintenancePassword.Length -lt 12) {
    throw 'Las contraseñas de los usuarios de base de datos deben tener al menos 12 caracteres.'
}

$adminHash = ''
if (-not $SkipAdmin) {
    $plainAdminPassword = Read-PlainPassword -Password $AdminPassword -Prompt 'Contraseña temporal del Administrador'
    if ($plainAdminPassword.Length -lt 12) {
        throw 'La contraseña temporal del Administrador debe tener al menos 12 caracteres.'
    }

    $env:GERDIS_ADMIN_PASSWORD = $plainAdminPassword
    try {
        $adminHash = & $PhpBin -r 'echo password_hash(getenv("GERDIS_ADMIN_PASSWORD"), PASSWORD_BCRYPT);'
        if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($adminHash)) {
            throw 'No fue posible generar el hash del Administrador con PHP.'
        }
    }
    finally {
        Remove-Item Env:\GERDIS_ADMIN_PASSWORD -ErrorAction SilentlyContinue
    }
    $adminHash = $adminHash.Trim()
}

$header = @"
SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET time_zone = '+00:00';
SET @app_password = $(ConvertTo-SqlLiteral $plainAppPassword);
SET @report_password = $(ConvertTo-SqlLiteral $plainReportPassword);
SET @maintenance_password = $(ConvertTo-SqlLiteral $plainMaintenancePassword);
SET @admin_email = $(ConvertTo-SqlLiteral $AdminEmail);
SET @admin_name = $(ConvertTo-SqlLiteral $AdminName);
SET @admin_password_hash = $(if ($SkipAdmin) { 'NULL' } else { ConvertTo-SqlLiteral $adminHash });

"@

$parts = New-Object System.Collections.Generic.List[string]
$parts.Add($header)
foreach ($script in $scripts) {
    $path = Join-Path $manualDir $script
    if (-not (Test-Path -LiteralPath $path)) {
        throw "No se encontró el script: $path"
    }
    $parts.Add("-- >>> $script")
    $parts.Add((Get-Content -LiteralPath $path -Raw -Encoding UTF8))
    $parts.Add('')
}

$tempSql = Join-Path ([IO.Path]::GetTempPath()) ("gerdis-apply-{0}.sql" -f ([Guid]::NewGuid().ToString('N')))
$defaultsFile = $null
$stdoutFile = Join-Path ([IO.Path]::GetTempPath()) ("gerdis-apply-{0}.out" -f ([Guid]::NewGuid().ToString('N')))
$stderrFile = Join-Path ([IO.Path]::GetTempPath()) ("gerdis-apply-{0}.err" -f ([Guid]::NewGuid().ToString('N')))

try {
    [IO.File]::WriteAllText($tempSql, ($parts -join "`n"), [Text.UTF8Encoding]::new($false))
    $defaultsFile = New-MySqlDefaultsFile -User $User -Password $plainMySqlPassword -HostName $Server -Port $Port

    Write-Host 'Aplicando scripts manuales de GERDIS ...' -ForegroundColor Cyan
    $cmdLine = '/c ""{0}" "--defaults-extra-file={1}" --default-character-set=utf8mb4 < "{2}""' -f $MySqlBin, $defaultsFile, $tempSql

    $processInfo = New-Object System.Diagnostics.ProcessStartInfo
    $processInfo.FileName = $env:ComSpec
    $processInfo.Arguments = $cmdLine
    $processInfo.UseShellExecute = $false
    $processInfo.CreateNoWindow = $true
    $processInfo.RedirectStandardOutput = $true
    $processInfo.RedirectStandardError = $true

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $processInfo
    $null = $process.Start()
    $stdoutTask = $process.StandardOutput.ReadToEndAsync()
    $stderrTask = $process.StandardError.ReadToEndAsync()
    $process.WaitForExit()
    $stdoutText = $stdoutTask.Result
    $stderrText = $stderrTask.Result

    Set-Content -LiteralPath $stdoutFile -Value $stdoutText -Encoding UTF8
    Set-Content -LiteralPath $stderrFile -Value $stderrText -Encoding UTF8

    if ($stdoutText) { Write-Host $stdoutText }
    if ($stderrText) { Write-Warning $stderrText }

    if ($process.ExitCode -ne 0) {
        throw "La aplicación de scripts falló con código $($process.ExitCode). Revise $stderrFile"
    }

    Write-Host ''
    Write-Host 'Esquema y datos iniciales aplicados.' -ForegroundColor Green
    Write-Host 'Salida completa guardada en:' -ForegroundColor Yellow
    Write-Host "  stdout: $stdoutFile"
    Write-Host "  stderr: $stderrFile"
    Write-Host 'Guarde la salida como evidencia en docs/evidencias/mysql/.' -ForegroundColor Yellow
}
finally {
    Remove-TempFile -Path $defaultsFile
    Remove-TempFile -Path $tempSql
}
