<#
.SYNOPSIS
    Respaldo cifrado de la base de datos GERDIS.

.DESCRIPTION
    Genera un dump consistente de MySQL 8.4 con mysqldump, lo comprime con
    gzip, lo cifra con AES-256-CBC + PBKDF2-SHA256 y escribe un manifiesto con
    los conteos de filas y el hash SHA-256.

    El respaldo NO se guarda en el mismo servidor de base de datos. Copie el
    archivo .sql.gz.enc y su .manifest.json a un almacenamiento externo.

.PARAMETER MysqlDumpBin
    Ruta o nombre de mysqldump. Por defecto se busca en PATH.

.EXAMPLE
    .\backup.ps1 -User gerdis_maint

.EXAMPLE
    .\backup.ps1 -NoEncrypt
#>
[CmdletBinding()]
param(
    [string]$MysqlDumpBin = 'mysqldump',
    [string]$MySqlClient = '',
    [string]$Server = '127.0.0.1',
    [int]$Port = 3306,
    [string]$User = 'gerdis_maint',
    [string]$Database = 'gerdis',
    [string]$OutDir = (Join-Path $PSScriptRoot 'output'),
    [string]$Password,
    [string]$EncryptionPassword,
    [switch]$NoEncrypt
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'common.ps1')

function Resolve-MySqlClient {
    param([string]$DumpBin, [string]$Client)
    if (-not [string]::IsNullOrWhiteSpace($Client)) {
        return $Client
    }
    if (Test-Path -LiteralPath $DumpBin) {
        $candidate = Join-Path (Split-Path -Parent $DumpBin) 'mysql.exe'
        if (Test-Path -LiteralPath $candidate) {
            return $candidate
        }
    }
    return 'mysql'
}

$mysqlClient = Resolve-MySqlClient -DumpBin $MysqlDumpBin -Client $MySqlClient
$timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$baseName = "gerdis_$timestamp"
$null = New-Item -ItemType Directory -Path $OutDir -Force
$logFile = Join-Path $OutDir 'backup.log'
$sqlFile = Join-Path $OutDir "$baseName.sql"
$gzFile = Join-Path $OutDir "$baseName.sql.gz"
$encFile = Join-Path $OutDir "$baseName.sql.gz.enc"
$manifestFile = Join-Path $OutDir "$baseName.manifest.json"

$plainPassword = Read-PlainPassword -Password $Password -Prompt "Contraseña MySQL para $User"
$plainEncryptionPassword = $null
if (-not $NoEncrypt) {
    $plainEncryptionPassword = Read-PlainPassword -Password $EncryptionPassword -Prompt 'Contraseña de cifrado del respaldo'
    if ($plainEncryptionPassword.Length -lt 12) {
        throw 'La contraseña de cifrado debe tener al menos 12 caracteres.'
    }
}

$defaultsFile = $null
try {
    Write-GerdisLog -LogFile $logFile -Message "Inicio de respaldo de $Database en $Server`:$Port"
    $defaultsFile = New-MySqlDefaultsFile -User $User -Password $plainPassword -HostName $Server -Port $Port

    Write-Host "Generando dump de $Database ..."
    $dumpArgs = @(
        "--defaults-extra-file=$defaultsFile",
        '--single-transaction',
        '--quick',
        '--routines',
        '--triggers',
        '--events',
        '--hex-blob',
        '--no-tablespaces',
        '--default-character-set=utf8mb4',
        '--set-gtid-purged=OFF',
        '--skip-lock-tables',
        "--result-file=$sqlFile",
        $Database
    )

    & $MysqlDumpBin @dumpArgs
    if ($LASTEXITCODE -ne 0) {
        throw "mysqldump falló con código $LASTEXITCODE."
    }
    if (-not (Test-Path -LiteralPath $sqlFile)) {
        throw 'mysqldump no generó el archivo esperado.'
    }

    Write-Host 'Obteniendo conteos de filas ...'
    $counts = Get-GerdisTableCounts -MySqlClient $mysqlClient -DefaultsFile $defaultsFile -Database $Database

    Compress-GzipFile -InputFile $sqlFile -OutputFile $gzFile

    $finalFile = $gzFile
    $encrypted = $false
    if (-not $NoEncrypt) {
        Write-Host 'Cifrando respaldo con AES-256 ...'
        Protect-GerdisFile -InputFile $gzFile -OutputFile $encFile -Password $plainEncryptionPassword
        $finalFile = $encFile
        $encrypted = $true
    }

    $sha256 = Get-FileSha256 -Path $finalFile
    $manifest = [ordered]@{
        generated_at_utc = (Get-Date).ToUniversalTime().ToString('o')
        database         = $Database
        source_host      = $Server
        source_port      = $Port
        encrypted        = $encrypted
        file             = (Split-Path -Leaf $finalFile)
        sha256           = $sha256
        row_counts       = $counts
        mysql_dump       = $MysqlDumpBin
    }
    $manifest | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $manifestFile -Encoding UTF8

    Remove-TempFile -Path $sqlFile
    if ($encrypted) {
        Remove-TempFile -Path $gzFile
    }

    Write-GerdisLog -LogFile $logFile -Message "Respaldo completado: $finalFile (sha256=$sha256)"
    Write-Host ''
    Write-Host 'Respaldo completado correctamente.' -ForegroundColor Green
    Write-Host "Archivo   : $finalFile"
    Write-Host "Manifiesto: $manifestFile"
    Write-Host "SHA-256   : $sha256"
    Write-Host ''
    Write-Host 'Copie el archivo y el manifiesto a un almacenamiento externo.' -ForegroundColor Yellow
}
catch {
    Write-GerdisLog -LogFile $logFile -Message "ERROR: $($_.Exception.Message)"
    # Si el manifiesto no se escribió, el respaldo está incompleto: se eliminan
    # los artefactos parciales para no dejar archivos engañosos.
    if (-not (Test-Path -LiteralPath $manifestFile)) {
        Remove-TempFile -Path $sqlFile
        Remove-TempFile -Path $gzFile
        Remove-TempFile -Path $encFile
    }
    throw
}
finally {
    Remove-TempFile -Path $defaultsFile
}
