#!/usr/bin/env bash
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
export HOME="$TMP/home"; mkdir -p "$HOME"
PASS=0 FAIL=0
check() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then PASS=$((PASS+1)); echo "PASS $d"; else FAIL=$((FAIL+1)); echo "FAIL $d"; fi; }
for f in "$ROOT"/*.sh "$ROOT"/{core,modules,tests}/*.sh; do check "syntax ${f#"$ROOT"/}" bash -n "$f"; done
check "banner runs" bash -c 'ROOT="$1" . "$1/core/engine.sh"; init_config; . "$1/core/banner.sh"; show_banner | grep -q "SYSTEM ONLINE"' _ "$ROOT"
check "install" bash "$ROOT/install.sh"
check "rc has block" grep -q "ID-BANNER" "$HOME/.bashrc"
check "add tool (no clone)" bash -c 'printf "3\nmytool\n\necho hi\n0\n" | ROOT="$1" bash "$1/main.sh" tools' _ "$ROOT"
check "tools registry exists" test -f "$HOME/.config/id-banner/tools.conf"
check "uninstall" bash -c 'echo y | bash "$1/uninstall.sh"' _ "$ROOT"
check "rc cleaned" bash -c '! grep -q "ID-BANNER" "$2"' _ "$ROOT" "$HOME/.bashrc"
echo "Passed: $PASS Failed: $FAIL"
[ "$FAIL" -eq 0 ]
