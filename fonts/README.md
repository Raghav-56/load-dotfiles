# fonts

Installs 0xProto Nerd Font, including the Mono and Propo variants, for the current user. Both installers verify `0xProto.zip` against the SHA-256 recorded in this folder before extracting it. The hash comes from the [Nerd Fonts v3.4.0 release checksums](https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/SHA-256.txt).

## Platforms and prerequisites

Linux needs `curl`, `unzip` and `sha256sum`. The installer copies the TTFs to `~/.local/share/fonts/NerdFonts/0xProto` and refreshes that directory's font cache if `fc-cache` is available.

Windows uses Windows PowerShell 5.1. The installer copies each TTF that is not already there to `%LOCALAPPDATA%\Microsoft\Windows\Fonts` (an installed file stays: Windows keeps fonts open, so it often cannot be replaced) and registers them under `HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts`. Sign out and back in if a running app cannot see the fonts.

## Install with mise

Copy this folder to `~/.config/mise/conf.d/fonts/`, add `fonts` to `env` in `~/.config/mise/miserc.local.toml`, then run `mise bootstrap --dry-run` and `mise bootstrap`. You can rerun the installer to repair missing files or registry entries.

## Install by hand

On Linux, run `sh install-fonts.sh`. On Windows, run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-fonts.ps1`.

## Check

On Linux, run `fc-list | grep -F 0xProto` if Fontconfig is installed. On Windows, look for 0xProto Nerd Font under Personalization → Fonts in Settings.

## Remove

Remove `fonts` from your mise `env` list. On Linux, delete `~/.local/share/fonts/NerdFonts/0xProto` and run `fc-cache -f` if available. On Windows, uninstall the 0xProto Nerd Font families from Personalization → Fonts in Settings.
