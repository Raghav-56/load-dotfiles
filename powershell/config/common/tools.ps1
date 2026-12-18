# Tool setup. Every tool is optional: nothing happens if it is not installed.

Import-Module PSReadLine -ErrorAction SilentlyContinue

# Run "<exe> <args>" once a week and dot-source the saved output, so that the
# slow part of a tool's shell setup is not paid on every start.
function Import-LdCachedInit {
    param([string]$Name, [string[]]$InitArgs)

    if (-not (Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue)) { return }

    $cacheDir = Join-Path $HOME '.cache'
    $cache = Join-Path $cacheDir "${Name}_init.ps1"
    if (-not (Test-Path -LiteralPath $cache) -or ((Get-Date) - (Get-Item -LiteralPath $cache).LastWriteTime).TotalDays -gt 7) {
        if (-not (Test-Path -LiteralPath $cacheDir)) { New-Item -ItemType Directory -Path $cacheDir -Force | Out-Null }
        & $Name @InitArgs | Out-File $cache -Encoding utf8
    }
    . $cache
}

$env:STARSHIP_CACHE = Join-Path $HOME '.cache/starship'
Import-LdCachedInit -Name starship -InitArgs @('init', 'powershell', '--print-full-init')
Import-LdCachedInit -Name zoxide -InitArgs @('init', 'powershell')

Remove-Item Function:\Import-LdCachedInit

# fzf lists files with fd, which skips ignored and hidden files.
if (Get-Command fd -CommandType Application -ErrorAction SilentlyContinue) {
    $env:FZF_DEFAULT_COMMAND = 'fd --type f'
}
