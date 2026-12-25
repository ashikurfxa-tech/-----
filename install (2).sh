#!/usr/bin/env bash
# Installs the banner + menu persistently into Termux (or any Bash shell). No root.
SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1
DEST="${ID_BANNER_INSTALL_DIR:-$HOME/.local/share/id-banner}"
FILES="main.sh install.sh uninstall.sh config/settings.conf
core/engine.sh core/banner.sh core/terminal.sh
modules/tool_manager.sh modules/settings_menu.sh
assets/hood_banner.ans"

ROOT="$SRC"; . "$SRC/core/engine.sh"
missing=0
for f in $FILES; do [ -f "$SRC/$f" ] || { echo "Missing file: $f" >&2; missing=1; }; done
[ "$missing" -eq 0 ] || { echo "Upload the missing files first." >&2; exit 1; }

if [ -e "$DEST" ] && [ ! -f "$DEST/.installed" ]; then
    err "$DEST exists and wasn't created by this installer. Nothing changed."
    exit 1
fi

[ -f "$HOME/.bashrc" ] && cp "$HOME/.bashrc" "$HOME/.bashrc.id-banner.bak"

mkdir -p "$DEST"
: > "$DEST/.installed"
for f in $FILES; do
    mkdir -p "$DEST/$(dirname "$f")"
    cp "$SRC/$f" "$DEST/$f"
done
chmod +x "$DEST/main.sh" "$DEST/install.sh" "$DEST/uninstall.sh"

ROOT="$DEST"; init_config

rc_remove_block "$HOME/.bashrc" || exit 1
{
    printf '%s\n' "$BLOCK_START"
    printf 'export ROOT=%q\n' "$DEST"
    printf '[ -r "$ROOT/core/terminal.sh" ] && . "$ROOT/core/terminal.sh"\n'
    printf '%s\n' "$BLOCK_END"
} >> "$HOME/.bashrc"

ok "Installed to $DEST"
echo "A backup of your old .bashrc was saved as ~/.bashrc.id-banner.bak"
echo "Restart Termux (or run: exec bash) to see your banner."
echo "Edit $DEST/config/settings.conf, or use the Settings menu, to put in your own name and links."
