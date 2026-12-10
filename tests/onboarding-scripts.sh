#!/bin/bash
# Tests of the onboarding skill's setup scripts (second-brain/skills/onboarding/scripts).
# Everything happens in a temporary folder: configurations, vaults, Claude and Node are fakes,
# no application is quit or opened, nothing is downloaded.
#
#   tests/onboarding-scripts.sh

set -uo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
S="$REPO/second-brain/skills/onboarding/scripts"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

passed=0
failed=0
expect() { local msg=$1; shift; if "$@"; then passed=$((passed + 1)); else failed=$((failed + 1)); echo "FAILED: $msg"; fi; }
contains() { grep -Fq -- "$2" <<<"$1"; }
lacks() { ! grep -Fq -- "$2" <<<"$1"; }
json() { osascript -l JavaScript "$S/json.js" "$@"; }

# --- Fake environment ------------------------------------------------------
mkdir -p "$T/bin" "$T/node" "$T/old-node" "$T/Claude/Claude Extensions" "$T/Downloads" "$T/google"
export SB_DESKTOP_CONFIG="$T/Claude/claude_desktop_config.json"
export SB_CODE_CONFIG="$T/claude.json"
export SB_EXTENSIONS="$T/Claude/Claude Extensions"
export SB_OBSIDIAN_CONFIG="$T/obsidian.json"
export SB_DOWNLOADS="$T/Downloads"
export SB_NODE_DIRS="$T/node"
export SB_CLAUDE="$T/bin/claude"
export SB_NO_APPS=1
export CLAUDE_LOG="$T/claude.log"
export JSONJS="$S/json.js"

for d in node old-node; do
  v=24.1.0; [[ $d == old-node ]] && v=20.3.0
  printf '#!/bin/bash\necho v%s\n' "$v" >"$T/$d/node"
  printf '#!/bin/bash\nexit 0\n' >"$T/$d/npx"
  printf '#!/bin/bash\n[[ -n "${FAKE_NPM_VERSION:-}" ]] && echo "$FAKE_NPM_VERSION"\nexit 0\n' >"$T/$d/npm"
done

# Fake Claude Code: logs its arguments and keeps mcpServers up to date like the real one
# (url for http servers, env for -e variables).
cat >"$T/bin/claude" <<'EOF'
#!/bin/bash
echo "$*" >>"$CLAUDE_LOG"
[[ "$1" == --version ]] && { echo "9.9.9 (Claude Code)"; exit 0; }
[[ "$1" == mcp ]] || exit 0
action=$2; shift 2; name=""; url=""; env="{}"
while [[ $# -gt 0 ]]; do
  case $1 in
    --scope|--transport|--client-id|--callback-port) shift 2 ;;
    -e) k=${2%%=*}; v=${2#*=}; env=$(osascript -l JavaScript -e 'function run(a){var o=JSON.parse(a[0]);o[a[1]]=a[2];return JSON.stringify(o)}' "$env" "$k" "$v"); shift 2 ;;
    --) break ;;
    *) if [[ -z $name ]]; then name=$1; elif [[ -z $url ]]; then url=$1; fi; shift ;;
  esac
done
case $action in
  add) osascript -l JavaScript "$JSONJS" set "$SB_CODE_CONFIG" "{\"url\":\"$url\",\"env\":$env}" mcpServers "$name" ;;
  remove) osascript -l JavaScript "$JSONJS" delete "$SB_CODE_CONFIG" mcpServers "$name" ;;
esac
EOF
printf '#!/bin/bash\nexit 0\n' >"$T/bin/uvx"
chmod +x "$T"/bin/* "$T"/node/* "$T"/old-node/*
export PATH="$T/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# Fake second brain: two compartments.
SB="$T/SecondBrain"
mkdir -p "$SB/.brain" "$SB/Alpha/_brain" "$SB/Beta Équipe/_brain"
echo "# brain" >"$SB/.brain/brain.md"

# --- json.js ---------------------------------------------------------------
f="$T/t.json"
json set "$f" '{"a":1}' x y
expect "json: set creates the levels" json equals "$f" '{"a":1}' x y
json append "$f" '["a","b"]' l && json append "$f" '["b","c"]' l
expect "json: append without duplicates" [ "$(json lines "$f" l | paste -sd, -)" == "a,b,c" ]
json get "$f" missing >/dev/null 2>&1
expect "json: missing key -> code 4" [ $? -eq 4 ]
echo '{broken' >"$T/broken.json"
json get "$T/broken.json" a >/dev/null 2>&1
expect "json: invalid JSON -> code 3" [ $? -eq 3 ]
json delete "$f" x y
expect "json: delete" [ "$(json lines "$f" x)" == "" ]
json append "$T/list.json" '["p"]' && json append "$T/list.json" '["p","q"]'
expect "json: array at the root" [ "$(json lines "$T/list.json" | paste -sd, -)" == "p,q" ]

# --- connect-files.sh ------------------------------------------------------
export SB_FILESYSTEM_VERSION=1.2.3
"$S/connect-files.sh" "$T" >/dev/null 2>&1
expect "files: refuses a folder that is not a second brain" [ $? -eq 2 ]

cat >"$SB_DESKTOP_CONFIG" <<'EOF'
{"mcpServers": {"other": {"command": "x"}}, "preferences": {"theme": "dark"}}
EOF
out=$("$S/connect-files.sh" "$SB" 2>&1)
expect "files: connects ($out)" contains "$out" "Connected"
expect "files: keeps the other servers" json equals "$SB_DESKTOP_CONFIG" '{"command":"x"}' mcpServers other
expect "files: keeps the preferences" json equals "$SB_DESKTOP_CONFIG" '"dark"' preferences theme
real_root=$(cd "$SB" && pwd -P)
expected="{\"command\":\"$T/node/npx\",\"args\":[\"-y\",\"@modelcontextprotocol/server-filesystem@1.2.3\",\"$real_root\"],\"env\":{\"PATH\":\"$T/node:/usr/bin:/bin\"}}"
expect "files: expected entry" json equals "$SB_DESKTOP_CONFIG" "$expected" mcpServers second-brain-fichiers
expect "files: one backup" [ "$(ls "$T/Claude" | grep -c backup)" -eq 1 ]

out=$("$S/connect-files.sh" "$SB" 2>&1)
expect "files: second run changes nothing" contains "$out" "Already connected"
expect "files: no second backup" [ "$(ls "$T/Claude" | grep -c backup)" -eq 1 ]

unset SB_FILESYSTEM_VERSION
out=$(FAKE_NPM_VERSION= "$S/connect-files.sh" "$SB" 2>&1)
expect "files: offline, keeps the version in place" contains "$out" "Already connected"
FAKE_NPM_VERSION=2.0.0 "$S/connect-files.sh" "$SB" >/dev/null 2>&1
expect "files: updates the version" contains "$(json lines "$SB_DESKTOP_CONFIG" mcpServers second-brain-fichiers args)" "server-filesystem@2.0.0"
export SB_FILESYSTEM_VERSION=1.2.3

SB_NODE_DIRS="$T/old-node" PATH="$T/old-node:$PATH" "$S/connect-files.sh" "$SB" >/dev/null 2>&1
expect "files: Node too old -> code 3" [ $? -eq 3 ]
SB_NODE_DIRS="$T/none" "$S/connect-files.sh" "$SB" >/dev/null 2>&1
expect "files: no Node -> code 3" [ $? -eq 3 ]

out=$("$S/connect-files.sh" --remove 2>&1)
expect "files: remove" contains "$out" "removed"
json get "$SB_DESKTOP_CONFIG" mcpServers second-brain-fichiers >/dev/null 2>&1
expect "files: entry removed" [ $? -eq 4 ]
expect "files: the rest is intact" json equals "$SB_DESKTOP_CONFIG" '{"command":"x"}' mcpServers other

echo '{broken' >"$SB_DESKTOP_CONFIG"
"$S/connect-files.sh" "$SB" >/dev/null 2>&1
expect "files: leaves an unreadable configuration untouched" [ "$(cat "$SB_DESKTOP_CONFIG")" == "{broken" ]

# --- add-remote.sh ---------------------------------------------------------
"$S/add-remote.sh" granola Perso >/dev/null 2>&1
expect "remote: invalid name -> code 2" [ $? -eq 2 ]
"$S/add-remote.sh" teams teams-2 >/dev/null 2>&1
expect "remote: unknown tool -> code 2" [ $? -eq 2 ]
: >"$CLAUDE_LOG"
out=$("$S/add-remote.sh" granola granola-perso 2>&1)
expect "remote: granola declared ($out)" contains "$out" "Declared"
expect "remote: granola command" contains "$(cat "$CLAUDE_LOG")" "mcp add --scope user --transport http granola-perso https://mcp.granola.ai/mcp"
: >"$CLAUDE_LOG"
out=$("$S/add-remote.sh" granola granola-perso 2>&1)
expect "remote: second run changes nothing" contains "$out" "Already declared"
expect "remote: claude not called again" [ ! -s "$CLAUDE_LOG" ]
"$S/add-remote.sh" notion granola-perso >/dev/null 2>&1
expect "remote: name taken by another tool -> code 2" [ $? -eq 2 ]
"$S/add-remote.sh" notion notion-perso >/dev/null 2>&1
expect "remote: notion" json equals "$SB_CODE_CONFIG" '"https://mcp.notion.com/mcp"' mcpServers notion-perso url
: >"$CLAUDE_LOG"
"$S/add-remote.sh" slack slack-acme >/dev/null 2>&1
expect "remote: slack uses the pre-registered client" contains "$(cat "$CLAUDE_LOG")" "--client-id 1601185624273.8899143856786 --callback-port 3118 slack-acme https://mcp.slack.com/mcp"
"$S/add-remote.sh" --remove notion-perso >/dev/null 2>&1
json get "$SB_CODE_CONFIG" mcpServers notion-perso >/dev/null 2>&1
expect "remote: removed" [ $? -eq 4 ]

# --- add-google.sh ---------------------------------------------------------
G="$T/google/client_secret.json"
"$S/add-google.sh" google-perso camille@gmail.com --services gmail,chat --secret "$G" >/dev/null 2>&1
expect "google: Chat refused for a Gmail account" [ $? -eq 2 ]
"$S/add-google.sh" google-perso camille@gmail.com --services gmail,fax --secret "$G" >/dev/null 2>&1
expect "google: unknown service -> code 2" [ $? -eq 2 ]
"$S/add-google.sh" google-perso camille@gmail.com --secret "$G" >/dev/null 2>&1
expect "google: missing client file -> code 3" [ $? -eq 3 ]
echo '{"web": {"client_id": "x"}}' >"$G"
out=$("$S/add-google.sh" google-perso camille@gmail.com --secret "$G" 2>&1)
expect "google: refuses a \"Web application\" client" contains "$out" "Web application"
echo '{"installed": {"client_id": "x"}}' >"$G"
chmod 644 "$G"
PATH="$T/node:/usr/bin:/bin:/usr/sbin:/sbin" "$S/add-google.sh" google-perso camille@gmail.com --secret "$G" >/dev/null 2>&1
expect "google: no uv -> code 3" [ $? -eq 3 ]
# An existing entry without a port (server default 8000) and one on 8001.
json set "$SB_CODE_CONFIG" '{"env":{"USER_GOOGLE_EMAIL":"a@acme.example"}}' mcpServers google-chat
json set "$SB_CODE_CONFIG" '{"env":{"WORKSPACE_MCP_PORT":"8001"}}' mcpServers google-x
: >"$CLAUDE_LOG"
out=$("$S/add-google.sh" google-perso camille@gmail.com --secret "$G" 2>&1)
expect "google: declared ($out)" contains "$out" "Declared"
log=$(cat "$CLAUDE_LOG")
expect "google: read only" contains "$log" "--tool-tier extended --read-only"
expect "google: default services" contains "$log" "--tools gmail calendar drive"
expect "google: account passed" contains "$log" "USER_GOOGLE_EMAIL=camille@gmail.com"
expect "google: own credentials folder" contains "$log" "WORKSPACE_MCP_CREDENTIALS_DIR=$HOME/.google_workspace_mcp/google-perso"
expect "google: first free port" json equals "$SB_CODE_CONFIG" '"8002"' mcpServers google-perso env WORKSPACE_MCP_PORT
expect "google: pinned version" contains "$log" "workspace-mcp==2.10.0"
expect "google: client file mode 600" [ "$(stat -f %Lp "$G")" == 600 ]
expect "google: never prints the client file" lacks "$out" "client_id"
out=$("$S/add-google.sh" google-perso camille@gmail.com --secret "$G" 2>&1)
expect "google: second run changes nothing" contains "$out" "Already declared"
"$S/add-google.sh" google-perso other@acme.example --secret "$G" >/dev/null 2>&1
expect "google: same name for another account -> code 2" [ $? -eq 2 ]
: >"$CLAUDE_LOG"
"$S/add-google.sh" google-acme camille@acme.example --services gmail,chat --secret "$G" >/dev/null 2>&1
expect "google: Workspace account with Chat" contains "$(cat "$CLAUDE_LOG")" "--tools gmail chat"

# --- add-microsoft.sh ------------------------------------------------------
: >"$CLAUDE_LOG"
out=$("$S/add-microsoft.sh" 2>&1)
expect "microsoft: declared ($out)" contains "$out" "Declared"
log=$(cat "$CLAUDE_LOG")
expect "microsoft: read only, pinned" contains "$log" "$T/node/npx -y @softeria/ms-365-mcp-server@0.203.1 --read-only --preset personal"
expect "microsoft: personal by default" lacks "$log" "--org-mode"
out=$("$S/add-microsoft.sh" 2>&1)
expect "microsoft: second run changes nothing" contains "$out" "Already declared"
"$S/add-microsoft.sh" --remove >/dev/null 2>&1
: >"$CLAUDE_LOG"
"$S/add-microsoft.sh" --work >/dev/null 2>&1
expect "microsoft: work accounts" contains "$(cat "$CLAUDE_LOG")" "--org-mode"

# --- obsidian-connector.sh -------------------------------------------------
PA="$SB/Alpha/.obsidian/plugins/mcp-tools-istefox"
mkdir -p "$PA"
echo 'console.log("plugin")' >"$PA/main.js"
echo '{"id": "mcp-tools-istefox", "version": "3.4.0"}' >"$PA/manifest.json"
cat >"$PA/data.json" <<'EOF'
{"toolLoading": {"profiles": {"default": {"allowed": ["get_vault_file", "delete_vault_file"]}}},
 "mcpTools": {"excludedFolders": ["Privé"]},
 "mcpTransport": {"tokens": [{"id": "default", "secret": "SECRET-TOKEN"}]}}
EOF
echo '["mcp-tools-istefox"]' >"$SB/Alpha/.obsidian/community-plugins.json"

out=$("$S/obsidian-connector.sh" check "$SB/Alpha" 2>&1)
expect "obsidian: reports write tools" contains "$out" "read-only: no (2 tools, including: delete_vault_file)"
expect "obsidian: never prints the token" lacks "$out" "SECRET-TOKEN"

mkdir -p "$SB/Beta Équipe/.obsidian/plugins/mcp-tools-istefox"
echo '{}' >"$SB/Beta Équipe/.obsidian/plugins/mcp-tools-istefox/data.json"
"$S/obsidian-connector.sh" read-only "$SB/Alpha" "$SB/Beta Équipe" >/dev/null 2>&1
expect "obsidian: plugin not started -> code 3" [ $? -eq 3 ]
expect "obsidian: nothing changed if a vault is not ready" json equals "$PA/data.json" '["get_vault_file","delete_vault_file"]' toolLoading profiles default allowed
rm -rf "$SB/Beta Équipe/.obsidian"

out=$("$S/obsidian-connector.sh" read-only "$SB/Alpha" 2>&1)
expect "obsidian: read-only checked ($out)" contains "$out" "checked, 33 read tools"
expect "obsidian: 33 tools" [ "$(json lines "$PA/data.json" toolLoading profiles default allowed | grep -c .)" -eq 33 ]
expect "obsidian: no write tool left" lacks "$(cat "$PA/data.json")" "delete_vault_file"
expect "obsidian: _brain hidden, Privé kept" [ "$(json lines "$PA/data.json" mcpTools excludedFolders | paste -sd, -)" == "Privé,_brain" ]
expect "obsidian: token kept" json equals "$PA/data.json" '[{"id":"default","secret":"SECRET-TOKEN"}]' mcpTransport tokens
expect "obsidian: data.json backed up" [ "$(ls "$PA" | grep -c 'data.json.backup')" -eq 1 ]

"$S/obsidian-connector.sh" copy "$SB/Alpha" "$SB/Beta Équipe" >/dev/null 2>&1
"$S/obsidian-connector.sh" copy "$SB/Alpha" "$SB/Beta Équipe" >/dev/null 2>&1
PB="$SB/Beta Équipe/.obsidian/plugins/mcp-tools-istefox"
expect "obsidian: plugin copied" [ -f "$PB/main.js" -a -f "$PB/manifest.json" ]
expect "obsidian: data.json not copied" [ ! -f "$PB/data.json" ]
expect "obsidian: enabled once" [ "$(json lines "$SB/Beta Équipe/.obsidian/community-plugins.json" | paste -sd, -)" == "mcp-tools-istefox" ]
out=$("$S/obsidian-connector.sh" check "$SB/Beta Équipe" 2>&1)
expect "obsidian: copied vault not started yet" contains "$out" "started: no"

"$S/obsidian-connector.sh" make-mcpb "$SB/Alpha" "$SB/Beta Équipe" >/dev/null 2>&1
expect "obsidian: make-mcpb without model extension -> code 3" [ $? -eq 3 ]
EXT="$SB_EXTENSIONS/local.mcpb.stefano-ferri.obsidian-mcp-connector-alpha"
mkdir -p "$EXT/server"
echo '{"name": "obsidian-mcp-connector-alpha", "display_name": "Obsidian MCP Connector (Alpha)", "version": "3.4.0"}' >"$EXT/manifest.json"
printf 'const x = 1;\nconst vaultPath = "%s";\nconst shimTokenId = "default";\n' "$SB/Alpha" >"$EXT/server/index.js"
echo png >"$EXT/icon.png"
out=$("$S/obsidian-connector.sh" make-mcpb "$SB/Alpha" "$SB/Beta Équipe" 2>&1)
expect "obsidian: .mcpb created ($out)" [ -f "$SB_DOWNLOADS/obsidian-mcp-connector-beta-equipe.mcpb" ]
mkdir "$T/zip" && ditto -x -k "$SB_DOWNLOADS/obsidian-mcp-connector-beta-equipe.mcpb" "$T/zip"
beta_real=$(cd "$SB/Beta Équipe" && pwd -P)
expect "obsidian: .mcpb points to the right vault" grep -Fxq "const vaultPath = \"$beta_real\";" "$T/zip/server/index.js"
expect "obsidian: .mcpb keeps the rest" grep -Fxq 'const shimTokenId = "default";' "$T/zip/server/index.js"
expect "obsidian: .mcpb name" json equals "$T/zip/manifest.json" '"obsidian-mcp-connector-beta-equipe"' name
expect "obsidian: .mcpb display name" json equals "$T/zip/manifest.json" '"Obsidian MCP Connector (Beta Équipe)"' display_name
expect "obsidian: icon included" [ -f "$T/zip/icon.png" ]

mkdir -p "$SB_EXTENSIONS/local.mcpb.stefano-ferri.obsidian-mcp-connector-beta-equipe"
out=$("$S/obsidian-connector.sh" make-mcpb "$SB/Alpha" "$SB/Beta Équipe" 2>&1)
expect "obsidian: extension already installed, nothing to create" contains "$out" "already installed"

touch "$SB/Alpha/obsidian-mcp-connector-Alpha.mcpb"
out=$("$S/obsidian-connector.sh" find-mcpb "$SB/Alpha" 2>&1)
expect "obsidian: .mcpb found and moved out of the second brain ($out)" [ "$out" == "$SB_DOWNLOADS/obsidian-mcp-connector-Alpha.mcpb" -a ! -f "$SB/Alpha/obsidian-mcp-connector-Alpha.mcpb" ]

# --- diagnose.sh -----------------------------------------------------------
echo "{\"vaults\": {\"a\": {\"path\": \"$SB/Alpha\", \"open\": true}}}" >"$SB_OBSIDIAN_CONFIG"
out=$("$S/diagnose.sh" --root "$SB" 2>&1)
expect "diagnose: ends without error" [ $? -eq 0 ]
expect "diagnose: global Node" contains "$out" "version 24.1.0 (global)"
expect "diagnose: vault added" contains "$out" "Alpha: vault added in Obsidian"
expect "diagnose: vault not added yet" contains "$out" "Beta Équipe: not yet added as a vault"
expect "diagnose: plugin state" contains "$out" "read-only: yes (33 tools)"
expect "diagnose: Claude Code servers" contains "$out" "user servers: granola-perso"
expect "diagnose: no secret printed" lacks "$out" "SECRET-TOKEN"
expect "diagnose: no client file printed" lacks "$out" "client_id"

echo
echo "Onboarding scripts: $passed checks passed, $failed failed."
[[ $failed -eq 0 ]]
