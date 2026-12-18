# shellcheck shell=bash
# Tool setup. Every tool is optional: nothing happens if it is not installed.

# Rust, when rustup installed it.
if [ -r "$HOME/.cargo/env" ]; then
    # shellcheck source=/dev/null
    . "$HOME/.cargo/env"
fi

# mise first, so the tools it manages are on PATH for the lines below.
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate bash)"
fi

# fzf key bindings (Ctrl-R, Ctrl-T, Alt-C): built in since fzf 0.48,
# an example file on older Debian and Ubuntu packages.
if command -v fzf >/dev/null 2>&1; then
    if _fzf_init="$(fzf --bash 2>/dev/null)" && [ -n "$_fzf_init" ]; then
        eval "$_fzf_init"
    elif [ -r /usr/share/doc/fzf/examples/key-bindings.bash ]; then
        # shellcheck source=/dev/null
        . /usr/share/doc/fzf/examples/key-bindings.bash
    fi
    unset _fzf_init
fi

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi
