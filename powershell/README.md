# powershell

Sets up PowerShell 7 on Windows. The managed loader lives outside OneDrive, in `~/.config/powershell/`, and the real profile gets one guarded block that dot-sources it. Windows PowerShell 5.1 is left alone: it reads a different profile, and the block only runs on PowerShell 7 or newer.

## Loader order

Interactive sessions only (`-NonInteractive` skips it). The loader loads, in this order, skipping any that is missing:

1. `~/.config/powershell/common/*.ps1`: `aliases.ps1` (eza as `ls`, `ll`, `la`, `lla`), `functions.ps1` (`ghnew [name]`), `tools.ps1` (PSReadLine, starship, zoxide, `FZF_DEFAULT_COMMAND`)
2. `~/.config/powershell/os/windows.ps1`
3. `~/.config/powershell/host.ps1`: for one machine; this component never writes it
4. `~/.config/powershell/local.ps1`: yours; never written or tracked

Starship and zoxide are set up from a cached init script in `~/.cache`, rebuilt once a week. Each tool is skipped if it is not installed.

## Platform and prerequisites

Windows with PowerShell 7 (`pwsh`). Optional: `eza`, `fd`, `fzf`, `starship`, `zoxide`, `git`, `gh`. The execution policy must allow local scripts (`RemoteSigned`, the PowerShell 7 default on Windows). The files use only syntax that Windows PowerShell 5.1 can parse too, and are ASCII.

## The profile line, and OneDrive

PowerShell 7 reads `Documents\PowerShell\Microsoft.PowerShell_profile.ps1`. When OneDrive backs up Documents, that folder is not under `C:\Users\<user>\Documents`, and its path is not fixed. mise cannot target it: an edit entry's target must be one fixed path, and an edit takes no per-machine variants.

So this component asks Windows instead. `install-profile.ps1` finds the real Documents folder, backs the profile up to `~/.config/powershell/backup/` (outside OneDrive, so sync never sees a second copy), and adds or updates one marked block. Other lines stay. It keeps the file's line endings and BOM, and a second run changes nothing. The mise module runs it as a `post-dotfiles` hook, with Windows PowerShell 5.1 (`powershell.exe`, always installed), so `mise bootstrap` and `mise dot apply` do it for you. The hook only runs on Windows.

The block:

```powershell
# >>> load-dotfiles:powershell >>> managed by load-dotfiles, do not edit between markers
if ($PSVersionTable.PSVersion.Major -ge 7) {
    $ldLoader = Join-Path $HOME '.config/powershell/loader.ps1'
    if (Test-Path -LiteralPath $ldLoader) { . $ldLoader }
    Remove-Variable ldLoader -ErrorAction SilentlyContinue
}
# <<< load-dotfiles:powershell <<<
```

This is not a mise-managed block, so `mise bootstrap unapply` does not remove it. Use the script's `-Remove` switch (below).

## Install by hand

```powershell
New-Item -ItemType Directory -Force ~/.config/powershell | Out-Null
Copy-Item -Recurse -Force config/* ~/.config/powershell/
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-profile.ps1 -WhatIf   # preview
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-profile.ps1
```

## Install with mise

Copy this folder to `~/.config/mise/conf.d/powershell/`, add `powershell` to `env` in `~/.config/mise/miserc.local.toml`, then `mise bootstrap --dry-run` and `mise bootstrap`.

The files are copied, not linked (`mode = "copy"`): Windows can refuse links without Developer Mode or elevation, and a copy cannot dangle. Re-apply to refresh. A copied directory is additive, so a file removed from this repository stays on the machine until you delete it.

If the hook cannot run (for example `mise dot apply --no-hooks`), run the `install-profile.ps1` line above by hand once, from `%USERPROFILE%\.config\mise\conf.d\powershell`.

## Check

```powershell
mise dot status
pwsh -NoLogo -Command 'Get-Command ghnew; $PROFILE'
powershell -NoProfile -File .\install-profile.ps1 -WhatIf   # "Up to date" when nothing is left to do
```

## Remove

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-profile.ps1 -Remove
mise bootstrap unapply powershell --dry-run
mise bootstrap unapply powershell
```

The first command takes the block out of the profile. The others remove the copied files. Backups in `~/.config/powershell/backup/` and your own `host.ps1` and `local.ps1` stay.
