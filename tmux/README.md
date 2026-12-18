# tmux

Installs tmux with apt and deploys a small `~/.config/tmux/tmux.conf`.

The config turns on the mouse, 256 colours with true colour where the terminal supports it, OSC 52 clipboard support (`set-clipboard on`, plus passthrough so the `clip` function of the `bash` component works inside tmux), a short escape time, a long history, windows and panes numbered from 1, and `prefix r` to reload. It ends with `source-file -q` for `~/.config/tmux/host.conf` and `~/.config/tmux/local.conf`; neither file is written by this component.

## Platform and prerequisites

Linux only. Needs Debian or Ubuntu with `apt-get` and sudo, and tmux 3.2 or newer.

Why apt: tmux is a C program with no maintained prebuilt binary for every CPU, and mise does not offer one. Why `~/.config/tmux/tmux.conf`: tmux 3.2 and newer read it, and it keeps `$HOME` tidy. On an older tmux, copy the file to `~/.tmux.conf` and change the `source-file` lines.

## Install by hand

```sh
sudo apt-get install tmux
mkdir -p ~/.config/tmux && cp tmux.conf ~/.config/tmux/tmux.conf
```

## Install with mise

Copy this folder to `~/.config/mise/conf.d/tmux/`, add `tmux` to `env` in `~/.config/mise/miserc.local.toml`, then `mise bootstrap --dry-run` and `mise bootstrap`. The package step may ask for sudo; run `mise bootstrap packages apply` first if you want to watch it.

The config file is linked, so editing it in the mise folder takes effect on the next reload (`prefix r`).

## Check

```sh
mise dot status
mise bootstrap status --missing
tmux -V
tmux -f ~/.config/tmux/tmux.conf -L check start-server \; show -g mouse \; kill-server
```

## Remove

```sh
mise bootstrap unapply tmux --dry-run
mise bootstrap unapply tmux
sudo apt-get remove tmux    # mise does not remove packages
```
