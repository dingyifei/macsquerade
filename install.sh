#!/usr/bin/env bash
#
# install.sh — put `macsquerade` on your PATH, and (optionally) wire it up as a
# SwiftBar menu-bar plugin.
#
#   ./install.sh              symlink `macsquerade` into a bin dir on your PATH
#   ./install.sh --swiftbar   also install the SwiftBar menu-bar plugin
#   ./install.sh --help       this help
#
# Idempotent: safe to re-run. Uninstall with ./uninstall.sh.

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)"
SRC="$SCRIPT_DIR/macsquerade"

C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'
C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'; C_BLUE=$'\033[34m'
info() { printf '%s\n' "${C_BLUE}==>${C_RESET} $*"; }
ok()   { printf '%s\n' "${C_GREEN}✓${C_RESET} $*"; }
warn() { printf '%s\n' "${C_YELLOW}!${C_RESET} $*" >&2; }
die()  { printf '%s\n' "✗ $*" >&2; exit 1; }

usage() {
  cat <<EOF
${C_BOLD}install.sh${C_RESET} — install macsquerade

  ./install.sh              symlink 'macsquerade' onto your PATH
  ./install.sh --swiftbar   also install the SwiftBar menu-bar plugin
  ./install.sh --help       show this help
EOF
}

WANT_SWIFTBAR=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --swiftbar) WANT_SWIFTBAR=1 ;;
    -h|--help)  usage; exit 0 ;;
    *)          die "Unknown option: $1 (see --help)" ;;
  esac
  shift
done

[[ "$(uname -s)" == "Darwin" ]] || die "macsquerade only supports macOS."
[[ -f "$SRC" ]] || die "Cannot find the macsquerade script at $SRC"
chmod +x "$SRC" 2>/dev/null || true

# ---------------------------------------------------------------------------
# 1. Put macsquerade on PATH
# ---------------------------------------------------------------------------
# Prefer ~/.local/bin if it's already on PATH (no sudo); otherwise fall back to
# /usr/local/bin (a conventional spot that usually needs sudo to write).
case ":$PATH:" in
  *":$HOME/.local/bin:"*) BINDIR="$HOME/.local/bin" ;;
  *)                      BINDIR="/usr/local/bin" ;;
esac
DEST="$BINDIR/macsquerade"

info "Installing command to ${C_BOLD}$DEST${C_RESET}"
if mkdir -p "$BINDIR" 2>/dev/null && ln -sfn "$SRC" "$DEST" 2>/dev/null; then
  :
else
  warn "Writing to $BINDIR needs elevated permissions — using sudo."
  sudo mkdir -p "$BINDIR"
  sudo ln -sfn "$SRC" "$DEST"
fi
ok "Linked $DEST -> $SRC"

case ":$PATH:" in
  *":$BINDIR:"*) ;;
  *) warn "$BINDIR is not on your PATH. Add this to your shell profile:"
     warn "    export PATH=\"$BINDIR:\$PATH\"" ;;
esac

# ---------------------------------------------------------------------------
# 2. Optional: SwiftBar menu-bar plugin
# ---------------------------------------------------------------------------
if (( WANT_SWIFTBAR )); then
  PLUGDIR="$HOME/Library/Application Support/SwiftBar/Plugins"
  PLUGIN="$PLUGDIR/macsquerade.1m.sh"   # 1m = SwiftBar refresh interval

  info "Installing SwiftBar plugin to ${C_BOLD}$PLUGIN${C_RESET}"
  mkdir -p "$PLUGDIR"
  # Point SwiftBar at this plugin folder (harmless if already set).
  defaults write com.ameba.SwiftBar PluginDirectory "$PLUGDIR" 2>/dev/null || true
  ln -sfn "$SRC" "$PLUGIN"
  ok "Linked $PLUGIN -> $SRC"

  if ! command -v swiftbar >/dev/null 2>&1 && [[ ! -d "/Applications/SwiftBar.app" ]]; then
    warn "SwiftBar doesn't appear to be installed. Install it with:"
    warn "    brew install --cask swiftbar"
  fi
  info "If SwiftBar is running, reload it (menu-bar icon → Refresh All) to pick up the plugin."
fi

echo
ok "Done. Try: ${C_BOLD}macsquerade --help${C_RESET}"
