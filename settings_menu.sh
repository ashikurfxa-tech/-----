#!/usr/bin/env bash
settings_menu() {
    while true; do
        printf '\n%s\n' "$(c "1;$(get ACCENT 36)" "── SETTINGS ──")"
        echo "1) Name          [$(get NAME)]"
        echo "2) Role          [$(get ROLE)]"
        echo "3) Facebook      [$(get FACEBOOK)]"
        echo "4) GitHub        [$(get GITHUB)]"
        echo "5) Telegram      [$(get TELEGRAM)]"
        echo "6) Project title [$(get PROJECT)]"
        echo "7) Show banner on start [$(get SHOW_BANNER 1)]"
        echo "0) Back"
        ask "Choose:"
        case "$REPLY" in
            1) ask "Name:"; set_key NAME "$REPLY" && ok Saved ;;
            2) ask "Role:"; set_key ROLE "$REPLY" && ok Saved ;;
            3) ask "Facebook URL:"; set_key FACEBOOK "$REPLY" && ok Saved ;;
            4) ask "GitHub URL:"; set_key GITHUB "$REPLY" && ok Saved ;;
            5) ask "Telegram handle:"; set_key TELEGRAM "$REPLY" && ok Saved ;;
            6) ask "Project title:"; set_key PROJECT "$REPLY" && ok Saved ;;
            7) local v=1; [ "$(get SHOW_BANNER 1)" = 1 ] && v=0
               set_key SHOW_BANNER "$v" && ok "SHOW_BANNER=$v" ;;
            0) return 0 ;;
            *) err "Invalid option" ;;
        esac
    done
}
