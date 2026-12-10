# shellcheck shell=bash
# Shared functions for the second brain setup scripts (macOS). Sourced by the other
# scripts: do not run on its own.
#
# Common exit codes: 0 success, 1 error, 2 usage or unsupported system,
# 3 missing prerequisite (the message says what to do).
#
# Paths can be overridden with environment variables (tests): SB_DESKTOP_CONFIG,
# SB_CODE_CONFIG, SB_EXTENSIONS, SB_OBSIDIAN_CONFIG, SB_DOWNLOADS, SB_NODE_DIRS, SB_CLAUDE;
# SB_NO_APPS=1 never quits or opens an application.

SB_SCRIPTS=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SB_DESKTOP_CONFIG=${SB_DESKTOP_CONFIG:-"$HOME/Library/Application Support/Claude/claude_desktop_config.json"}
SB_CODE_CONFIG=${SB_CODE_CONFIG:-"$HOME/.claude.json"}
SB_EXTENSIONS=${SB_EXTENSIONS:-"$HOME/Library/Application Support/Claude/Claude Extensions"}
SB_OBSIDIAN_CONFIG=${SB_OBSIDIAN_CONFIG:-"$HOME/Library/Application Support/obsidian/obsidian.json"}
SB_DOWNLOADS=${SB_DOWNLOADS:-"$HOME/Downloads"}
SB_NODE_DIRS=${SB_NODE_DIRS:-"/opt/homebrew/bin /usr/local/bin"}
SB_CLAUDE=${SB_CLAUDE:-claude}

# Obsidian plugin "MCP Connector" (istefox) and its tools marked read-only.
SB_OBSIDIAN_PLUGIN=mcp-tools-istefox
SB_READ_TOOLS=(get_server_info get_active_file list_vault_files list_vault_folders get_vault_tree
  get_vault_file get_vault_files get_vault_file_partial get_file_info list_attachments search_vault
  search_vault_simple search_vault_smart search_files_by_name list_obsidian_commands
  execute_dataview_query find_broken_links find_orphaned_notes get_backlinks get_outgoing_links
  get_files_by_tag list_tags list_property_values get_note_outline get_note_property
  get_note_properties get_workspace_state list_tasks get_recent_files get_vault_overview
  list_bookmarks get_canvas tool_catalog)

fail() { echo "ERROR: $*" >&2; }

require_macos() {
  if [[ "$(uname -s)" != Darwin ]]; then
    fail "this script only runs on macOS. Follow the step-by-step guide instead."
    exit 2
  fi
}

# Print the usage block: the header comment lines of the calling script, up to the first blank line.
usage() {
  awk 'NR == 1 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "$0" >&2
  exit 2
}

json() { osascript -l JavaScript "$SB_SCRIPTS/json.js" "$@"; }

# JSON (and JavaScript) string literal.
json_string() {
  local s=${1//\\/\\\\}
  s=${s//\"/\\\"}
  printf '"%s"' "$s"
}

# JSON array of strings.
json_array() {
  local out="" e
  for e in "$@"; do out+="${out:+,}$(json_string "$e")"; done
  printf '[%s]' "$out"
}

# Dated copy next to the file; prints the path of the copy.
backup() {
  local copy
  copy="$1.backup-$(date +%Y%m%d-%H%M%S)"
  cp -p "$1" "$copy" || { fail "cannot back up $1"; exit 1; }
  echo "$copy"
}

# Absolute path of an existing folder (links resolved), or nothing.
abs_dir() { (cd "$1" 2>/dev/null && pwd -P); }

url_encode() { osascript -l JavaScript -e 'function run(a){return encodeURIComponent(a[0])}' "$1"; }

# Vault name as the Obsidian plugin writes it in the extension name: "Beta Équipe" -> "beta-equipe".
slug() {
  printf '%s' "$1" | iconv -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null | tr '[:upper:]' '[:lower:]' |
    sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
}

# Folder holding node and npx: a "global" Node first, otherwise the one on the PATH.
# Prints the folder; returns 1 if that Node is not global, 3 if there is none.
node_dir() {
  local d n
  for d in $SB_NODE_DIRS; do
    if [[ -x "$d/node" && -x "$d/npx" ]]; then echo "$d"; return 0; fi
  done
  n=$(command -v npx 2>/dev/null) || return 3
  dirname "$n"
  return 1
}

node_version() { "$1/node" -v 2>/dev/null | sed 's/^v//'; }

# --- Claude Code servers (user scope, ~/.claude.json) ---------------------------------------

require_claude() {
  command -v "$SB_CLAUDE" >/dev/null 2>&1 || { fail "the claude command (Claude Code) is not available."; exit 3; }
}

server_declared() { json get "$SB_CODE_CONFIG" mcpServers "$1" >/dev/null 2>&1; }

# Server names must be short and stable: lowercase letters, digits, dashes.
check_server_name() {
  [[ "$1" =~ ^[a-z][a-z0-9-]{1,40}$ ]] || { fail "invalid server name \"$1\": use lowercase letters, digits and dashes, e.g. notion-perso."; exit 2; }
}

remove_server() {
  local name=$1
  require_claude
  server_declared "$name" || { echo "Nothing to remove: $name is not declared."; exit 0; }
  "$SB_CLAUDE" mcp remove --scope user "$name" >/dev/null || { fail "claude mcp remove failed."; exit 1; }
  echo "Removed: $name."
  exit 0
}

# --- Obsidian ----------------------------------------------------------------------------

quit_obsidian() {
  [[ -n "${SB_NO_APPS:-}" ]] && return 0
  pgrep -x Obsidian >/dev/null 2>&1 || return 0
  echo "Quitting Obsidian…"
  osascript -e 'tell application "Obsidian" to quit' >/dev/null 2>&1
  local i
  for i in $(seq 1 40); do
    pgrep -x Obsidian >/dev/null 2>&1 || return 0
    sleep 0.5
  done
  fail "Obsidian did not quit (a window may be waiting for an answer). Quit it (Cmd+Q), then run this script again."
  exit 1
}

open_vault() {
  [[ -n "${SB_NO_APPS:-}" ]] && return 0
  open "obsidian://open?vault=$(url_encode "$(basename "$1")")"
}

# Folder of a vault's Claude Desktop extension, if installed.
vault_extension() {
  local s d
  s=$(slug "$(basename "$1")")
  for d in "$SB_EXTENSIONS"/*obsidian-mcp-connector-"$s"; do
    [[ -d "$d" ]] && { echo "$d"; return 0; }
  done
  return 1
}
