# shellcheck shell=bash
# Generic helper functions.

# Create a private GitHub repository from the current directory and push it.
# Usage: ghnew [name]   (the name defaults to the directory name)
ghnew() {
    local name
    name="${1:-$(basename "$PWD")}"

    # Start a repository first if there is none.
    if [ ! -d ".git" ]; then
        git init
        git add .
        git commit -m "feat: initial commit"
    fi

    gh repo create "$name" --private --source . --remote origin --push
}

# Fuzzy-pick a word from the system dictionary, optionally pre-filtered.
# Usage: dict-find [prefix]
dict-find() {
    if [ -z "$1" ]; then
        fzf < /usr/share/dict/words
    else
        look -f "$1" /usr/share/dict/words | fzf --query="$1"
    fi
}

# Copy a file, or standard input, to the local clipboard with an OSC 52 escape
# sequence. It works over SSH, and inside tmux when tmux allows passthrough
# (see the tmux component).
# Usage: clip file   or   some-command | clip
clip() {
    local encoded

    if [ -n "$1" ] && [ -f "$1" ]; then
        encoded=$(base64 -w 0 "$1")
    else
        encoded=$(base64 -w 0)
    fi

    # Wrap the sequence for tmux when we are inside it.
    if [ -n "$TMUX" ]; then
        printf "\ePtmux;\e\e]52;c;%s\a\e\\" "$encoded"
    else
        printf "\e]52;c;%s\a" "$encoded"
    fi
}
