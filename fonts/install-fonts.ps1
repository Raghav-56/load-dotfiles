$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Get-Sha256([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    $sha256 = [Security.Cryptography.SHA256]::Create()
    try {
        [BitConverter]::ToString($sha256.ComputeHash($stream)).Replace("-", "")
    } finally {
        $sha256.Dispose()
        $stream.Dispose()
    }
}

$workDir = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $workDir | Out-Null
try {
    $archive = Join-Path $workDir '0xProto.zip'
    $url = 'https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/0xProto.zip'
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $archive
    $expected = (Get-Content -LiteralPath (Join-Path $PSScriptRoot '0xProto.zip.sha256')) -split '\s+'
    if ((Get-Sha256 $archive) -ne $expected[0]) {
        throw 'SHA-256 mismatch for 0xProto.zip'
    }
    $extracted = Join-Path $workDir 'fonts'
    [IO.Compression.ZipFile]::ExtractToDirectory($archive, $extracted)

    $fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $fontKey = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    New-Item -ItemType Directory -Path $fontDir -Force | Out-Null
    if (-not (Test-Path -LiteralPath $fontKey)) {
        New-Item -Path $fontKey | Out-Null
    }

    foreach ($font in Get-ChildItem -LiteralPath $extracted -Filter '*.ttf' -File) {
        $target = Join-Path $fontDir $font.Name
        # A font file that is already installed stays: Windows keeps installed
        # fonts open, so it often cannot be replaced, and any 0xProto build works.
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
            Copy-Item -LiteralPath $font.FullName -Destination $target
        }

        # Match the full names embedded in the v3.4.0 TTFs.
        $name = $font.BaseName -creplace 'NerdFont', ' Nerd Font' -creplace '(Mono|Propo)', ' $1'
        $name = ($name -creplace '-Regular$', '' -replace '-', ' ') + ' (TrueType)'
        if ((Get-Item -LiteralPath $fontKey).GetValue($name) -cne $target) {
            New-ItemProperty -LiteralPath $fontKey -Name $name -Value $target -PropertyType String -Force | Out-Null
        }
    }
} finally {
    Remove-Item -LiteralPath $workDir -Recurse -Force
}
