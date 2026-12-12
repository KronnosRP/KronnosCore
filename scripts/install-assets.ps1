# ==========================================================
# KronnosCore - Instalador dos assets (pacote do Google Drive)
# ==========================================================
# Extrai a pasta [-KronnosMods] de um pacote baixado do Google
# Drive (RAR completo, ZIP de assets ou 7z), conferindo o hash
# quando informado.
#
# Uso com arquivo baixado (recomendado):
#   powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Archive C:\Downloads\KronnosCore.rar
#
# Uso com link do Drive (convertido automaticamente para download):
#   powershell -ExecutionPolicy Bypass -File scripts\install-assets.ps1 -Url "https://drive.google.com/file/d/ID/view?usp=sharing"
#
# Com verificacao de integridade:
#   ... -Sha256 0123456789abcdef...
#
# Requisitos: PowerShell 5.1+. ZIP usa Expand-Archive; 7z e rar exigem 7-Zip.

[CmdletBinding(DefaultParameterSetName = 'Archive')]
param(
    [Parameter(ParameterSetName = 'Archive', Mandatory = $true)]
    [string]$Archive,

    [Parameter(ParameterSetName = 'Url', Mandatory = $true)]
    [string]$Url,

    [string]$Sha256,
    [string]$Destination,
    [switch]$Force,
    [switch]$KeepDownload
)

$ErrorActionPreference = 'Stop'

# $PSScriptRoot pode vir vazio na avaliacao dos defaults do param no PowerShell 5.1.
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $Destination) { $Destination = Join-Path (Split-Path -Parent $scriptDir) 'server-data\resources' }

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

function Resolve-DownloadUrl {
    param([string]$Link)

    # https://drive.google.com/file/d/<ID>/view?usp=sharing
    if ($Link -match 'drive\.google\.com/file/d/([A-Za-z0-9_-]+)') {
        return "https://drive.usercontent.google.com/download?id=$($Matches[1])&export=download&confirm=t"
    }
    # https://drive.google.com/open?id=<ID>
    if ($Link -match 'drive\.google\.com/open\?id=([A-Za-z0-9_-]+)') {
        return "https://drive.usercontent.google.com/download?id=$($Matches[1])&export=download&confirm=t"
    }
    return $Link
}

function Get-PackageKind {
    param([string]$File)

    $bytes = New-Object byte[] 8
    $stream = [System.IO.File]::OpenRead($File)
    try { [void]$stream.Read($bytes, 0, 8) } finally { $stream.Dispose() }

    if ($bytes[0] -eq 0x50 -and $bytes[1] -eq 0x4B) { return 'zip' }
    if ($bytes[0] -eq 0x37 -and $bytes[1] -eq 0x7A -and $bytes[2] -eq 0xBC -and $bytes[3] -eq 0xAF) { return '7z' }
    if ($bytes[0] -eq 0x52 -and $bytes[1] -eq 0x61 -and $bytes[2] -eq 0x72 -and $bytes[3] -eq 0x21) { return 'rar' }
    throw 'Formato do pacote nao reconhecido. Use um arquivo .zip, .7z ou .rar.'
}

function Test-SevenZip {
    try {
        $null = Get-SevenZip
        return $true
    }
    catch {
        return $false
    }
}

function Expand-Package {
    param(
        [string]$File,
        [string]$Target
    )

    New-Item -ItemType Directory -Path $Target -Force | Out-Null
    $kind = Get-PackageKind -File $File

    if ($kind -eq 'zip' -and -not (Test-SevenZip)) {
        Expand-Archive -LiteralPath $File -DestinationPath $Target -Force
        return
    }

    $sevenZip = Get-SevenZip
    if ($kind -ne 'zip') {
        Write-Host "Pacote $kind grande: a extracao pode levar varios minutos..."
    }
    & $sevenZip x $File "-o$Target" -y
    if ($LASTEXITCODE -ne 0) {
        throw "7-Zip retornou codigo $LASTEXITCODE."
    }
}

function Find-AssetFolder {
    param([string]$Root)

    $candidate = Join-Path $Root '[-KronnosMods]'
    if (Test-Path -LiteralPath $candidate) { return $candidate }

    # Pacote completo: KronnosCore\server-data\resources\[-KronnosMods]
    $match = Get-ChildItem -LiteralPath $Root -Recurse -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -eq '[-KronnosMods]' } |
        Select-Object -First 1

    if ($match) { return $match.FullName }
    return $null
}

$downloaded = $false
$staging = $null
$package = $null

if ($PSCmdlet.ParameterSetName -eq 'Url') {
    $downloadUrl = Resolve-DownloadUrl -Link $Url
    $package = Join-Path ([System.IO.Path]::GetTempPath()) ('kronnos-assets-' + [Guid]::NewGuid().ToString('N') + '.bin')
    $downloaded = $true
    Write-Host "Baixando pacote de $downloadUrl"
    Write-Host 'Arquivos de ~5 GB podem levar bastante tempo, dependendo da conexao.'
    $client = New-Object System.Net.WebClient
    try {
        $client.Headers.Add('User-Agent', 'KronnosCore-installer')
        $client.DownloadFile($downloadUrl, $package)
    }
    finally {
        $client.Dispose()
    }
}
else {
    if (-not (Test-Path -LiteralPath $Archive)) {
        throw "Arquivo nao encontrado: $Archive"
    }
    $package = (Resolve-Path -LiteralPath $Archive).Path
}

try {
    if ($Sha256) {
        Write-Host 'Conferindo SHA-256 do pacote...'
        $actual = (Get-FileHash -LiteralPath $package -Algorithm SHA256).Hash
        if ($actual -ne $Sha256.Trim()) {
            throw "Hash nao confere.`n  esperado: $($Sha256.Trim())`n  obtido:   $actual"
        }
        Write-Host 'Hash verificado.'
    }
    else {
        Write-Warning 'Nenhum -Sha256 informado. A integridade do pacote nao sera verificada.'
    }

    $staging = Join-Path ([System.IO.Path]::GetTempPath()) ('kronnos-extract-' + [Guid]::NewGuid().ToString('N'))
    Write-Host "Extraindo $([System.IO.Path]::GetFileName($package))..."
    Expand-Package -File $package -Target $staging

    $source = Find-AssetFolder -Root $staging
    if (-not $source) {
        # Pacote criado a partir do conteudo da pasta, sem a pasta raiz.
        $nested = Get-ChildItem -LiteralPath $staging -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -eq 'KronnosCore' }
        if ($nested) {
            throw 'A pasta [-KronnosMods] nao foi encontrada dentro do pacote completo. Verifique se o RAR esta integro.'
        }
        $source = $staging
    }

    $target = Join-Path $Destination '[-KronnosMods]'
    if (Test-Path -LiteralPath $target) {
        if (-not $Force) {
            throw "A pasta $target ja existe. Use -Force para substituir."
        }
        Remove-Item -LiteralPath $target -Recurse -Force
    }

    if (-not (Test-Path -LiteralPath $Destination)) {
        New-Item -ItemType Directory -Path $Destination | Out-Null
    }

    Move-Item -LiteralPath $source -Destination $target

    $files = Get-ChildItem -LiteralPath $target -Recurse -File
    $size = ($files | Measure-Object -Property Length -Sum).Sum
    if (-not $size) { $size = 0 }

    Write-Host ''
    Write-Host "Assets instalados em $target"
    Write-Host ('  {0:N0} arquivos, {1:N2} GB' -f $files.Count, ($size / 1GB))
    Write-Host ''
    Write-Host 'Confirme que [-KronnosMods] esta listado no server.cfg antes de iniciar.'
}
finally {
    if ($staging -and (Test-Path -LiteralPath $staging)) {
        Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ($downloaded -and -not $KeepDownload -and $package -and (Test-Path -LiteralPath $package)) {
        Remove-Item -LiteralPath $package -Force -ErrorAction SilentlyContinue
    }
}
