#!/bin/bash
# Obsidian plugin "MCP Connector" (istefox): read-only settings, copy to other vaults,
# install files for Claude Desktop. Each vault is given by its path.
#
#   obsidian-connector.sh check <vault>…
#       state of the plugin in each vault (read only, writes nothing)
#   obsidian-connector.sh read-only <vault>…
#       quits Obsidian, limits the plugin to its read tools and hides _brain, reopens the
#       vaults and checks the setting held (data.json is backed up first)
#   obsidian-connector.sh copy <model vault> <vault>…
#       quits Obsidian, copies the plugin installed in the model vault to the other vaults
#       (without data.json, which is specific to each vault), enables it, reopens them
#   obsidian-connector.sh find-mcpb <vault>
#       finds the .mcpb file made by the plugin's button and moves it to Downloads
#   obsidian-connector.sh make-mcpb <model vault> <vault>…
#       creates in Downloads the .mcpb file of each vault from the extension already
#       installed for the model vault
#   obsidian-connector.sh install <file.mcpb>
#       opens the file in Claude Desktop, which shows its "Install" button
#
# Downloads nothing, never prints the plugin's tokens.

set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_macos

plugin_dir() { echo "$1/.obsidian/plugins/$SB_OBSIDIAN_PLUGIN"; }

# Number of plugin starts recorded in its log.
starts() {
  local n
  n=$(grep -c 'Plugin loaded' "$(plugin_dir "$1")/diagnostic.log" 2>/dev/null)
  echo "${n:-0}"
}

vault_path() {
  local v
  v=$(abs_dir "$1") || { fail "vault not found: $1"; exit 2; }
  echo "$v"
}

# Allowed tools that are not read tools (one per line).
extra_tools() {
  local allowed
  allowed=$(json lines "$1" toolLoading profiles default allowed 2>/dev/null) || return 0
  grep -Fxv -f <(printf '%s\n' "${SB_READ_TOOLS[@]}") <<<"$allowed" | grep -v '^$'
}

read_only_in_place() {
  local data=$1 n
  n=$(json lines "$data" toolLoading profiles default allowed 2>/dev/null | grep -c .) || return 1
  [[ $n -gt 0 && -z "$(extra_tools "$data")" ]]
}

check() {
  local arg v p data version n extra ext
  [[ $# -ge 1 ]] || usage
  for arg in "$@"; do
    v=$(vault_path "$arg")
    p=$(plugin_dir "$v")
    data="$p/data.json"
    echo "$(basename "$v") ($v)"
    if [[ ! -f "$p/manifest.json" ]]; then
      echo "  plugin: missing"
    else
      version=$(json text "$p/manifest.json" version 2>/dev/null || echo "?")
      if json lines "$v/.obsidian/community-plugins.json" 2>/dev/null | grep -Fxq "$SB_OBSIDIAN_PLUGIN"; then
        echo "  plugin: installed, version $version"
      else
        echo "  plugin: copied, version $version, not enabled in Obsidian yet"
      fi
      if json get "$data" mcpTransport tokens >/dev/null 2>&1; then
        echo "  started: yes"
      else
        echo "  started: no (open the vault in Obsidian with community plugins turned on)"
      fi
      n=$(json lines "$data" toolLoading profiles default allowed 2>/dev/null | grep -c .)
      extra=$(extra_tools "$data" | paste -sd, -)
      if [[ ${n:-0} -eq 0 ]]; then
        echo "  read-only: not set (all tools, writing included)"
      elif [[ -n "$extra" ]]; then
        echo "  read-only: no ($n tools, including: $extra)"
      else
        echo "  read-only: yes ($n tools)"
      fi
      if json lines "$data" mcpTools excludedFolders 2>/dev/null | grep -Fxq _brain; then
        echo "  _brain hidden: yes"
      else
        echo "  _brain hidden: no"
      fi
    fi
    if ext=$(vault_extension "$v"); then
      echo "  Claude Desktop extension: installed ($(basename "$ext"))"
    else
      echo "  Claude Desktop extension: missing"
    fi
  done
}

read_only() {
  local arg v data not_started=() vaults=() datas=() before=() copy i log n allowed expected failed=0
  [[ $# -ge 1 ]] || usage
  for arg in "$@"; do
    v=$(vault_path "$arg")
    data="$(plugin_dir "$v")/data.json"
    if [[ ! -f "$data" ]] || ! json get "$data" mcpTransport tokens >/dev/null 2>&1; then
      not_started+=("$v")
      continue
    fi
    vaults+=("$v")
    datas+=("$data")
  done
  if [[ ${#not_started[@]} -gt 0 ]]; then
    fail "the plugin has not started yet in: ${not_started[*]}"
    echo "It creates its token on first start and resets the tool list then: a setting written before would not hold. Open these vaults in Obsidian with the plugin enabled first, then run again. Nothing was changed." >&2
    exit 3
  fi

  quit_obsidian
  expected=$(json_array "${SB_READ_TOOLS[@]}")
  for i in "${!vaults[@]}"; do
    data=${datas[$i]}
    copy=$(backup "$data")
    json set "$data" "$expected" toolLoading profiles default allowed || exit 1
    json append "$data" '["_brain"]' mcpTools excludedFolders || exit 1
    echo "$(basename "${vaults[$i]}"): read-only written (backup: $(basename "$copy"))."
    before+=("$(starts "${vaults[$i]}")")
  done

  [[ -n "${SB_NO_APPS:-}" ]] || echo "Reopening Obsidian…"
  for v in "${vaults[@]}"; do open_vault "$v"; [[ -n "${SB_NO_APPS:-}" ]] || sleep 2; done

  for i in "${!vaults[@]}"; do
    v=${vaults[$i]}
    data=${datas[$i]}
    log="$(plugin_dir "$v")/diagnostic.log"
    if [[ -z "${SB_NO_APPS:-}" && -f "$log" ]]; then
      # Wait for the plugin to restart, then read the setting again.
      for n in $(seq 1 60); do
        [[ $(starts "$v") -gt ${before[$i]} ]] && break
        sleep 0.5
      done
      if [[ $(starts "$v") -le ${before[$i]} ]]; then
        echo "$(basename "$v"): the vault does not seem to have restarted. Open it in Obsidian, then run \"check\"."
        failed=1
        continue
      fi
      sleep 2
    fi
    allowed=$(json lines "$data" toolLoading profiles default allowed 2>/dev/null | grep -c .)
    if read_only_in_place "$data" && [[ $allowed -eq ${#SB_READ_TOOLS[@]} ]]; then
      echo "$(basename "$v"): checked, $allowed read tools, _brain hidden."
    else
      echo "$(basename "$v"): the setting did not hold (the plugin rewrote it). Run this script again."
      failed=1
    fi
  done
  exit $failed
}

copy() {
  local model src targets=() arg v dest f
  [[ $# -ge 2 ]] || usage
  model=$(vault_path "$1")
  shift
  src=$(plugin_dir "$model")
  [[ -f "$src/main.js" && -f "$src/manifest.json" ]] || { fail "the plugin is not installed in the model vault: $model"; exit 3; }
  for arg in "$@"; do targets+=("$(vault_path "$arg")"); done

  quit_obsidian
  for v in "${targets[@]}"; do
    [[ "$v" == "$model" ]] && continue
    dest=$(plugin_dir "$v")
    mkdir -p "$dest" || exit 1
    for f in main.js manifest.json styles.css; do
      [[ -f "$src/$f" ]] && { cp "$src/$f" "$dest/$f" || exit 1; }
    done
    json append "$v/.obsidian/community-plugins.json" "$(json_array "$SB_OBSIDIAN_PLUGIN")" || exit 1
    echo "$(basename "$v"): plugin copied (version $(json text "$dest/manifest.json" version)) and enabled."
  done
  for v in "${targets[@]}"; do open_vault "$v"; [[ -n "${SB_NO_APPS:-}" ]] || sleep 2; done
  echo "To do in each Obsidian window: Settings → \"Community plugins\" → \"Turn on community plugins\", then switch MCP Connector on if it is off. Then: read-only."
}

find_mcpb() {
  local v name found="" f root dest candidates=()
  [[ $# -eq 1 ]] || usage
  v=$(vault_path "$1")
  name="obsidian-mcp-connector-$(basename "$v").mcpb"
  root=$(dirname "$v")
  # First where the save dialog often puts it, then Spotlight.
  for f in "$v"/*.mcpb "$root"/*.mcpb "$SB_DOWNLOADS"/*.mcpb "$HOME/Desktop"/*.mcpb "$HOME/Documents"/*.mcpb; do
    candidates+=("$f")
  done
  while IFS= read -r f; do candidates+=("$f"); done < <(mdfind -name "obsidian-mcp-connector-" 2>/dev/null | grep -i '\.mcpb$')
  for f in "${candidates[@]}"; do
    [[ -f "$f" ]] || continue
    if [[ "$(basename "$f" | tr '[:upper:]' '[:lower:]')" == "$(tr '[:upper:]' '[:lower:]' <<<"$name")" ]]; then
      found=$f
      break
    fi
  done
  [[ -n "$found" ]] || { fail "no $name found. Click the plugin's \".mcpb\" button (Access Control, Default token), then run again."; exit 3; }
  case "$found" in
    "$root"/*)
      dest="$SB_DOWNLOADS/$(basename "$found")"
      mv "$found" "$dest" || exit 1
      found=$dest
      ;;
  esac
  echo "$found"
}

make_mcpb() {
  local model ext arg v s tmp out n line
  [[ $# -ge 2 ]] || usage
  model=$(vault_path "$1")
  shift
  ext=$(vault_extension "$model") || { fail "the Claude Desktop extension of the model vault $(basename "$model") is not installed: install it first with the \".mcpb\" button."; exit 3; }
  [[ -f "$ext/manifest.json" && -f "$ext/server/index.js" ]] || { fail "incomplete extension in the model vault: $ext"; exit 1; }
  n=$(grep -c '^const vaultPath = ' "$ext/server/index.js")
  [[ $n -eq 1 ]] || { fail "unexpected extension format ($n vaultPath lines instead of one): unsupported plugin version."; exit 1; }

  for arg in "$@"; do
    v=$(vault_path "$arg")
    [[ "$v" == "$model" ]] && continue
    if vault_extension "$v" >/dev/null; then
      echo "$(basename "$v"): extension already installed, nothing to create."
      continue
    fi
    s=$(slug "$(basename "$v")")
    tmp=$(mktemp -d) || exit 1
    mkdir -p "$tmp/server"
    cp "$ext/manifest.json" "$tmp/" || exit 1
    [[ -f "$ext/icon.png" ]] && cp "$ext/icon.png" "$tmp/"
    line="const vaultPath = $(json_string "$v");"
    NEW_LINE="$line" awk 'index($0, "const vaultPath = ") == 1 { print ENVIRON["NEW_LINE"]; next } { print }' \
      "$ext/server/index.js" >"$tmp/server/index.js" || exit 1
    json set "$tmp/manifest.json" "$(json_string "obsidian-mcp-connector-$s")" name || exit 1
    json set "$tmp/manifest.json" "$(json_string "Obsidian MCP Connector ($(basename "$v"))")" display_name || exit 1
    out="$SB_DOWNLOADS/obsidian-mcp-connector-$s.mcpb"
    rm -f "$out"
    ditto -c -k --norsrc "$tmp" "$out" || exit 1
    rm -rf "$tmp"
    echo "$out"
  done
}

install() {
  [[ $# -eq 1 && -f "$1" ]] || { fail ".mcpb file not found: ${1:-}"; exit 2; }
  [[ -n "${SB_NO_APPS:-}" ]] || open "$1" || exit 1
  echo "Claude Desktop shows the installation of $(basename "$1"): click \"Install\". One at a time: run \"check\" before opening the next one."
}

command=${1:-}
[[ $# -gt 0 ]] && shift
case "$command" in
  check) check "$@" ;;
  read-only) read_only "$@" ;;
  copy) copy "$@" ;;
  find-mcpb) find_mcpb "$@" ;;
  make-mcpb) make_mcpb "$@" ;;
  install) install "$@" ;;
  *) usage ;;
esac
