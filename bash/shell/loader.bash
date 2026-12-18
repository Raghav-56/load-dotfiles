# shellcheck shell=bash
# Interactive bash loader, sourced from ~/.bashrc.
#
# Order: path.sh, common/*.bash, os/<os>.bash, host.bash, local.bash.
# host.bash belongs to one machine and is written by whatever sets that machine up.
# local.bash is yours and is never touched. Missing files are skipped.

case $- in
    *i*) ;;
    *) return 0 ;;
esac

_shell_dir="$HOME/.config/shell"

# Make sure PATH is right before any tool is looked up (see path.sh).
if [ -r "$_shell_dir/path.sh" ]; then
    # shellcheck source=/dev/null
    . "$_shell_dir/path.sh"
fi

case "$(uname -s)" in
    Linux) _shell_os=linux ;;
    Darwin) _shell_os=macos ;;
    *) _shell_os=other ;;
esac

for _shell_file in \
    "$_shell_dir"/common/*.bash \
    "$_shell_dir/os/$_shell_os.bash" \
    "$_shell_dir/host.bash" \
    "$_shell_dir/local.bash"
do
    # shellcheck source=/dev/null
    [ -r "$_shell_file" ] && . "$_shell_file"
done

unset _shell_dir _shell_os _shell_file
