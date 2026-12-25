#!/usr/bin/env bash
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1
# shellcheck source=/dev/null
. "$ROOT/core/engine.sh"
. "$ROOT/core/banner.sh"
. "$ROOT/modules/tool_manager.sh"
. "$ROOT/modules/settings_menu.sh"
init_config || { err "Cannot create $CONF_DIR"; exit 1; }

menu() {
    while true; do
        printf '\n%s\n' "$(c "1;$(get ACCENT 36)" "FXA ID MENU")"
        echo "1) Show banner again"
        echo "2) Tool manager"
        echo "3) Settings"
        echo "0) Exit"
        ask "Choose:"
        case "$REPLY" in
            1) show_banner ;;
            2) tool_menu ;;
            3) settings_menu ;;
            0) return 0 ;;
            *) err "Invalid option" ;;
        esac
    done
}

case "${1:-menu}" in
    menu) show_banner; menu ;;
    banner) show_banner ;;
    tools) tool_menu ;;
    settings) settings_menu ;;
    *) echo "Usage: main.sh [menu|banner|tools|settings]"; exit 2 ;;
esac
