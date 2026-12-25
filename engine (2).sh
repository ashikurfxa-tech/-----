#!/usr/bin/env bash
# Shared helpers. Sourced by every other script; no "set -e"/"set -u" (interactive-safe).

: "${ROOT:?ROOT must be set before sourcing engine.sh}"
CONF_DIR="${CONF_DIR:-$HOME/.config/id-banner}"
SETTINGS="$CONF_DIR/settings.conf"
TOOLS_DIR="${TOOLS_DIR:-$HOME/.id-banner-tools}"
TOOLS_REG="$CONF_DIR/tools.conf"
BLOCK_START="# >>> ID-BANNER >>>"
BLOCK_END="# <<< ID-BANNER <<<"

c()   { printf '\033[%sm%s\033[0m' "$1" "$2"; }
ok()  { printf '%s %s\n' "$(c 32 '[OK]')" "$*"; }
err() { printf '%s %s\n' "$(c 31 '[X]')" "$*" >&2; }
ask() { printf '%s' "$(c "$(get ACCENT 36)" "$1 ")"; IFS= read -r REPLY; }
confirm() { ask "$1 [y/N]:"; case "$REPLY" in [yY]|[yY][eE][sS]) return 0 ;; esac; return 1; }

read_key() { # file key
    [ -r "$1" ] || return 1
    awk -v k="$2" 'index($0, k "=") == 1 { print substr($0, length(k) + 2); f=1 }
        END { exit !f }' "$1"
}
get() { read_key "$SETTINGS" "$1" || read_key "$ROOT/config/settings.conf" "$1" || printf '%s\n' "${2:-}"; }

init_config() {
    mkdir -p "$CONF_DIR" "$TOOLS_DIR" || return 1
    [ -f "$SETTINGS" ] || cp "$ROOT/config/settings.conf" "$SETTINGS"
    [ -f "$TOOLS_REG" ] || : > "$TOOLS_REG"
}

set_key() { # key value
    init_config || return 1
    local tmp; tmp="$(mktemp "$CONF_DIR/.settings.XXXXXX")" || return 1
    FXV="$2" awk -v k="$1" '
        index($0, k "=") == 1 { if (!f) print k "=" ENVIRON["FXV"]; f=1; next }
        { print }
        END { if (!f) print k "=" ENVIRON["FXV"] }' "$SETTINGS" > "$tmp" && cat "$tmp" > "$SETTINGS"
    local rc=$?; rm -f "$tmp"; return $rc
}

rc_remove_block() { # rcfile
    local file="$1" tmp
    [ -f "$file" ] || return 0
    grep -qxF "$BLOCK_START" "$file" || return 0
    if ! grep -qxF "$BLOCK_END" "$file"; then
        err "$file has a start marker but no end marker — fix it by hand."; return 1
    fi
    tmp="$(mktemp)" || return 1
    awk -v s="$BLOCK_START" -v e="$BLOCK_END" '
        $0==s{skip=1;next} $0==e && skip{skip=0;next} !skip{print}' "$file" > "$tmp" && cat "$tmp" > "$file"
    local r=$?; rm -f "$tmp"; return $r
}
