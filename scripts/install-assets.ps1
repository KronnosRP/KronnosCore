# ==========================================================
# KronnosCore - Instalador dos assets (GitHub Releases)
# ==========================================================
# Baixa as partes do pacote [-KronnosMods] de uma release do
# GitHub, confere os checksums e extrai em server-data\resources.
#
# Uso com download automatico:
#   powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Repo usuario/KronnosCore
#
# Uso com partes ja baixadas manualmente:
#   powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -PartsDirectory C:\Downloads\kronnos-assets
#
# Requisitos: 7-Zip instalado (https://7-zip.org/) e PowerShell 5.1+.

[CmdletBinding(DefaultParameterSetName = 'GitHub')]
param(
    [Parameter(ParameterSetName = 'GitHub', Mandatory = $true)]
    [string]$Repo,

    [Parameter(ParameterSetName = 'GitHub')]
    [string]$Tag = 'latest',

    [Parameter(ParameterSetName = 'Local', Mandatory = $true)]
    [string]$PartsDirectory,

    [string]$Destination,
    [switch]$KeepArchive
)

$ErrorActionPreference = 'Stop'

# $PSScriptRoot pode vir vazio na avaliacao dos defaults do param no PowerShell 5.1.
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $Destination) { $Destination = Join-Path (Split-Path -Parent $scriptDir) 'server-data\resources' }

function Find-SevenZip {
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

function Test-Checksums {
    param(
        [string]$Directory,
        [string]$SumsFile
    )

    if (-not (Test-Path -LiteralPath $SumsFile)) {
        Write-Warning "SHA256SUMS.txt nao encontrado em $Directory. Checksums nao serao verificados."
        return
    }

    $failures = @()
    foreach ($line in Get-Content -LiteralPath $SumsFile) {
        if ($line -match '^\s*([0-9a-fA-F]{64})\s+\*?(.+?)\s*$') {
            $expected = $Matches[1].ToLowerInvariant()
            $name = $Matches[2]
            $file = Join-Path $Directory $name
            if (-not (Test-Path -LiteralPath $file)) {
                $failures += "ausente: $name"
                continue
            }
            $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($actual -ne $expected) {
                $failures += "hash invalido: $name"
            }
        }
    }

    if ($failures.Count -gt 0) {
        throw ("Falha na verificacao dos arquivos:`n  " + ($failures -join "`n  "))
    }
    Write-Host 'Checksums verificados com sucesso.'
}

$sevenZip = Find-SevenZip

if ($PSCmdlet.ParameterSetName -eq 'GitHub') {
    $work = Join-Path ([System.IO.Path]::GetTempPath()) ('kronnos-assets-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $work | Out-Null
    Write-Host "Baixando assets de $Repo ($Tag) para $work"

    $headers = @{ 'User-Agent' = 'KronnosCore-installer' }
    if ($env:GITHUB_TOKEN) {
        $headers['Authorization'] = "Bearer $env:GITHUB_TOKEN"
    }

    if ($Tag -eq 'latest') {
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers $headers
    }
    else {
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/tags/$Tag" -Headers $headers
    }

    $assets = $release.assets | Where-Object {
        $_.name -like 'KronnosMods.7z.*' -or $_.name -eq 'SHA256SUMS.txt'
    }

    if (-not ($assets | Where-Object { $_.name -like 'KronnosMods.7z.*' })) {
        throw 'A release nao possui partes KronnosMods.7z.*. Verifique a tag informada.'
    }

    foreach ($asset in $assets) {
        $target = Join-Path $work $asset.name
        Write-Host "  baixando $($asset.name) ($([math]::Round($asset.size / 1MB, 1)) MB)"
        Invoke-WebRequest -Uri $asset.browser_download_url -Headers $headers -OutFile $target
    }

    Test-Checksums -Directory $work -SumsFile (Join-Path $work 'SHA256SUMS.txt')
    $partsDir = $work
}
else {
    if (-not (Test-Path -LiteralPath $PartsDirectory)) {
        throw "Pasta de partes nao encontrada: $PartsDirectory"
    }
    Test-Checksums -Directory $PartsDirectory -SumsFile (Join-Path $PartsDirectory 'SHA256SUMS.txt')
    $partsDir = $PartsDirectory
}

$firstPart = Get-ChildItem -LiteralPath $partsDir -Filter 'KronnosMods.7z.001' -File |
    Select-Object -First 1

if (-not $firstPart) {
    throw "Parte inicial KronnosMods.7z.001 nao encontrada em $partsDir."
}

if (-not (Test-Path -LiteralPath $Destination)) {
    New-Item -ItemType Directory -Path $Destination | Out-Null
}

Write-Host "Extraindo $($firstPart.Name) em $Destination"
& $sevenZip x $firstPart.FullName "-o$Destination" -y
if ($LASTEXITCODE -ne 0) {
    throw "7-Zip retornou codigo $LASTEXITCODE."
}

$expected = Join-Path $Destination '[-KronnosMods]'
if (-not (Test-Path -LiteralPath $expected)) {
    throw "Extracao terminou, mas $expected nao foi encontrado. Verifique o conteudo do pacote."
}

if (-not $KeepArchive -and $PSCmdlet.ParameterSetName -eq 'GitHub') {
    Remove-Item -LiteralPath $partsDir -Recurse -Force
}

Write-Host ''
Write-Host "Assets instalados em $expected"
Write-Host 'Inicie o servidor e confirme que [-KronnosMods] esta listado no server.cfg.'
