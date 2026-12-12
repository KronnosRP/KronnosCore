# ==========================================================
# KronnosCore - Empacotador do release (Google Drive)
# ==========================================================
# Gera o pacote publico a partir do repositorio, sem segredos:
#   - sem server.cfg e smartphone/config.json
#   - sem .git, build, cache, db, logs e node_modules
#   - sem pacotes antigos (.zip/.7z/.rar) dentro do arquivo
#   - com [-KronnosMods] quando o pacote e completo
#
# Uso:
#   powershell -ExecutionPolicy Bypass -File scripts\build-package.ps1 -Output C:\BASE\KronnosCore.zip
#   powershell -ExecutionPolicy Bypass -File scripts\build-package.ps1 -AssetsOnly -Output C:\BASE\KronnosMods.zip
#
# Formatos: .zip e .7z usam 7-Zip. .rar exige WinRAR (Rar.exe) instalado.
# O script valida o resultado e apaga o arquivo se encontrar credenciais.

[CmdletBinding()]
param(
    [string]$Source,
    [Parameter(Mandatory = $true)]
    [string]$Output,
    [switch]$AssetsOnly,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $Source) { $Source = Split-Path -Parent $scriptDir }
$Source = (Resolve-Path -LiteralPath $Source).Path

$Output = [System.IO.Path]::GetFullPath($Output)
if ((Test-Path -LiteralPath $Output) -and -not $Force) {
    throw "O arquivo $Output ja existe. Use -Force para substituir."
}
$outDir = Split-Path -Parent $Output
if (-not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Path $outDir | Out-Null
}

function Get-SevenZip {
    $candidates = @(
        'C:\Program Files\7-Zip\7z.exe',
        'C:\Program Files (x86)\7-Zip\7z.exe',
        (Get-Command 7z -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue)
    ) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }

    if (-not $candidates) {
        throw '7-Zip nao encontrado. Instale em https://7-zip.org/ e rode novamente.'
    }
    return @($candidates)[0]
}

function Get-RarTool {
    $candidates = @(
        'C:\Program Files\WinRAR\Rar.exe',
        'C:\Program Files (x86)\WinRAR\Rar.exe'
    ) | Where-Object { Test-Path -LiteralPath $_ }

    if (-not $candidates) { return $null }
    return @($candidates)[0]
}

$extension = [System.IO.Path]::GetExtension($Output).ToLowerInvariant()
if ($extension -notin @('.zip', '.7z', '.rar')) {
    throw 'Use uma saida .zip, .7z ou .rar.'
}
$type = $extension.TrimStart('.')

$secrets = @(
    'server-data\server.cfg',
    'server-data\resources\[smartphone]\smartphone\config.json'
)

$commonExcludes = @(
    '.git',
    'build',
    'server-data\cache',
    'server-data\db',
    'server-data\logs'
)

$recursiveExcludes = @('node_modules', '*.zip', '*.7z', '*.rar', '*.log', '*.bak', '*.dump')

if ($extension -eq '.rar') {
    $tool = Get-RarTool
    if (-not $tool) {
        throw 'Rar.exe nao encontrado. Instale o WinRAR ou gere o pacote em .zip/.7z.'
    }

    $rarExcludes = @()
    foreach ($item in $commonExcludes + $secrets) {
        $rarExcludes += "-x$item"
    }
    foreach ($item in $recursiveExcludes) {
        $rarExcludes += "-x$item"
    }

    if ($AssetsOnly) {
        Push-Location (Join-Path $Source 'server-data\resources')
        try {
            & $tool a -r -idq -ep1 $Output '[-KronnosMods]'
        }
        finally { Pop-Location }
    }
    else {
        & $tool a -r -idq -ep1 $Output (Join-Path $Source '*') @rarExcludes
    }
    if ($LASTEXITCODE -ne 0) { throw "Rar.exe retornou codigo $LASTEXITCODE." }
}
else {
    $sevenZip = Get-SevenZip
    $sevenZipExcludes = @()
    foreach ($item in $commonExcludes + $secrets) {
        $sevenZipExcludes += "-x!$item"
    }
    foreach ($item in $recursiveExcludes) {
        $sevenZipExcludes += "-xr!$item"
    }

    if ($AssetsOnly) {
        Push-Location (Join-Path $Source 'server-data\resources')
        try {
            & $sevenZip a "-t$type" $Output '[-KronnosMods]'
        }
        finally { Pop-Location }
    }
    else {
        & $sevenZip a "-t$type" $Output (Join-Path $Source '*') @sevenZipExcludes
    }
    if ($LASTEXITCODE -ne 0) { throw "7-Zip retornou codigo $LASTEXITCODE." }
}

# ----------------------------------------------------------
# Validacao: o pacote nao pode conter segredos nem runtime
# ----------------------------------------------------------
Write-Host 'Validando conteudo do pacote...'

if ($extension -eq '.rar') {
    $listing = & $tool lb $Output
}
else {
    $raw = & $sevenZip l $Output -slt
    $started = $false
    $listing = @()
    foreach ($line in $raw) {
        if ($line -match '^-{10,}') { $started = $true; continue }
        if ($started -and $line -match '^Path = (.*)$') { $listing += $Matches[1] }
    }
}

$problems = @()
foreach ($entry in $listing) {
    if (-not $entry) { continue }
    $normalized = $entry -replace '/', '\'
    if ($normalized -match '(^|\\)server\.cfg$') { $problems += $entry }
    if ($normalized -match '(^|\\)\[smartphone\]\\smartphone\\config\.json$') { $problems += $entry }
    if ($normalized -match '(^|\\)\.git(\\|$)') { $problems += $entry }
    if ($normalized -match '(^|\\)build(\\|$)') { $problems += $entry }
    if ($normalized -match '(^|\\)node_modules(\\|$)') { $problems += $entry }
    if ($normalized -match '(^|\\)server-data\\(cache|db|logs)(\\|$)') { $problems += $entry }}

if ($problems) {
    Remove-Item -LiteralPath $Output -Force -ErrorAction SilentlyContinue
    throw ("Pacote descartado: conteudo proibido encontrado:`n  " + (($problems | Select-Object -Unique -First 10) -join "`n  "))
}

$item = Get-Item -LiteralPath $Output
$hash = (Get-FileHash -LiteralPath $Output -Algorithm SHA256).Hash
$shaFile = "$Output.sha256"
Set-Content -LiteralPath $shaFile -Value ("{0}  {1}" -f $hash, $item.Name) -Encoding ASCII

Write-Host ''
Write-Host "Pacote criado: $($item.FullName)"
Write-Host ('  {0:N2} GB' -f ($item.Length / 1GB))
Write-Host "  SHA-256: $hash"
Write-Host "  Hash salvo em: $shaFile"
Write-Host ''
Write-Host 'Envie o arquivo ao Google Drive e atualize o README/docs com o link e o hash.'
