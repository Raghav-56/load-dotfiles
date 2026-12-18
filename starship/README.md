# starship

Installs the [starship](https://starship.rs) prompt and deploys one `starship.toml` to `~/.config/starship.toml`. Both bash and PowerShell read that file, so the prompt looks the same everywhere. The file keeps starship's defaults plus the laptop's own tweaks (longer scan and command timeouts, Scala module off), and is the place to customize later. The default git branch symbol needs a font with Powerline glyphs, which Windows Terminal's Cascadia fonts include.

The shells start starship themselves: the `bash` and `powershell` components call `starship init` when the command exists. This component only provides the binary and the config.

## Platforms and prerequisites

Linux, macOS and Windows. Needs mise and network access to download the release.

## Install by hand

Install starship [any way you like](https://starship.rs/guide/#%F0%9F%9A%80-installation), then:

```sh
mkdir -p ~/.config && cp starship.toml ~/.config/starship.toml
```

## Install with mise

Copy this folder to `~/.config/mise/conf.d/starship/`, add `starship` to `env` in `~/.config/mise/miserc.local.toml`, then `mise bootstrap --dry-run` and `mise bootstrap`.

The file is a copy, not a link: it is the same on every OS, starship never rewrites it, and it survives the mise folder being replaced. Edit `starship.toml` here and re-apply; changes made directly to the deployed file are overwritten.

## Check

```sh
mise dot status
mise ls starship
starship config command_timeout   # prints 500
starship prompt
```

## Remove

```sh
mise bootstrap unapply starship --dry-run
mise bootstrap unapply starship
mise uninstall starship
```

`unapply` removes the config file. `mise uninstall` removes the binary; mise does not remove tools itself.
