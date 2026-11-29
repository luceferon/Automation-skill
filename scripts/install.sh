#!/usr/bin/env bash
#
# Global AI Development Toolkit - installer (macOS / Linux / WSL)
#
# Copies the toolkit's agents, commands and skills into the Trae global config
# directory (~/.trae by default) so they are available in every workspace.
#
# Usage:
#   bash scripts/install.sh
#   TRAE_HOME="$HOME/.trae" bash scripts/install.sh
#   FORCE=1 bash scripts/install.sh          # overwrite existing files
#
set -euo pipefail

TRAE_HOME="${TRAE_HOME:-$HOME/.trae}"
FORCE="${FORCE:-0}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo
echo "Global AI Development Toolkit - installer"
echo "  Repo   : $REPO_ROOT"
echo "  Target : $TRAE_HOME"
echo

mkdir -p "$TRAE_HOME"

installed=0
skipped=0

for dir in agents commands skills; do
  src="$REPO_ROOT/$dir"
  dst="$TRAE_HOME/$dir"
  if [ ! -d "$src" ]; then
    echo "  ! missing source folder: $dir"
    continue
  fi
  mkdir -p "$dst"
  for entry in "$src"/*; do
    [ -e "$entry" ] || continue
    name="$(basename "$entry")"
    if [ -e "$dst/$name" ] && [ "$FORCE" != "1" ]; then
      echo "  skip  $dir/$name  (exists - set FORCE=1 to overwrite)"
      skipped=$((skipped + 1))
    else
      rm -rf "$dst/$name"
      cp -R "$entry" "$dst/$name"
      echo "  ok    $dir/$name"
      installed=$((installed + 1))
    fi
  done
done

echo
echo "Files installed: $installed   skipped: $skipped"

# --- MCP hint -----------------------------------------------------------------
echo
echo "MCP servers (optional):"
echo "  Merge the 'mcpServers' entries from:"
echo "    $REPO_ROOT/mcp/mcp.fragment.json"
echo "  into your Trae MCP config (Trae user data directory, e.g. ~/.config/Trae/User/mcp.json)."
echo "  Requires 'npx' (Node.js) and 'uvx' (uv / Python). See INSTALL.md."
echo
echo "Done. Restart Trae (or reload the window), then run:  /aidt"
echo
