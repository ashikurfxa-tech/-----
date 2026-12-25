#!/usr/bin/env bash
SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1
DEST="${ID_BANNER_INSTALL_DIR:-$HOME/.local/share/id-banner}"
ROOT="$SRC"; . "$SRC/core/engine.sh"
confirm "Uninstall the ID banner / menu?" || { echo Cancelled; exit 0; }
rc_remove_block "$HOME/.bashrc" || exit 1
[ -f "$DEST/.installed" ] && rm -rf -- "$DEST"
ok "Uninstalled. Your settings/tools stay in $HOME/.config/id-banner and $HOME/.id-banner-tools unless you remove them too."
