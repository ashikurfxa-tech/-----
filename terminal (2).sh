#!/usr/bin/env bash
# Source this from .bashrc (ROOT set first). Interactive shells only.
case $- in *i*) ;; *) return 0 2>/dev/null || exit 0 ;; esac
[ -n "${ROOT:-}" ] && [ -r "$ROOT/core/engine.sh" ] || return 0
. "$ROOT/core/engine.sh"
. "$ROOT/core/banner.sh"
. "$ROOT/modules/tool_manager.sh"
. "$ROOT/modules/settings_menu.sh"
init_config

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

if [ "$(get SHOW_BANNER 1)" = "1" ] && [ -z "${ID_BANNER_SHOWN:-}" ]; then
    show_banner
    ID_BANNER_SHOWN=1
fi
