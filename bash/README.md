# bash

Sets up bash on Linux without replacing your own files. It adds two marked blocks and a small loader.

- `~/.profile` gets a block that sources `~/.config/shell/path.sh`. That file puts the user bin directories in front of `PATH`, once each, if they exist and are not already there: `~/.local/bin`, `~/bin`, `~/.bun/bin`, `~/.cargo/bin`, `~/go/bin` and the system `sbin` directories. It also appends mise's shims folder last, so scripts and services find mise tools. It prints nothing. The loader sources it again first, because Ubuntu's `~/.profile` reads `~/.bashrc` before it sets up its own `PATH`, and a login shell would otherwise not find tools in `~/.local/bin`.
- `~/.bashrc` gets a block that sources `~/.config/shell/loader.bash`.
- `~/.config/shell/` gets the loader and its files (below).

It never creates `~/.bash_profile` or `~/.bash_login`, which would stop bash reading `~/.profile`. It does not turn on mise's own bash setup; `mise activate bash` is called from the loader.

## Loader order

Interactive shells only. The loader sources, in this order, skipping any file that is missing:

1. `~/.config/shell/path.sh`, then `~/.config/shell/common/*.bash`: `aliases.bash` (`ll`, `la`, `l`), `functions.bash` (`ghnew`, `clip`, `dict-find`), `tools.bash`
2. `~/.config/shell/os/linux.bash`
3. `~/.config/shell/host.bash`: for one machine; this component never writes it
4. `~/.config/shell/local.bash`: yours; never written or tracked

`tools.bash` sets up `cargo`, `mise`, `fzf`, `starship` and `zoxide`, each only when the command exists.

Functions: `ghnew [name]` creates a private GitHub repository from the current directory (needs `git` and `gh`). `clip [file]` copies a file or standard input to the local clipboard with OSC 52, which works over SSH and inside tmux. `dict-find [prefix]` picks a dictionary word with `fzf`.

## Platform and prerequisites

Linux with GNU coreutils. Optional: `mise`, `fzf`, `starship`, `zoxide`, `gh`.

## Install by hand

```sh
mkdir -p ~/.config/shell
cp -r shell/. ~/.config/shell/
```

Then paste the two blocks from `mise.bash.toml` into `~/.profile` and `~/.bashrc`, between lines like `# >>> mise:load-dotfiles-path >>>` and `# <<< mise:load-dotfiles-path <<<`.

## Install with mise

Copy this folder to `~/.config/mise/conf.d/bash/`, add `bash` to `env` in `~/.config/mise/miserc.local.toml`, then `mise bootstrap --dry-run` and `mise bootstrap`.

The loader files are linked, not copied (`symlink-each`): editing a file in the mise folder changes the live shell with no re-apply, and the directory itself stays yours, so `host.bash` and `local.bash` can sit beside them. If the mise folder is moved or deleted, the links dangle and the shell simply starts without the loader.

## Check

```sh
mise dot status
bash -lic 'type ghnew clip dict-find; echo "$PATH"'
```

## Remove

```sh
mise bootstrap unapply bash --dry-run
mise bootstrap unapply bash
```

This removes the two blocks (markers included) and the links. Keep the module's files until it has finished. Your own `host.bash` and `local.bash` stay.
