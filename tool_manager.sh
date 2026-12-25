#!/usr/bin/env bash
# Install, run and remove command-line tools from inside the menu.
# Registry format in tools.conf: name|command|path

tools_list() {
    local n n2 cmd path count=0
    [ -s "$TOOLS_REG" ] || { echo "No tools installed yet."; return 0; }
    while IFS='|' read -r n cmd path || [ -n "$n" ]; do
        [ -n "$n" ] || continue
        count=$((count + 1))
        printf '%d) %-20s %s\n' "$count" "$n" "$path"
    done < "$TOOLS_REG"
}

tool_by_number() { awk -F'|' -v n="$1" 'NF>=3{i++; if(i==n){print; exit}}' "$TOOLS_REG"; }

tool_add() {
    ask "Tool name:"; local name="$name"; name="$(printf '%s' "$REPLY" | tr -cd 'A-Za-z0-9 _.-')"
    [ -n "$name" ] || { err "Name required"; return 1; }
    if awk -F'|' -v n="$name" '$1==n{found=1} END{exit !found}' "$TOOLS_REG" 2>/dev/null; then
        err "A tool named '$name' is already registered"; return 1
    fi
    ask "Git URL to clone (leave empty to register an existing command instead):"
    local url="$REPLY" dest="" cmd=""
    if [ -n "$url" ]; then
        dest="$TOOLS_DIR/$name"
        [ -e "$dest" ] && { err "Folder already exists: $dest"; return 1; }
        git clone -- "$url" "$dest" || { err "Clone failed"; return 1; }
        ask "Command to run it (relative to that folder, e.g. 'bash run.sh' or 'python3 main.py'):"
        cmd="$REPLY"
    else
        ask "Shell command to run this tool:"
        cmd="$REPLY"
        dest="-"
    fi
    [ -n "$cmd" ] || { err "A command is required"; return 1; }
    printf '%s|%s|%s\n' "$name" "$cmd" "$dest" >> "$TOOLS_REG"
    ok "Registered '$name'"
}

tool_run() {
    tools_list
    ask "Tool number:"; case "$REPLY" in ''|*[!0-9]*) err "Invalid number"; return 1 ;; esac
    local row; row="$(tool_by_number "$REPLY")" || { err "Not found"; return 1; }
    IFS='|' read -r name cmd path <<< "$row"
    printf '%s\n' "$(c "1;33" "── running $name ──")"
    if [ "$path" != "-" ] && [ -d "$path" ]; then ( cd "$path" && eval "$cmd" )
    else eval "$cmd"; fi
}

tool_remove() {
    tools_list
    ask "Tool number to remove:"; case "$REPLY" in ''|*[!0-9]*) err "Invalid number"; return 1 ;; esac
    local row; row="$(tool_by_number "$REPLY")" || { err "Not found"; return 1; }
    IFS='|' read -r name cmd path <<< "$row"
    confirm "Remove '$name' from the menu?" || return 0
    local tmp; tmp="$(mktemp)"
    awk -F'|' -v n="$name" '$1!=n' "$TOOLS_REG" > "$tmp" && cat "$tmp" > "$TOOLS_REG"; rm -f "$tmp"
    if [ "$path" != "-" ] && [ -d "$path" ] && confirm "Also delete its folder ($path)?"; then
        rm -rf -- "$path"
    fi
    ok "Removed '$name'"
}

tool_menu() {
    while true; do
        printf '\n%s\n' "$(c "1;$(get ACCENT 36)" "── TOOL MANAGER ──")"
        echo "1) List tools"
        echo "2) Run a tool"
        echo "3) Add a tool (git clone or existing command)"
        echo "4) Remove a tool"
        echo "0) Back"
        ask "Choose:"
        case "$REPLY" in
            1) tools_list ;;
            2) tool_run ;;
            3) tool_add ;;
            4) tool_remove ;;
            0) return 0 ;;
            *) err "Invalid option" ;;
        esac
    done
}
