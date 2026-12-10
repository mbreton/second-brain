# Extra accounts and advanced sources

> **Guide for Claude, which walks the user through it one step at a time** (same rules as `all-conversations.md`: automate what a command can do, explain each click precisely, never "I copy, you paste", wait for "done" before the next step). On a Mac, use the scripts of the onboarding skill (`skills/onboarding/scripts/`, full path given by the skill). The manual commands below are the fallback.

## Why

Each Claude connector (Settings → Connectors) holds **one account**. The first account of each tool goes through its connector, as usual. Every **extra account** (a personal Gmail next to the work one, a second Slack or Notion workspace, a second Granola account, Microsoft accounts) is one more MCP server, with its own name, declared for **Claude Code** at the user level.

- These servers only work in Claude Code on this computer: the Code tab and the scheduled tasks created there. They do not appear in the Chat tab, nor in Cowork tasks. If the ingestion task runs in Cowork, it cannot read these accounts: move it to the Code tab (onboarding skill, "Where the automatic runs can read it").
- Sign-in to the account always happens on the tool's own page, in a new session, after the server is declared. Claude never sees the password.
- Everything is **read only**: the servers are declared with their read-only option when they have one, and the `ingest` skill only calls reading tools anyway.

## Naming and recording

- **Server name**: `<tool>-<label>`, lowercase, e.g. `google-perso`, `notion-perso`, `slack-acme`, `granola-perso`. The Microsoft server is `microsoft` (one server for all accounts).
- **`brain.md`**: one more line in the sources table per source and account, named « <Source> (2e compte) », with the account, the server and the `state.json` source in the perimeter. It is written **pending** when the server is declared, e.g. « Gmail (2e compte) | non | en attente de connexion ; compte perso@gmail.com, serveur `google-perso`, source `gmail_2`, départ : 30 jours », and switched to « oui » (without « en attente de connexion ») only once the first read worked (see "Turning the account on"). A Google account usually adds three lines (Gmail, Google Calendar, Google Drive) on the same server.
- **`state.json`**: one source per line, created when the source is turned on (not before), `{"curseur": null, "deja_traites": []}`, named after the source with a number: `gmail_2`, `calendar_2`, `drive_2`, `notion_2`, `slack_2`, `granola_2`, `outlook_2`…
- **`routing.md`**: if the whole account belongs to one compartment (often the case for a personal account), add it to the « Comptes » section of that compartment.
- The next ingestion starts from `import_initial_jours` for the new sources only, unless the same data already reached the second brain another way (mail forwarded from that account to another one, calendar already read through another account): then the cursor is set to the day the source is turned on, to avoid duplicates. The other cursors do not move.

## Turning the account on

Declaring a server gives no access. The access exists once the user has signed in on the tool's page **and** a first read worked. Until then the source stays pending, so a scheduled ingestion never meets a sign-in page.

1. After the script, the new server's tools only appear in a **new session**. Record where the onboarding stands in `.brain/onboarding-en-cours.md`, then ask the user to open a new session in the second brain folder (Code tab) and say « reprends l'onboarding » ("resume the onboarding").
2. In that session, Claude announces the sign-in page, then makes **one** minimal read call itself on the new server (latest 3 emails, Granola account info, Notion workspace…), alone: each call made before the sign-in opens its own page. The page opens in the browser window used last (with several Chrome profiles, the last profile used): the user brings a window of that account's profile to the front first, or chooses « Use another account » on the page. The user signs in with **that** account and accepts; then Claude reads the account's other sources (calendar, files).
3. Claude checks that the answer comes from the expected account (address, workspace), then switches the lines to « oui », removes « en attente de connexion » and creates the `state.json` sources with the agreed starting point. If the read fails, the lines stay pending, and Claude says what to fix (table below).

## Granola, Notion, Slack (remote servers)

| Tool | Script | By hand afterwards |
|---|---|---|
| Granola | `add-remote.sh granola granola-<label>` | in a new session, « reprends l'onboarding »: Claude asks "who is signed in on granola-<label>?", the user signs in with the **other** Granola account on the page that opens |
| Notion | `add-remote.sh notion notion-<label>` | in a new session, « reprends l'onboarding »: Claude asks "which Notion workspace is notion-<label> connected to?", the user picks the workspace on Notion's page. One workspace per server |
| Slack | `add-remote.sh slack slack-<label>` | in a new session, « reprends l'onboarding »: Claude asks "which Slack workspace is slack-<label> connected to?", the user picks the workspace on Slack's page |

- **Granola**: a free Granola account only gives 30 days of history and no transcripts. Ingestion checks each account's identity before reading it (`get_account_info`); if two servers return the same account, it stops that source and reports it.
- **Notion**: filtering by edit date only works on Notion's Business and Enterprise plans. On the other plans, ingestion reads the followed pages and databases and compares their edit dates: say so, and suggest following a few pages or databases rather than the whole workspace.
- **Slack**:
  - Claude's Slack connector is only offered on Team and Enterprise plans; on other plans, the first workspace too goes through `add-remote.sh slack`.
  - In Claude Code, a server on Slack's address **hides** Claude's Slack connector: once one workspace is added this way, add the first one this way too.
  - The Slack administrator of each workspace must allow the Claude app; if the sign-in page refuses, that is the reason.
  - Slack has no read-only option: ingestion only calls its search and read tools.

Manual command (outside a Mac): `claude mcp add --scope user --transport http <name> <url>` with `https://mcp.granola.ai/mcp` or `https://mcp.notion.com/mcp`; for Slack, `claude mcp add --scope user --transport http --client-id 1601185624273.8899143856786 --callback-port 3118 <name> https://mcp.slack.com/mcp`.

## Google: extra account, and Google Chat

Extra Google accounts (Gmail, Google Calendar, Google Drive) and Google Chat use the local server `workspace-mcp`, in read-only mode. It needs a small project in the Google Cloud console, created **with the account to connect**, and its "OAuth client". Count 15 to 30 minutes the first time. Google Chat also needs a **Google Workspace** account (work address): its API does not work with a personal Gmail account.

**Before**: `uv` installed (`brew install uv`; the `diagnose.sh` line "uv (uvx)" tells).

1. **Project.** On console.cloud.google.com, signed in with the account to connect: create a project (e.g. "second-brain"). For a personal account, if the console offers to create it in **"Personal mode"** (Google Auth Platform), choose it: the access then does not expire after 7 days. Otherwise, see "Sign-in expires every 7 days" below.
2. **APIs.** "APIs & Services" → "Library": enable **Gmail API**, **Google Calendar API**, **Google Drive API**, and **Google Chat API** if Chat is wanted.
3. **Google Chat only**: "Google Chat API" → "Configuration": fill in an app name, an avatar URL and a description. It is required even to read; without it, calls fail.
4. **Consent screen.** "OAuth consent screen": type **Internal** for a Workspace account (reserved to the organisation); **External** for a personal account, then add the account itself under "Test users".
5. **OAuth client.** "Credentials" → "Create credentials" → "OAuth client ID", application type **"Desktop app"** ("Web application" does not work). Download the JSON file and save it as `~/.config/workspace-mcp/<server-name>/client_secret.json` (create the folder; open it in the Finder for the user). Never paste its content into a conversation.
6. **Declare the server**: `add-google.sh <server-name> <email>` (services gmail, calendar, drive by default; `--services gmail,calendar,drive,chat` to add Chat, `--services chat` for Chat only). The script checks the client file without printing it (present, of type "Desktop app", readable by the user only), checks uv, gives the account its own credentials folder and sign-in port, and declares the server read only.
7. **First sign-in**: in a new session, « reprends l'onboarding »: Claude makes the first read on `<server-name>` (latest emails, or Google Chat spaces), a Google page opens, the user signs in with **that** account and accepts, and Claude turns the source on once the read works (see "Turning the account on").

Manual command (outside a Mac):
`claude mcp add --scope user <name> -e GOOGLE_CLIENT_SECRET_PATH=<client file> -e USER_GOOGLE_EMAIL=<email> -e WORKSPACE_MCP_CREDENTIALS_DIR=<own folder> -e WORKSPACE_MCP_PORT=<free port from 8001> -- uvx workspace-mcp==2.10.0 --single-user --tools gmail calendar drive --tool-tier extended --read-only`

| Error | Cause | Fix |
|---|---|---|
| `403 SERVICE_DISABLED` | API not enabled | step 2, then wait a few minutes |
| Google Chat fails although the API is enabled | Chat app not configured | step 3 |
| `redirect_uri_mismatch` | OAuth client of type "Web application" | create it again as "Desktop app" (step 5) |
| "Access blocked: app not verified" | personal account not added as a test user | step 4 |
| Sign-in expires every 7 days | External project in "Testing" mode | a "Personal mode" project (step 1) if the console offers it; otherwise sign in again when ingestion reports it |
| Tools missing in Claude | server added after the session started | open a new session |

## Microsoft: Outlook and OneDrive

- **First account**: Claude's **Microsoft 365** connector (Settings → Connectors). It accepts personal accounts (Outlook.com, Hotmail, Live: mail, calendar, OneDrive) and work accounts; a work account may need its Microsoft administrator's consent.
- **Extra accounts** (or when the connector is not possible): the community server `@softeria/ms-365-mcp-server` (open source, not made by Microsoft), read only. One server serves every account.
  1. `add-microsoft.sh` for personal accounts, `add-microsoft.sh --work` for work or school accounts (one kind per server).
  2. In a new session, « reprends l'onboarding »: Claude calls the server's `login` tool, which gives a web address and a short code. Tell the user to open the address and type the code (say the code; never put it in the clipboard), then sign in with the account. Repeat for each account. Then Claude makes a first read on each account and turns its sources on (see "Turning the account on").
  3. Ingestion passes the account's address in each call (`account` parameter), so accounts never mix.
- Manual command (outside a Mac): `claude mcp add --scope user microsoft -- npx -y @softeria/ms-365-mcp-server@0.203.1 --read-only --preset personal` (add `--org-mode` for work accounts).

## Remove an account

`add-remote.sh --remove <name>`, `add-google.sh --remove <name>` or `add-microsoft.sh --remove`, then set its lines in `brain.md` to `non` (an account that was never turned on: remove its lines), and remove its rule from the « Comptes » section of `routing.md`. The notes already written stay; the `state.json` source can stay too (it is simply no longer read). To also revoke the access on the tool's side: Google account → Security → third-party access; Notion → Settings → Connections; Slack → the workspace's apps; Microsoft account → apps with access.
