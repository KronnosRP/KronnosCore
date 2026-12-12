# ==========================================================
# KronnosCore - Empacotador de assets para GitHub Releases
# ==========================================================
# Gera um arquivo 7z dividido em partes de ate 1,8 GB para
# publicar em GitHub Releases. O repositorio Git guarda apenas
# codigo, configuracoes e documentacao.
#
# Uso:
#   powershell -ExecutionPolicy Bypass -File scripts\pack-assets.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\pack-assets.ps1 -VolumeSize 1900m
#
# Requisitos: 7-Zip instalado (https://7-zip.org/).

[CmdletBinding()]
param(
    [string]$Source,
    [string]$Output,
    [string]$ArchiveName = 'KronnosMods.7z',
    [string]$VolumeSize = '1800m',
    [int]$CompressionLevel = 5
)

$ErrorActionPreference = 'Stop'

# $PSScriptRoot pode vir vazio na avaliacao dos defaults do param no PowerShell 5.1.
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$repoRoot = Split-Path -Parent $scriptDir

if (-not $Source) { $Source = Join-Path $repoRoot 'server-data\resources\[-KronnosMods]' }
if (-not $Output) { $Output = Join-Path $repoRoot 'assets-release' }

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

$sevenZip = Find-SevenZip

if (-not (Test-Path -LiteralPath $Source)) {
    throw "Pasta de origem nao encontrada: $Source"
}

$resourcesRoot = Split-Path -Parent $Source
$sourceLeaf = Split-Path -Leaf $Source

if (-not (Test-Path -LiteralPath $Output)) {
    New-Item -ItemType Directory -Path $Output | Out-Null
}

$archivePath = Join-Path $Output $ArchiveName
Get-ChildItem -LiteralPath $Output -Filter "$ArchiveName.*" -File -ErrorAction SilentlyContinue |
    Remove-Item -Force

Write-Host "Origem : $Source"
Write-Host "Destino: $Output"
Write-Host "Partes : $VolumeSize"
Write-Host ''

# Executa o 7-Zip a partir de resources para preservar a pasta [-KronnosMods] no topo do arquivo.
Push-Location -LiteralPath $resourcesRoot
try {
    & $sevenZip a -t7z "-mx=$CompressionLevel" -mmt=on "-v$VolumeSize" $archivePath $sourceLeaf
    if ($LASTEXITCODE -ne 0) {
        throw "7-Zip retornou codigo $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}

$parts = Get-ChildItem -LiteralPath $Output -Filter "$ArchiveName.*" -File | Sort-Object Name
if (-not $parts) {
    throw 'Nenhuma parte foi gerada. Verifique a saida do 7-Zip.'
}

$checksumPath = Join-Path $Output 'SHA256SUMS.txt'
$lines = foreach ($part in $parts) {
    $hash = (Get-FileHash -LiteralPath $part.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    '{0}  {1}' -f $hash, $part.Name
}
$lines | Set-Content -LiteralPath $checksumPath -Encoding ASCII

Write-Host ''
Write-Host 'Arquivos gerados:'
$total = 0
foreach ($part in $parts) {
    $total += $part.Length
    '{0,10:N2} MB  {1}' -f ($part.Length / 1MB), $part.Name
}
'{0,10:N2} MB  TOTAL' -f ($total / 1MB)
Write-Host ''
Write-Host "Checksums: $checksumPath"
Write-Host ''
Write-Host 'Proximo passo:'
Write-Host '  1. Crie uma release no GitHub (tag vX.Y.Z).'
Write-Host '  2. Envie TODAS as partes KronnosMods.7z.001, .002, ... e o SHA256SUMS.txt.'
Write-Host '  3. Nao envie os assets para o repositorio Git: eles ficam apenas na release.'
