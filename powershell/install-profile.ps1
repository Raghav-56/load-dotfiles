<#
.SYNOPSIS
Adds (or removes) the load-dotfiles block in the PowerShell 7 profile.

.DESCRIPTION
The PowerShell 7 profile lives in the Documents folder, which OneDrive may have
moved. This script asks Windows for that folder, backs the profile up the first
time it changes it, and keeps one marked block that dot-sources the loader in
~/.config/powershell. Other lines are never touched. Running it again changes
nothing. It also runs in Windows PowerShell 5.1.

.PARAMETER Remove
Remove the block instead of adding it.

.PARAMETER ProfilePath
Use this file instead of the one found from the Documents folder.

.EXAMPLE
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-profile.ps1 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Remove,
    [string]$ProfilePath
)

$ErrorActionPreference = 'Stop'

$begin = '# >>> load-dotfiles:powershell >>> managed by load-dotfiles, do not edit between markers'
$end = '# <<< load-dotfiles:powershell <<<'

if (-not $ProfilePath) {
    if ($env:OS -eq 'Windows_NT') {
        $docs = [Environment]::GetFolderPath('MyDocuments')
        $ProfilePath = Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1'
    }
    else {
        $ProfilePath = Join-Path $HOME '.config/powershell/Microsoft.PowerShell_profile.ps1'
    }
}

$exists = Test-Path -LiteralPath $ProfilePath
$text = ''
$bom = $false
if ($exists) {
    $bytes = [System.IO.File]::ReadAllBytes($ProfilePath)
    $bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    $text = [System.IO.File]::ReadAllText($ProfilePath)
}

# Keep the file's own line endings; a new file gets the Windows default.
$nl = "`n"
if ((-not $exists -and $env:OS -eq 'Windows_NT') -or $text.Contains("`r`n")) { $nl = "`r`n" }

$lines = @(
    $begin,
    'if ($PSVersionTable.PSVersion.Major -ge 7) {',
    '    $ldLoader = Join-Path $HOME ''.config/powershell/loader.ps1''',
    '    if (Test-Path -LiteralPath $ldLoader) { . $ldLoader }',
    '    Remove-Variable ldLoader -ErrorAction SilentlyContinue',
    '}',
    $end
)
$block = $lines -join $nl

$pattern = '(?s)' + [regex]::Escape($begin) + '.*?' + [regex]::Escape($end)
$found = [regex]::Match($text, $pattern)

if ($Remove) {
    if (-not $found.Success) { Write-Output "No load-dotfiles block in $ProfilePath"; return }
    # Take the blank line added before the block, and its line break, with it.
    $removal = [regex]::Match($text, '(\r?\n)?' + $pattern + '(\r?\n)?')
    $new = $text.Remove($removal.Index, $removal.Length)
}
elseif ($found.Success) {
    if ($found.Value -eq $block) { Write-Output "Up to date: $ProfilePath"; return }
    $new = $text.Remove($found.Index, $found.Length).Insert($found.Index, $block)
}
else {
    $new = $text
    if ($new.Length -gt 0 -and -not $new.EndsWith("`n")) { $new += $nl }
    if ($new.Length -gt 0) { $new += $nl }
    $new += $block + $nl
}

if (-not $PSCmdlet.ShouldProcess($ProfilePath, 'Update profile')) { return }

$dir = Split-Path -Parent $ProfilePath
if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }

if ($exists) {
    # Back up outside OneDrive, so sync never sees a second copy.
    $backupDir = Join-Path $HOME '.config/powershell/backup'
    New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backup = Join-Path $backupDir ((Split-Path -Leaf $ProfilePath) + ".$stamp")
    Copy-Item -LiteralPath $ProfilePath -Destination $backup
    Write-Output "Backup: $backup"
}

[System.IO.File]::WriteAllText($ProfilePath, $new, (New-Object System.Text.UTF8Encoding($bom)))
Write-Output "Updated: $ProfilePath"
