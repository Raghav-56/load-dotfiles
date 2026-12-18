# Loader for PowerShell, dot-sourced from $PROFILE by install-profile.ps1.
#
# Order: common/*.ps1, os/<os>.ps1, host.ps1, local.ps1.
# host.ps1 belongs to one machine and is written by whatever sets that machine up.
# local.ps1 is yours and is never touched. Missing files are skipped.
#
# Keep this file and the ones it loads free of PowerShell 7-only syntax
# (no ??, ?:, &&, ||) so that they still parse in Windows PowerShell 5.1.

# Scripts and "pwsh -NonInteractive" runs need none of this.
if ([Environment]::GetCommandLineArgs() -contains '-NonInteractive') { return }

$ldRoot = Join-Path $HOME '.config/powershell'

if ($PSVersionTable.PSEdition -eq 'Desktop' -or $IsWindows) { $ldOs = 'windows' }
elseif ($IsMacOS) { $ldOs = 'macos' }
else { $ldOs = 'linux' }

$ldFiles = @()
$commonDir = Join-Path $ldRoot 'common'
if (Test-Path -LiteralPath $commonDir) {
    $ldFiles += Get-ChildItem -LiteralPath $commonDir -Filter '*.ps1' | Sort-Object Name | ForEach-Object { $_.FullName }
}
$ldFiles += Join-Path $ldRoot "os/$ldOs.ps1"
$ldFiles += Join-Path $ldRoot 'host.ps1'
$ldFiles += Join-Path $ldRoot 'local.ps1'

foreach ($ldFile in $ldFiles) {
    if (Test-Path -LiteralPath $ldFile) {
        try { . $ldFile }
        catch { Write-Warning "loader: $ldFile failed: $($_.Exception.Message)" }
    }
}

Remove-Variable ldRoot, ldOs, ldFiles, commonDir, ldFile -ErrorAction SilentlyContinue
