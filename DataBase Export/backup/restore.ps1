<#
.SYNOPSIS
    Restaura un respaldo GERDIS en una base temporal y verifica los conteos.

.DESCRIPTION
    Acepta archivos .sql, .sql.gz o .sql.gz.enc. Si el archivo está cifrado,
    solicita la contraseña de cifrado. Restaura en una base temporal
    (gerdis_restore_test por defecto), nunca sobre producción, y compara los
    conteos de filas con el manifiesto generado por backup.ps1.

.PARAMETER BackupFile
    Ruta del archivo de respaldo.

.PARAMETER TargetDatabase
    Base temporal de restauración. Debe ser un nombre simple.

.EXAMPLE
    .\restore.ps1 -BackupFile .\output\gerdis_20261206_120000.sql.gz.enc

.EXAMPLE
    .\restore.ps1 -BackupFile .\output\gerdis_20261206_120000.sql.gz -NoVerify
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$BackupFile,
    [string]$MySqlBin = 'mysql',
    [string]$Server = '127.0.0.1',
    [int]$Port = 3306,
    [string]$User = 'root',
    [string]$Password,
    [string]$TargetDatabase = 'gerdis_restore_test',
    [string]$EncryptionPassword,
    [switch]$Force,
    [switch]$NoVerify
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'common.ps1')

if (-not (Test-Path -LiteralPath $BackupFile)) {
    throw "No existe el archivo de respaldo: $BackupFile"
}
if ($TargetDatabase -notmatch '^[A-Za-z0-9_]+$') {
    throw 'TargetDatabase solo puede contener letras, números y guion bajo.'
}

$backupPath = (Resolve-Path -LiteralPath $BackupFile).Path
$backupDir = Split-Path -Parent $backupPath
$backupLeaf = Split-Path -Leaf $backupPath
$baseName = $backupLeaf -replace '\.sql\.gz\.enc$', '' -replace '\.sql\.gz$', '' -replace '\.sql$', ''
$manifestFile = Join-Path $backupDir "$baseName.manifest.json"
$logFile = Join-Path $backupDir 'restore.log'

$plainPassword = Read-PlainPassword -Password $Password -Prompt "Contraseña MySQL para $User"

$tempGz = $null
$tempSql = $null
$defaultsFile = $null
$stdoutFile = $null
$stderrFile = $null

function Invoke-MySqlFile {
    param(
        [string]$Client,
        [string]$DefaultsFile,
        [string]$Database,
        [string]$SqlFile,
        [string]$StdOut,
        [string]$StdErr
    )

    $arguments = @(
        "--defaults-extra-file=$DefaultsFile",
        '--default-character-set=utf8mb4',
        "--init-command=SET @gerdis_restore = 1; SET time_zone = '+00:00';",
        $Database
    )

    $quotedArguments = foreach ($argument in $arguments) {
        if ($argument -match '[\s"]') {
            '"{0}"' -f ($argument -replace '"', '\"')
        }
        else {
            $argument
        }
    }

    # cmd.exe permite redirigir el archivo sin cargarlo en memoria. El doble
    # juego de comillas exteriores es necesario cuando la ruta tiene espacios.
    $cmdLine = '/c ""{0}" {1} < "{2}""' -f $Client, ($quotedArguments -join ' '), $SqlFile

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

    Set-Content -LiteralPath $StdOut -Value $stdoutText -Encoding UTF8
    Set-Content -LiteralPath $StdErr -Value $stderrText -Encoding UTF8

    if ($process.ExitCode -ne 0) {
        throw "La restauración falló con código $($process.ExitCode). $stderrText"
    }
}

try {
    Write-GerdisLog -LogFile $logFile -Message "Inicio de restauración de $backupLeaf en $TargetDatabase"

    $restoreSql = $backupPath
    if ($backupLeaf -match '\.enc$') {
        $plainEncryptionPassword = Read-PlainPassword -Password $EncryptionPassword -Prompt 'Contraseña de cifrado del respaldo'
        $tempGz = Join-Path ([IO.Path]::GetTempPath()) ("gerdis-restore-{0}.sql.gz" -f ([Guid]::NewGuid().ToString('N')))
        Unprotect-GerdisFile -InputFile $backupPath -OutputFile $tempGz -Password $plainEncryptionPassword
        $restoreSql = $tempGz
    }

    if ($restoreSql -match '\.gz$') {
        $tempSql = Join-Path ([IO.Path]::GetTempPath()) ("gerdis-restore-{0}.sql" -f ([Guid]::NewGuid().ToString('N')))
        Expand-GzipFile -InputFile $restoreSql -OutputFile $tempSql
        $restoreSql = $tempSql
    }

    $defaultsFile = New-MySqlDefaultsFile -User $User -Password $plainPassword -HostName $Server -Port $Port

    $exists = & $MySqlBin "--defaults-extra-file=$defaultsFile" '--batch' '--skip-column-names' `
        "--execute=SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME = '$TargetDatabase';"
    if ($LASTEXITCODE -ne 0) {
        throw "No fue posible consultar el servidor MySQL (código $LASTEXITCODE)."
    }

    if ($exists) {
        if (-not $Force) {
            throw "La base $TargetDatabase ya existe. Use -Force para recrearla o elija otro nombre."
        }
        Write-Host "Eliminando base temporal existente $TargetDatabase ..."
        & $MySqlBin "--defaults-extra-file=$defaultsFile" "--execute=DROP DATABASE ``$TargetDatabase``;"
        if ($LASTEXITCODE -ne 0) {
            throw 'No fue posible eliminar la base temporal existente.'
        }
    }

    Write-Host "Creando base temporal $TargetDatabase ..."
    & $MySqlBin "--defaults-extra-file=$defaultsFile" `
        "--execute=CREATE DATABASE ``$TargetDatabase`` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"
    if ($LASTEXITCODE -ne 0) {
        throw 'No fue posible crear la base temporal.'
    }

    $stdoutFile = Join-Path ([IO.Path]::GetTempPath()) ("gerdis-restore-{0}.out" -f ([Guid]::NewGuid().ToString('N')))
    $stderrFile = Join-Path ([IO.Path]::GetTempPath()) ("gerdis-restore-{0}.err" -f ([Guid]::NewGuid().ToString('N')))

    Write-Host "Restaurando $backupLeaf ..."
    Invoke-MySqlFile -Client $MySqlBin -DefaultsFile $defaultsFile -Database $TargetDatabase `
        -SqlFile $restoreSql -StdOut $stdoutFile -StdErr $stderrFile

    if (-not $NoVerify -and (Test-Path -LiteralPath $manifestFile)) {
        Write-Host 'Verificando conteos contra el manifiesto ...'
        $manifest = Get-Content -LiteralPath $manifestFile -Raw | ConvertFrom-Json
        $actual = Get-GerdisTableCounts -MySqlClient $MySqlBin -DefaultsFile $defaultsFile -Database $TargetDatabase

        $failures = 0
        foreach ($table in $manifest.row_counts.PSObject.Properties.Name) {
            $expected = [int64]$manifest.row_counts.$table
            $found = if ($actual.Contains($table)) { [int64]$actual[$table] } else { -1 }
            if ($expected -eq $found) {
                $state = 'PASS'
            }
            else {
                $state = 'FALLA'
                $failures++
            }
            '{0,-28} esperado={1,8} restaurado={2,8} {3}' -f $table, $expected, $found, $state | Write-Host
        }

        if ($failures -gt 0) {
            throw "La restauración terminó con $failures tablas con conteos diferentes."
        }
        Write-Host 'Conteos verificados correctamente.' -ForegroundColor Green
    }
    elseif (-not (Test-Path -LiteralPath $manifestFile)) {
        Write-Warning "No se encontró $manifestFile. No se pudieron verificar los conteos."
    }

    Write-GerdisLog -LogFile $logFile -Message "Restauración completada en $TargetDatabase"
    Write-Host ''
    Write-Host 'Restauración completada correctamente.' -ForegroundColor Green
    Write-Host "Base temporal: $TargetDatabase"
    Write-Host 'Recuerde eliminarla cuando termine la prueba.' -ForegroundColor Yellow
}
catch {
    Write-GerdisLog -LogFile $logFile -Message "ERROR: $($_.Exception.Message)"
    throw
}
finally {
    Remove-TempFile -Path $defaultsFile
    Remove-TempFile -Path $tempGz
    Remove-TempFile -Path $tempSql
    Remove-TempFile -Path $stdoutFile
    Remove-TempFile -Path $stderrFile
}
