#!/bin/sh
set -eu

component_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
cd "$work_dir"

curl -fsSL -o 0xProto.zip \
    https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/0xProto.zip
sha256sum -c "$component_dir/0xProto.zip.sha256"
unzip -q 0xProto.zip '*.ttf'

font_dir="$HOME/.local/share/fonts/NerdFonts/0xProto"
mkdir -p "$font_dir"
for font in ./*.ttf; do
    target="$font_dir/${font#./}"
    if ! cmp -s "$font" "$target"; then
        install -m 0644 "$font" "$target"
    fi
done

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$font_dir"
fi
