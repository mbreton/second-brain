#!/bin/bash
# Microsoft accounts (Outlook mail and calendar, OneDrive) beyond Claude's Microsoft 365
# connector, read only, through the community server @softeria/ms-365-mcp-server, for
# Claude Code. One server serves every account: each account is signed in afterwards, in a
# new session, with the server's "login" tool (a code to type on a Microsoft page).
#
#   add-microsoft.sh [--work]      --work: work or school accounts (Teams, SharePoint)
#   add-microsoft.sh --remove

set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_macos

NAME=microsoft
PACKAGE=@softeria/ms-365-mcp-server
VERSION=${SB_MS365_VERSION:-0.203.1}

if [[ "${1:-}" == --remove ]]; then
  remove_server "$NAME"
fi
mode=personal
case "${1:-}" in
  "") ;;
  --work) mode=work ;;
  *) usage ;;
esac
require_claude

if server_declared "$NAME"; then
  echo "Already declared: $NAME. Nothing to do: sign in another account with the server's \"login\" tool. (To switch between personal and work: --remove, then run again.)"
  exit 0
fi

node=$(node_dir)
[[ $? -le 1 && -n "$node" ]] || { fail "Node.js not found. Install it (brew install node)."; exit 3; }

args=(-y "$PACKAGE@$VERSION" --read-only --preset personal)
[[ $mode == work ]] && args+=(--org-mode)

"$SB_CLAUDE" mcp add --scope user "$NAME" -e "PATH=$node:/usr/bin:/bin" -- "$node/npx" "${args[@]}" >/dev/null ||
  { fail "claude mcp add failed."; exit 1; }
server_declared "$NAME" || { fail "the server does not appear in $SB_CODE_CONFIG after adding it."; exit 1; }

echo "Declared: $NAME ($PACKAGE $VERSION, read only, $mode accounts: mail, calendar, OneDrive)."
echo "To do: open a new Claude session and ask \"sign in my Microsoft account on $NAME\": Claude calls the login tool, which gives a web address and a short code to type there. Repeat for each account. The source stays pending in brain.md (\"en attente de connexion\") until that first read works; only then turn it on."
