#!/bin/bash
# Extra account of a remote tool (Granola, Notion, Slack): Claude's connector for each tool
# holds one account only, so each extra account is one more server, with its own name,
# declared for Claude Code at the user level. Signing in to the account happens afterwards,
# in a new session, through the tool's own sign-in page.
#
#   add-remote.sh <granola|notion|slack> <server-name>     e.g. add-remote.sh notion notion-perso
#   add-remote.sh --remove <server-name>
#
# Slack: a server on the same address as Claude's Slack connector hides that connector in
# Claude Code, so the first workspace must then be added this way too. The Slack admin of
# each workspace must allow the Claude app.

set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_macos

if [[ "${1:-}" == --remove ]]; then
  [[ $# -eq 2 ]] || usage
  remove_server "$2"
fi

[[ $# -eq 2 ]] || usage
tool=$1
name=$2
check_server_name "$name"
extra=()
case "$tool" in
  granola) url=https://mcp.granola.ai/mcp ;;
  notion) url=https://mcp.notion.com/mcp ;;
  slack)
    # Slack only accepts pre-registered clients: this is the one Slack documents for Claude Code.
    url=https://mcp.slack.com/mcp
    extra=(--client-id 1601185624273.8899143856786 --callback-port 3118)
    ;;
  *) fail "unknown tool \"$tool\": granola, notion or slack."; exit 2 ;;
esac
require_claude

if server_declared "$name"; then
  current=$(json text "$SB_CODE_CONFIG" mcpServers "$name" url 2>/dev/null)
  if [[ "$current" == "$url" ]]; then
    echo "Already declared: $name ($url). Nothing to do."
    exit 0
  fi
  fail "a server named $name already exists for something else (${current:-local server}). Choose another name."
  exit 2
fi

"$SB_CLAUDE" mcp add --scope user --transport http ${extra[@]+"${extra[@]}"} "$name" "$url" >/dev/null ||
  { fail "claude mcp add failed."; exit 1; }
server_declared "$name" || { fail "the server does not appear in $SB_CODE_CONFIG after adding it."; exit 1; }

echo "Declared: $name ($url)."
case "$tool" in
  granola) echo "To do: open a new Claude session, ask \"who is signed in on $name?\", then sign in with the OTHER Granola account on the page that opens. The source stays pending in brain.md (\"en attente de connexion\") until that first read works; only then turn it on." ;;
  notion) echo "To do: open a new Claude session, ask \"which Notion workspace is $name connected to?\", then pick the workspace on Notion's page that opens. One workspace per server. The source stays pending in brain.md (\"en attente de connexion\") until that first read works; only then turn it on." ;;
  slack) echo "To do: open a new Claude session, ask \"which Slack workspace is $name connected to?\", then pick the workspace on Slack's page that opens. Works in Claude Code (Code tab and scheduled tasks), not in the Chat tab. The source stays pending in brain.md (\"en attente de connexion\") until that first read works; only then turn it on." ;;
esac
