#!/bin/bash
# Gives every Claude Desktop conversation read and write access to the second brain folder,
# and to it alone. Declares the official file server (@modelcontextprotocol/server-filesystem,
# the one behind Anthropic's "Filesystem" extension) in claude_desktop_config.json. Backs the
# file up first and only touches its own entry: Claude Desktop keeps its preferences there too.
#
#   connect-files.sh <second brain root>
#   connect-files.sh --remove
#
# Claude Desktop must then be quit completely (Cmd+Q) and reopened.

set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_macos

NAME=second-brain-fichiers   # name already used by existing installations: keep it
PACKAGE=@modelcontextprotocol/server-filesystem

if [[ "${1:-}" == --remove ]]; then
  if [[ ! -f "$SB_DESKTOP_CONFIG" ]] || ! json get "$SB_DESKTOP_CONFIG" mcpServers "$NAME" >/dev/null 2>&1; then
    echo "Nothing to remove: file access is not connected."
    exit 0
  fi
  copy=$(backup "$SB_DESKTOP_CONFIG")
  json delete "$SB_DESKTOP_CONFIG" mcpServers "$NAME" || exit 1
  echo "File access removed. Backup: $copy"
  echo "To do: quit Claude completely (Cmd+Q) and reopen it."
  exit 0
fi

[[ $# -eq 1 ]] || usage
root=$(abs_dir "$1") || { fail "folder not found: $1"; exit 2; }
[[ -f "$root/.brain/brain.md" ]] || { fail "$root is not the root of a second brain (no .brain/brain.md)."; exit 2; }
[[ -d "$(dirname "$SB_DESKTOP_CONFIG")" ]] || { fail "Claude Desktop does not seem to be installed ($(dirname "$SB_DESKTOP_CONFIG") is missing)."; exit 3; }
if [[ -f "$SB_DESKTOP_CONFIG" ]] && ! json valid "$SB_DESKTOP_CONFIG"; then
  fail "the Claude Desktop configuration is not valid JSON: leaving it untouched."
  exit 1
fi

# Node.js: Claude Desktop does not see the terminal's PATH, hence absolute paths.
node=$(node_dir)
case $? in
  0) ;;
  1) echo "Warning: Node.js comes from a version manager ($node); if that path changes, access will stop. A \"global\" Node.js (brew install node) is safer." ;;
  *) fail "Node.js not found. Install it (brew install node), or use Claude Desktop's \"Filesystem\" extension."; exit 3 ;;
esac
major=$(node_version "$node" | cut -d. -f1)
if [[ ${major:-0} -lt 24 ]]; then
  fail "Node.js $(node_version "$node") is too old (24 or later). Update it, or use the \"Filesystem\" extension."
  exit 3
fi

# Server version: today's version on npm, pinned so nothing changes without us knowing.
version=${SB_FILESYSTEM_VERSION:-}
if [[ -z "$version" ]]; then
  version=$(PATH="$node:/usr/bin:/bin" "$node/npm" view "$PACKAGE" version 2>/dev/null | tail -1)
fi
if [[ -z "$version" ]]; then
  # Offline: keep the version already in place, if any.
  version=$(json lines "$SB_DESKTOP_CONFIG" mcpServers "$NAME" args 2>/dev/null | grep -o "^$PACKAGE@.*" | sed "s|^$PACKAGE@||")
fi
[[ -n "$version" ]] || { fail "cannot find the version of $PACKAGE (no access to npm?). Try again once online."; exit 1; }

entry="{\"command\": $(json_string "$node/npx"), \"args\": $(json_array -y "$PACKAGE@$version" "$root"), \"env\": {\"PATH\": $(json_string "$node:/usr/bin:/bin")}}"

if [[ -f "$SB_DESKTOP_CONFIG" ]] && json equals "$SB_DESKTOP_CONFIG" "$entry" mcpServers "$NAME"; then
  echo "Already connected: $root ($PACKAGE@$version). Nothing to do."
  exit 0
fi

copy=""
[[ -f "$SB_DESKTOP_CONFIG" ]] && copy=$(backup "$SB_DESKTOP_CONFIG")
json set "$SB_DESKTOP_CONFIG" "$entry" mcpServers "$NAME" || exit 1
if ! json valid "$SB_DESKTOP_CONFIG" || ! json equals "$SB_DESKTOP_CONFIG" "$entry" mcpServers "$NAME"; then
  fail "the check after writing failed."
  [[ -n "$copy" ]] && { cp -p "$copy" "$SB_DESKTOP_CONFIG"; echo "Original configuration restored." >&2; }
  exit 1
fi

echo "Connected: every conversation can read and write in $root, and only there."
echo "Server: $PACKAGE@$version, Node.js $node."
[[ -n "$copy" ]] && echo "Configuration backup: $copy"
echo "To do: quit Claude completely (Claude menu → Quit, or Cmd+Q), reopen it, then check in a new conversation."
