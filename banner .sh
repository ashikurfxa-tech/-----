#!/usr/bin/env bash
# Prints the ASCII portrait + identity block. Requires engine.sh.

show_banner() {
    [ -r "$ROOT/assets/hood_banner.ans" ] && cat "$ROOT/assets/hood_banner.ans"
    local accent; accent="$(get ACCENT 36)"
    printf '\n%s\n' "$(c "1;$accent" "⚡ $(get PROJECT 'ID BANNER // SYSTEM ONLINE')")"
    c "$accent" "════════════════════════════════════════════════════"; echo
    printf '%-10s: %s\n' "Name"     "$(get NAME 'Your Name')"
    printf '%-10s: %s\n' "Role"     "$(get ROLE 'Developer')"
    printf '%-10s: %s\n' "Facebook" "$(get FACEBOOK '-')"
    printf '%-10s: %s\n' "GitHub"   "$(get GITHUB '-')"
    printf '%-10s: %s\n' "Telegram" "$(get TELEGRAM '-')"
    printf '%-10s: %s\n' "User"     "$(id -un 2>/dev/null)"
    printf '%-10s: %s\n' "Date"     "$(date '+%a, %d %b %Y | %I:%M %p')"
    c "$accent" "════════════════════════════════════════════════════"; echo
    printf 'Type %s to open the menu.\n\n' "$(c "1;$accent" menu)"
}
