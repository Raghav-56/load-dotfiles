# load-dotfiles

Small, separate setup components for a shell, a prompt, fonts, tmux and git. Each lives in its own folder with its own README, and each works on its own. Nothing here is specific to one person or one machine.

| Component | Platforms | What it sets up |
|---|---|---|
| [`bash`](bash/) | Linux | PATH in `~/.profile`, and a loader for `~/.bashrc` with aliases, `ghnew`, `clip`, `dict-find` and tool setup |
| [`powershell`](powershell/) | Windows (PowerShell 7) | The same idea for PowerShell: a loader, eza aliases, `ghnew`, tool setup, one guarded line in `$PROFILE` |
| [`starship`](starship/) | Linux, macOS, Windows | The `starship` prompt and one `starship.toml` for every shell |
| [`fonts`](fonts/) | Linux, Windows | Per-user 0xProto Nerd Font |
| [`tmux`](tmux/) | Linux | tmux and a small `tmux.conf` |
| [`git`](git/) | Linux, macOS, Windows | A few shared global git defaults |

## Use one component alone

Every component is a [mise](https://mise.jdx.dev) module (mise 2026.12.10 or newer). To try `starship` by itself:

```sh
mkdir -p ~/.config/mise/conf.d
cp -r starship ~/.config/mise/conf.d/starship
echo 'env = ["starship"]' >> ~/.config/mise/miserc.local.toml
mise bootstrap --dry-run   # preview
mise bootstrap             # apply
```

Add more names to `env` for more components. If `miserc.local.toml` already has an `env` line, extend that list. Each component's README also shows how to install it by hand, check it and remove it.

## Rules every component follows

- One folder, one `mise.<name>.toml`, one README. No other mise file.
- One owner per file, marked block or setting. No two components touch the same one.
- No names, paths, logins or tokens that belong to one person or machine. Per-machine settings go in files the loaders look for but this repo never writes: `host.*` and `local.*`.

## With a controller

A controller such as fleet can copy chosen component folders to each machine at a pinned commit and run mise there.

## Checks

`.github/workflows/check.yml` runs shellcheck, parses every TOML file, and runs `mise bootstrap --dry-run` for each component in a temporary home on Linux, and on Windows for the components that support it.

## Licence

[MIT](LICENSE).
