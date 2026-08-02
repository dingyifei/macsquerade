#!/usr/bin/env bash
#
# uninstall.sh — remove the macsquerade PATH symlink and SwiftBar plugin.
#
#   ./uninstall.sh            remove symlinks (leaves cached-MAC state intact)
#   ./uninstall.sh --purge    also delete the state dir (cached original MACs)
#   ./uninstall.sh --help     this help

set -euo pipefail

C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'
C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_BLUE=$'\033[34m'
info() { printf '%s\n' "${C_BLUE}==>${C_RESET} $*"; }
ok()   { printf '%s\n' "${C_GREEN}✓${C_RESET} $*"; }
warn() { printf '%s\n' "${C_YELLOW}!${C_RESET} $*" >&2; }
die()  { printf '%s\n' "✗ $*" >&2; exit 1; }

usage() {
  cat <<EOF
${C_BOLD}uninstall.sh${C_RESET} — remove macsquerade

  ./uninstall.sh            remove the PATH symlink + SwiftBar plugin
  ./uninstall.sh --purge    also delete cached-MAC state
  ./uninstall.sh --help     show this help
EOF
}

PURGE=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --purge)   PURGE=1 ;;
    -h|--help) usage; exit 0 ;;
    *)         die "Unknown option: $1 (see --help)" ;;
  esac
  shift
done

# Remove a symlink if (and only if) it points into a macsquerade install.
remove_link() {
  local path="$1"
  if [[ -L "$path" ]]; then
    local target; target="$(readlink "$path" || true)"
    case "$target" in
      *macsquerade*)
        if rm -f "$path" 2>/dev/null; then ok "Removed $path"
        else warn "Needs sudo to remove $path"; sudo rm -f "$path" && ok "Removed $path"; fi ;;
      *) warn "$path exists but doesn't point at macsquerade ($target) — leaving it." ;;
    esac
  fi
}

# PATH symlinks (both candidate bin dirs install.sh may have used).
for bindir in "$HOME/.local/bin" "/usr/local/bin"; do
  remove_link "$bindir/macsquerade"
done

# SwiftBar plugin.
remove_link "$HOME/Library/Application Support/SwiftBar/Plugins/macsquerade.1m.sh"

# State dir.
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/macsquerade"
if (( PURGE )); then
  if [[ -d "$STATE_DIR" ]]; then rm -rf "$STATE_DIR" && ok "Removed state dir $STATE_DIR"; fi
else
  [[ -d "$STATE_DIR" ]] && info "Left cached-MAC state at $STATE_DIR (use --purge to remove)."
fi

echo
ok "Uninstalled. (SwiftBar may need a reload to drop the menu item.)"
