# git

Sets a few shared global git defaults with mise's `[bootstrap.settings.git]`. It never sets `user.name`, `user.email`, a credential helper, includes or `safe.directory`.

| Key | Value | Why |
|---|---|---|
| `init.defaultBranch` | `main` | New repositories start on `main` |
| `pull.ff` | `only` | A pull never makes a surprise merge or rebase; it stops and says so |
| `push.autoSetupRemote` | `true` | The first `git push` of a new branch just works |
| `fetch.prune` | `true` | Deleted remote branches disappear locally |

## `core.autocrlf`

Deliberately not set. The right value depends on the OS (`true` on Windows, `input` or unset on Linux and macOS), and mise cannot vary a git setting by OS inside one file. Doing it would need extra platform-named mise files in this folder, which loads them whether or not the component is selected. Git for Windows' installer already sets `core.autocrlf=true` in its system config, and a repository's `.gitattributes` decides line endings better than a global default.

## Platforms and prerequisites

Linux, macOS and Windows. Needs `git` on `PATH`; without it mise skips the section and says so.

## Install by hand

```sh
git config --global init.defaultBranch main
git config --global pull.ff only
git config --global push.autoSetupRemote true
git config --global fetch.prune true
```

## Install with mise

Copy this folder to `~/.config/mise/conf.d/git/`, add `git` to `env` in `~/.config/mise/miserc.local.toml`, then `mise bootstrap --dry-run` and `mise bootstrap`. To apply only these settings: `mise bootstrap settings apply git`.

## Check

```sh
mise bootstrap settings status git
git config --global --get-regexp '^(init|pull|push|fetch)\.'
```

`mise bootstrap status` does not cover settings, so use the first command.

## Remove

mise does not unset git settings. Unset them yourself:

```sh
git config --global --unset init.defaultBranch
git config --global --unset pull.ff
git config --global --unset push.autoSetupRemote
git config --global --unset fetch.prune
```
