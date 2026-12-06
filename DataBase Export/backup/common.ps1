# ============================================================================
# GERDIS - Utilidades comunes de respaldo y restauración
# ----------------------------------------------------------------------------
# Compatible con Windows PowerShell 5.1 y PowerShell 7.
# No imprime contraseñas. Los archivos temporales se eliminan al finalizar.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Read-PlainPassword {
    param(
        [Parameter(Mandatory = $false)]
        [string]$Password,
        [Parameter(Mandatory = $true)]
        [string]$Prompt
    )

    if ($null -ne $Password -and $Password.Length -gt 0) {
        return $Password
    }

    $secure = Read-Host -Prompt $Prompt -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    }
    finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}

function New-MySqlDefaultsFile {
    param(
        [Parameter(Mandatory = $true)][string]$User,
        [Parameter(Mandatory = $true)][string]$Password,
        [Parameter(Mandatory = $true)][string]$HostName,
        [Parameter(Mandatory = $true)][int]$Port,
        [Parameter(Mandatory = $false)][string]$Socket
    )

    $path = Join-Path ([IO.Path]::GetTempPath()) ("gerdis-mysql-{0}.cnf" -f ([Guid]::NewGuid().ToString('N')))
    $lines = @(
        '[client]',
        "host=$HostName",
        "port=$Port",
        "user=$User",
        "password=$Password",
        'default-character-set=utf8mb4'
    )
    if (-not [string]::IsNullOrWhiteSpace($Socket)) {
        $lines += "socket=$Socket"
    }

    # El archivo debe existir solo para el usuario actual.
    [IO.File]::WriteAllLines($path, $lines, [Text.UTF8Encoding]::new($false))

    try {
        $acl = Get-Acl -Path $path
        $acl.SetAccessRuleProtection($true, $false)
        $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
            [Security.Principal.WindowsIdentity]::GetCurrent().Name,
            'FullControl',
            'Allow'
        )
        $acl.AddAccessRule($rule)
        Set-Acl -Path $path -AclObject $acl
    }
    catch {
        # En entornos sin ACL de Windows se conserva el archivo temporal.
    }

    return $path
}

function Remove-TempFile {
    param([Parameter(Mandatory = $false)][string]$Path)
    if (-not [string]::IsNullOrWhiteSpace($Path) -and (Test-Path -LiteralPath $Path)) {
        Remove-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    }
}

function Compress-GzipFile {
    param(
        [Parameter(Mandatory = $true)][string]$InputFile,
        [Parameter(Mandatory = $true)][string]$OutputFile
    )

    $inStream = [IO.File]::OpenRead($InputFile)
    try {
        $outStream = [IO.File]::Create($OutputFile)
        try {
            $gzip = New-Object IO.Compression.GZipStream($outStream, [IO.Compression.CompressionMode]::Compress, $true)
            try {
                $inStream.CopyTo($gzip)
            }
            finally {
                $gzip.Dispose()
            }
        }
        finally {
            $outStream.Dispose()
        }
    }
    finally {
        $inStream.Dispose()
    }
}

function Expand-GzipFile {
    param(
        [Parameter(Mandatory = $true)][string]$InputFile,
        [Parameter(Mandatory = $true)][string]$OutputFile
    )

    $inStream = [IO.File]::OpenRead($InputFile)
    try {
        $gzip = New-Object IO.Compression.GZipStream($inStream, [IO.Compression.CompressionMode]::Decompress)
        try {
            $outStream = [IO.File]::Create($OutputFile)
            try {
                $gzip.CopyTo($outStream)
            }
            finally {
                $outStream.Dispose()
            }
        }
        finally {
            $gzip.Dispose()
        }
    }
    finally {
        $inStream.Dispose()
    }
}

function Protect-GerdisFile {
    param(
        [Parameter(Mandatory = $true)][string]$InputFile,
        [Parameter(Mandatory = $true)][string]$OutputFile,
        [Parameter(Mandatory = $true)][string]$Password
    )

    $magic = [Text.Encoding]::ASCII.GetBytes('GERDIS1')
    $salt = New-Object byte[] 16
    $iv = New-Object byte[] 16
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($salt)
        $rng.GetBytes($iv)
    }
    finally {
        $rng.Dispose()
    }

    $kdf = [Security.Cryptography.Rfc2898DeriveBytes]::new(
        $Password,
        $salt,
        100000,
        [Security.Cryptography.HashAlgorithmName]::SHA256
    )
    try {
        $key = $kdf.GetBytes(32)
    }
    finally {
        $kdf.Dispose()
    }

    $aes = [Security.Cryptography.Aes]::Create()
    try {
        $aes.KeySize = 256
        $aes.BlockSize = 128
        $aes.Mode = [Security.Cryptography.CipherMode]::CBC
        $aes.Padding = [Security.Cryptography.PaddingMode]::PKCS7
        $aes.Key = $key
        $aes.IV = $iv

        $inStream = [IO.File]::OpenRead($InputFile)
        try {
            $outStream = [IO.File]::Create($OutputFile)
            try {
                $outStream.Write($magic, 0, $magic.Length)
                $outStream.Write($salt, 0, $salt.Length)
                $outStream.Write($iv, 0, $iv.Length)

                $encryptor = $aes.CreateEncryptor()
                try {
                    $crypto = New-Object Security.Cryptography.CryptoStream(
                        $outStream,
                        $encryptor,
                        [Security.Cryptography.CryptoStreamMode]::Write
                    )
                    try {
                        $inStream.CopyTo($crypto)
                        $crypto.FlushFinalBlock()
                    }
                    finally {
                        $crypto.Dispose()
                    }
                }
                finally {
                    $encryptor.Dispose()
                }
            }
            finally {
                $outStream.Dispose()
            }
        }
        finally {
            $inStream.Dispose()
        }
    }
    finally {
        $aes.Dispose()
    }
}

function Unprotect-GerdisFile {
    param(
        [Parameter(Mandatory = $true)][string]$InputFile,
        [Parameter(Mandatory = $true)][string]$OutputFile,
        [Parameter(Mandatory = $true)][string]$Password
    )

    $inStream = [IO.File]::OpenRead($InputFile)
    try {
        $magic = New-Object byte[] 7
        if ($inStream.Read($magic, 0, $magic.Length) -ne $magic.Length) {
            throw 'El archivo cifrado está incompleto.'
        }
        if ([Text.Encoding]::ASCII.GetString($magic) -ne 'GERDIS1') {
            throw 'El archivo no tiene el formato cifrado GERDIS1.'
        }

        $salt = New-Object byte[] 16
        $iv = New-Object byte[] 16
        if ($inStream.Read($salt, 0, $salt.Length) -ne $salt.Length) { throw 'Falta el salt del archivo.' }
        if ($inStream.Read($iv, 0, $iv.Length) -ne $iv.Length) { throw 'Falta el IV del archivo.' }

        $kdf = [Security.Cryptography.Rfc2898DeriveBytes]::new(
            $Password,
            $salt,
            100000,
            [Security.Cryptography.HashAlgorithmName]::SHA256
        )
        try {
            $key = $kdf.GetBytes(32)
        }
        finally {
            $kdf.Dispose()
        }

        $aes = [Security.Cryptography.Aes]::Create()
        try {
            $aes.KeySize = 256
            $aes.BlockSize = 128
            $aes.Mode = [Security.Cryptography.CipherMode]::CBC
            $aes.Padding = [Security.Cryptography.PaddingMode]::PKCS7
            $aes.Key = $key
            $aes.IV = $iv

            $decryptor = $aes.CreateDecryptor()
            try {
                $crypto = New-Object Security.Cryptography.CryptoStream(
                    $inStream,
                    $decryptor,
                    [Security.Cryptography.CryptoStreamMode]::Read
                )
                try {
                    $outStream = [IO.File]::Create($OutputFile)
                    try {
                        $crypto.CopyTo($outStream)
                    }
                    finally {
                        $outStream.Dispose()
                    }
                }
                finally {
                    $crypto.Dispose()
                }
            }
            finally {
                $decryptor.Dispose()
            }
        }
        finally {
            $aes.Dispose()
        }
    }
    finally {
        $inStream.Dispose()
    }
}

function Get-FileSha256 {
    param([Parameter(Mandatory = $true)][string]$Path)

    # Se usa .NET directamente para que funcione también en hosts de
    # Windows PowerShell 5.1 donde Get-FileHash no está disponible.
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        $stream = [IO.File]::OpenRead($Path)
        try {
            $hash = $sha.ComputeHash($stream)
        }
        finally {
            $stream.Dispose()
        }
    }
    finally {
        $sha.Dispose()
    }

    return ([BitConverter]::ToString($hash) -replace '-', '').ToLowerInvariant()
}

function Write-GerdisLog {
    param(
        [Parameter(Mandatory = $true)][string]$LogFile,
        [Parameter(Mandatory = $true)][string]$Message
    )

    $line = '{0:yyyy-MM-ddTHH:mm:ssZ} {1}' -f [DateTime]::UtcNow, $Message
    Add-Content -LiteralPath $LogFile -Value $line -Encoding UTF8
}

function Get-GerdisTableCounts {
    param(
        [Parameter(Mandatory = $true)][string]$MySqlClient,
        [Parameter(Mandatory = $true)][string]$DefaultsFile,
        [Parameter(Mandatory = $true)][string]$Database
    )

    $tables = @(
        'users', 'apprentices', 'devices', 'gates', 'operating_calendar',
        'non_operating_days', 'movements', 'movement_corrections',
        'anomaly_reviews', 'audit_logs', 'label_prints', 'shift_closures',
        'shift_closure_movements', 'pending_stay_reviews',
        'sessions', 'cache', 'cache_locks', 'jobs', 'job_batches',
        'failed_jobs', 'password_reset_tokens', 'migrations'
    )

    $selects = foreach ($table in $tables) {
        "SELECT '$table' AS tabla, COUNT(*) AS filas FROM ``$table``"
    }
    $sql = ($selects -join "`nUNION ALL`n") + ';'

    $output = & $MySqlClient "--defaults-extra-file=$DefaultsFile" '--batch' '--skip-column-names' "--database=$Database" "--execute=$sql"
    if ($LASTEXITCODE -ne 0) {
        throw "No fue posible obtener el conteo de filas (código $LASTEXITCODE)."
    }

    $counts = [ordered]@{}
    foreach ($line in $output) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $parts = $line -split "`t"
        if ($parts.Count -ge 2) {
            $counts[$parts[0]] = [int64]$parts[1]
        }
    }
    return $counts
}
