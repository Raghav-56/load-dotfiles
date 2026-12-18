# shellcheck shell=sh
# PATH setup, sourced from ~/.profile and again from the interactive loader.
# Ubuntu's ~/.profile reads ~/.bashrc before it sets up its own PATH, so a login
# shell would otherwise reach the loader without ~/.local/bin on PATH.
# Source this file; do not run it as a command. It is safe to source repeatedly.

# Each existing directory is put in front of PATH if it is not already there;
# the last one added has the highest priority.
for _ld_dir in /sbin /usr/sbin /usr/local/sbin \
    "$HOME/go/bin" "$HOME/.cargo/bin" "$HOME/.bun/bin" "$HOME/bin" "$HOME/.local/bin"
do
    [ -d "$_ld_dir" ] || continue
    case ":${PATH-}:" in
        *:"$_ld_dir":*) ;;
        *) PATH="$_ld_dir${PATH:+:$PATH}" ;;
    esac
done
# mise's shims go last: scripts, services and other non-interactive shells then
# find mise tools, while an interactive shell's `mise activate` still puts the
# real install folders first.
_ld_dir="${MISE_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/mise}/shims"
if [ -d "$_ld_dir" ]; then
    case ":${PATH-}:" in
        *:"$_ld_dir":*) ;;
        *) PATH="${PATH:+$PATH:}$_ld_dir" ;;
    esac
fi
export PATH
unset _ld_dir
