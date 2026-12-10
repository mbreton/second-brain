#!/bin/bash
# State of the computer for setting up the second brain. Read only: writes nothing,
# opens no application, prints no secret.
#
#   diagnose.sh [--root <second brain folder>]
#
# With --root: state of each compartment (Obsidian vault, MCP Connector plugin).

set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_macos

root=""
if [[ "${1:-}" == --root ]]; then
  root=$(abs_dir "${2:-}") || { fail "folder not found: ${2:-}"; exit 2; }
elif [[ $# -gt 0 ]]; then
  usage
fi

yes_no() { if "$@" >/dev/null 2>&1; then echo yes; else echo no; fi; }
list() { if [[ -n "$1" ]]; then paste -sd, - <<<"$1" | sed 's/,/, /g'; else echo none; fi; }

echo "== Computer"
echo "macOS: $(sw_vers -productVersion 2>/dev/null || echo '?')"
echo "language: $(defaults read -g AppleLanguages 2>/dev/null | sed -n 2p | tr -d ' ",')"
if xcode-select -p >/dev/null 2>&1; then
  echo "Apple developer tools: yes (git available)"
else
  echo "Apple developer tools: no (no git; do not call git, offer xcode-select --install)"
fi
brew=$(command -v brew 2>/dev/null || ls /opt/homebrew/bin/brew /usr/local/bin/brew 2>/dev/null | head -1)
echo "Homebrew: ${brew:-no}"

d=$(node_dir)
case $? in
  0) echo "Node.js: $d/node, version $(node_version "$d") (global)" ;;
  1) echo "Node.js: $d/node, version $(node_version "$d") (version manager: path may change, not seen by the Obsidian plugin)" ;;
  *) echo "Node.js: no" ;;
esac
if [[ -n "$d" ]]; then
  major=$(node_version "$d" | cut -d. -f1)
  if [[ ${major:-0} -ge 24 ]]; then echo "Node.js 24 or later: yes"; else echo "Node.js 24 or later: no"; fi
fi
echo "uv (uvx): $(command -v uvx 2>/dev/null || echo no)"

echo
echo "== Obsidian"
app=""
for a in /Applications/Obsidian.app "$HOME/Applications/Obsidian.app"; do [[ -d "$a" ]] && { app=$a; break; }; done
if [[ -n "$app" ]]; then
  echo "application: $app, version $(defaults read "$app/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo '?')"
  echo "running: $(yes_no pgrep -x Obsidian)"
else
  echo "application: not installed"
fi
vaults=""
if [[ -f "$SB_OBSIDIAN_CONFIG" ]]; then
  vaults=$(osascript -l JavaScript -e 'function run(a){
    var s=ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(a[0],$.NSUTF8StringEncoding,null));
    try { var v=JSON.parse(s).vaults||{}; } catch(e) { return ""; }
    return Object.keys(v).map(function(k){return v[k].path+(v[k].open?" (open)":"")}).join("\n");
  }' "$SB_OBSIDIAN_CONFIG" 2>/dev/null)
fi
if [[ -n "$vaults" ]]; then
  echo "vaults known to Obsidian:"
  sed 's/^/  /' <<<"$vaults"
else
  echo "vaults known to Obsidian: none"
fi

echo
echo "== Claude Desktop"
if [[ -d /Applications/Claude.app ]]; then echo "application: installed"; else echo "application: not found in /Applications"; fi
if [[ -f "$SB_DESKTOP_CONFIG" ]]; then
  if json valid "$SB_DESKTOP_CONFIG" 2>/dev/null; then
    servers=$(json lines "$SB_DESKTOP_CONFIG" mcpServers 2>/dev/null)
    echo "declared servers: $(list "$servers")"
    if grep -Fxq second-brain-fichiers <<<"$servers"; then
      echo "access to the second brain files: connected to $(json lines "$SB_DESKTOP_CONFIG" mcpServers second-brain-fichiers args | tail -1)"
    else
      echo "access to the second brain files: not connected"
    fi
  else
    echo "configuration: invalid JSON ($SB_DESKTOP_CONFIG)"
  fi
else
  echo "configuration: missing (no server declared)"
fi
echo "installed extensions: $(list "$(ls "$SB_EXTENSIONS" 2>/dev/null)")"

echo
echo "== Claude Code"
if command -v "$SB_CLAUDE" >/dev/null 2>&1; then
  echo "claude command: yes ($("$SB_CLAUDE" --version 2>/dev/null | head -1))"
else
  echo "claude command: no"
fi
echo "user servers: $(list "$(json lines "$SB_CODE_CONFIG" mcpServers 2>/dev/null)")"

if [[ -n "$root" ]]; then
  echo
  echo "== Second brain: $root"
  if [[ -f "$root/.brain/brain.md" ]]; then echo "configuration: yes"; else echo "configuration: no (no .brain/brain.md)"; fi
  compartments=()
  for c in "$root"/*/; do
    c=${c%/}
    [[ -d "$c" ]] && compartments+=("$c")
  done
  if [[ ${#compartments[@]} -eq 0 ]]; then
    echo "compartments: none"
  else
    # Vault paths with links resolved, to compare them with the compartments.
    real_vaults=$(sed 's/ (open)$//' <<<"$vaults" | while IFS= read -r v; do [[ -n "$v" ]] && abs_dir "$v"; done)
    for c in "${compartments[@]}"; do
      if grep -Fxq -- "$c" <<<"$real_vaults"; then
        echo "$(basename "$c"): vault added in Obsidian"
      else
        echo "$(basename "$c"): not yet added as a vault in Obsidian"
      fi
    done
    echo
    echo "== Obsidian plugin \"MCP Connector\" per compartment"
    "$SB_SCRIPTS/obsidian-connector.sh" check "${compartments[@]}"
  fi
fi
exit 0
