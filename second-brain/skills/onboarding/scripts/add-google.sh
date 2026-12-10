#!/bin/bash
# Extra Google account (Gmail, Google Calendar, Google Drive, and Google Chat for Google
# Workspace accounts), read only, through the local workspace-mcp server, for Claude Code.
# Claude's Google connectors hold one account; each extra account is one more server with
# its own credentials folder and its own sign-in port, so accounts never mix.
#
# Run it once the Google Cloud project and its OAuth client ("Desktop app") exist and the
# client file is saved (docs/extra-accounts.md). Reads only the type of that file, never
# prints its content.
#
#   add-google.sh <server-name> <email> [--services gmail,calendar,drive,chat] [--secret <file>]
#   add-google.sh --remove <server-name>
#
# Default services: gmail,calendar,drive. Default client file:
# ~/.config/workspace-mcp/<server-name>/client_secret.json

set -uo pipefail
source "$(dirname "$0")/_common.sh"
require_macos

VERSION=${SB_WORKSPACE_MCP_VERSION:-2.10.0}

if [[ "${1:-}" == --remove ]]; then
  [[ $# -eq 2 ]] || usage
  remove_server "$2"
fi

[[ $# -ge 2 ]] || usage
name=$1
email=$2
shift 2
services=gmail,calendar,drive
secret=""
while [[ $# -gt 0 ]]; do
  case $1 in
    --services) services=${2:-}; shift 2 ;;
    --secret) secret=${2:-}; shift 2 ;;
    *) usage ;;
  esac
done
check_server_name "$name"
secret=${secret:-"$HOME/.config/workspace-mcp/$name/client_secret.json"}

[[ "$email" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]] || { fail "invalid address: $email"; exit 2; }
tools=()
IFS=, read -r -a wanted <<<"$services"
for s in "${wanted[@]}"; do
  case $s in
    gmail|calendar|drive|chat) tools+=("$s") ;;
    *) fail "unknown service \"$s\": gmail, calendar, drive or chat."; exit 2 ;;
  esac
done
[[ ${#tools[@]} -gt 0 ]] || usage
domain=$(tr '[:upper:]' '[:lower:]' <<<"${email#*@}")
if [[ " ${tools[*]} " == *" chat "* && ( "$domain" == gmail.com || "$domain" == googlemail.com ) ]]; then
  fail "Google Chat only works with a Google Workspace account (work address), not with $email."
  exit 2
fi
require_claude

if server_declared "$name"; then
  if [[ "$(json text "$SB_CODE_CONFIG" mcpServers "$name" env USER_GOOGLE_EMAIL 2>/dev/null)" == "$email" ]]; then
    echo "Already declared: $name for $email. Nothing to do. (To change services: --remove, then run again.)"
    exit 0
  fi
  fail "a server named $name already exists for another account. Choose another name, or --remove it first."
  exit 2
fi

if [[ ! -f "$secret" ]]; then
  fail "client file missing: $secret"
  echo "It is downloaded from the Google Cloud console (OAuth client of type \"Desktop app\"), then saved at that place: extra accounts guide, Google section." >&2
  exit 3
fi
json valid "$secret" 2>/dev/null || { fail "$secret is not a valid client file (unreadable JSON). Download it again."; exit 3; }
if json get "$secret" web >/dev/null 2>&1; then
  fail "this OAuth client is of type \"Web application\": Google will refuse the sign-in (redirect_uri_mismatch). Create it again as \"Desktop app\"."
  exit 3
fi
json get "$secret" installed >/dev/null 2>&1 || { fail "$secret does not look like a \"Desktop app\" OAuth client."; exit 3; }
chmod 600 "$secret" || exit 1

uvx=$(command -v uvx 2>/dev/null) || { fail "uv is not installed. With Homebrew: brew install uv"; exit 3; }

# Sign-in port: 8000 is the server's default (used by entries without a port), so start at 8001
# and skip the ports other entries already use.
used=$(json lines "$SB_CODE_CONFIG" mcpServers 2>/dev/null | while IFS= read -r s; do
  json text "$SB_CODE_CONFIG" mcpServers "$s" env WORKSPACE_MCP_PORT 2>/dev/null
done)
port=8001
while grep -Fxq "$port" <<<"$used"; do port=$((port + 1)); done
credentials="$HOME/.google_workspace_mcp/$name"

"$SB_CLAUDE" mcp add --scope user "$name" \
  -e "GOOGLE_CLIENT_SECRET_PATH=$secret" -e "USER_GOOGLE_EMAIL=$email" \
  -e "WORKSPACE_MCP_CREDENTIALS_DIR=$credentials" -e "WORKSPACE_MCP_PORT=$port" \
  -- "$uvx" "workspace-mcp==$VERSION" --single-user --tools "${tools[@]}" --tool-tier extended --read-only >/dev/null ||
  { fail "claude mcp add failed."; exit 1; }
server_declared "$name" || { fail "the server does not appear in $SB_CODE_CONFIG after adding it."; exit 1; }

echo "Declared: $name for $email, read only (${tools[*]}; workspace-mcp $VERSION, sign-in port $port). Client file readable by the user only."
echo "To do: in a new Claude session (resume the onboarding there), make a first read on $name (latest emails); a Google page opens to allow access, sign in with $email. The source stays pending in brain.md (\"en attente de connexion\") until that first read works; only then turn it on."
