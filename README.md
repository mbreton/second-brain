# Second Brain: a Claude plugin

This plugin turns a person's emails, meetings, documents and messages into a **structured Obsidian memory**, split into isolated **compartments** (one per client, employer, personal activity…).

All the analysis is done by **the user's own Claude client** (Claude Desktop / Cowork or Claude Code): usage therefore counts against **their own subscription** (Pro, Max) or Team/Enterprise plan. The plugin has no backend, no API key and no token.

## How it works

```
Claude connectors (read)              second-brain plugin                    Local disk
Gmail · Calendar · Drive      ──►  /second-brain:ingest   (every X h)    ──►  ~/SecondBrain/
Outlook · OneDrive · Notion           1. fetches since the last cursor            ├─ .brain/        (config + state)
Slack · Google Chat                   2. filters out noise                        ├─ _Triage/       (unsorted items)
Granola · Fathom · HubSpot
                                      3. routes to a compartment                  ├─ Client-Acme/   (Obsidian vault)
                                      4. extracts people, projects, decisions…    ├─ Client-Globex/ (Obsidian vault)
                                      5. writes/updates the notes                 └─ Perso/         (Obsidian vault)
                                   /second-brain:consolidate (weekly)
                                   /second-brain:onboarding  (once, then to add a compartment or re-run it)
```

| Skill | Role |
|---|---|
| `onboarding` | Has the user tick the tools they use (with a free field for others), looks at the last 30 days of emails, calendar and meetings (without saving anything) to suggest a hypothesis about their job and contexts, has them tick their needs, recommends an organization illustrated with the user's own examples, then creates the vaults and the routing rules, does a dry run and offers scheduling. Can be re-run on an existing second brain: it keeps every answer as a default, downloads nothing again, overwrites nothing, and applies what a new plugin version adds (`references/upgrades.md`). |
| `ingest` | Fetches what is new in each source incrementally and idempotently, routes it to the right compartment and structures it according to the schema. Checks every link before finishing, updates the index, the people's last-contact date and the list of open actions. Closes the actions that a source proves are done (email sent, reply, next step), attributes an action or a fact only to a person identified without ambiguity, and turns doubtful cases into a question instead of guessing. At the end of each run, checks whether a newer plugin version is published or the second brain needs an upgrade, and says so in its summary (it never updates on its own). |
| `consolidate` | Merges duplicates, strengthens links, writes the weekly summary with a health check (orphan notes, broken links, overdue actions, pending triage) and a monthly summary, and suggests changes to the schema. About two weeks after creation, does a start-up review: what is not used, what is missing, the needs not yet served. |
| `interroger` | Answers questions from the notes (meeting prep, history of a decision, status of a project, open actions and review of what can be checked off), one compartment at a time, citing its sources. Starts from the compartment's index, and offers to keep a preparation or a summary in the notes. |
| `structure` | Changes a compartment's structure on request (add, rename, merge or split a folder or a note type, edit a template) and migrates the existing notes, with a backup and a link check. |
| `compartiments` | Afterwards: view, add, rename, merge, split or archive compartments; edit their rules (labels, calendars, domains…) while detecting conflicts; retroactively re-file what was filed in the wrong place. |

The rules can also be edited by hand: each compartment has a `_brain/routing.md` readable in Obsidian. After a manual change, running `/second-brain:compartiments` checks for conflicts and re-files existing items.

## Installation (end user)

1. In Claude Desktop, turn on the connectors you want (Settings → Connectors): Gmail, Google Calendar, Google Drive, Microsoft 365 (Outlook, OneDrive), Notion, Slack, Granola, Fathom, HubSpot…
   Extra accounts of the same tool (second Gmail, Slack or Notion workspace, Granola, Microsoft) and Google Chat: [guide](second-brain/docs/extra-accounts.md).
2. Install the plugin from this marketplace (Claude Code):
   ```bash
   claude plugin marketplace add mbreton/second-brain
   ```
   ```bash
   claude plugin install second-brain@second-brain
   ```
   In Cowork, add the same marketplace from the plugins interface.
3. Run `/second-brain:onboarding` and follow the guide. No need to know how to organize your memory: Claude suggests an organization suited to your job, shown with your own examples, that you just have to approve. It starts by checking the computer and offers to install what is missing, without ever blocking:
   - **Obsidian** (recommended, to read the notes): Claude opens the official download page, the user installs the app. Without Obsidian, everything works and you browse your second brain by asking Claude questions.
   - **git** (optional, for the full history): on a Mac, Claude opens Apple's official install window (one click). Without git, each run keeps a copy of what it changes in `.brain/sauvegardes/` (30 days): you can still see and undo a run.
4. At the end, Claude walks you through opening each compartment in Obsidian: « Ouvrir un dossier comme coffre » ("Open folder as vault"), not « Créer un coffre » ("Create new vault", which creates an empty folder). The root is not a vault. Obsidian cannot add a vault automatically: you have to do this click yourself, once per compartment.

## Scheduling

The onboarding offers to create the scheduled tasks. Otherwise, in Claude Desktop → Scheduled tasks:

- every 2 to 4 h (working hours): `/second-brain:ingest`
- on Friday evening: `/second-brain:consolidate`

Local scheduled tasks only run while the computer is on and the app is open. That is fine: the cursors in `.brain/state.json` make the next run catch up on everything.

Tips from practice:
- put the list of sources and the safety reminders in the task's prompt (read-only on all sources, including Granola, which exposes write tools);
- start a test run ("Run now") right after creating the task and read its log in `.brain/runs/`.

## Using your second brain

- **In Obsidian**: open a compartment and start from `Accueil.md`, which leads to three notes kept up to date by the second brain: the **Index** (one line per note), the **Tableau de bord** (dashboard: ongoing projects, recent decisions, people to follow up with, using Obsidian's built-in Bases module) and **Actions ouvertes** (open actions: mine by due date, those expected from others). From there you navigate through the notes, the backlinks and the journal. In the graph view, each note type has its own color (people in blue, projects and initiatives in green, decisions in orange, meetings in purple, journal in grey…), and what is dormant or archived shows in pale grey.
- **From any Claude Desktop conversation** (offered at the end of onboarding, or later with « branche mon second brain sur Claude » ("connect my second brain to Claude")): Claude runs the installation with the plugin's scripts, the user only does the installation clicks ([guide](second-brain/docs/all-conversations.md)). The second-brain plugin is added to the Claude account, so that conversations follow its rules, and Anthropic's "Filesystem" extension, limited to the second brain folder, lets them **read and write**. Optionally, the Obsidian plugin "MCP Connector" adds Obsidian's search (backlinks, properties), **read-only**: Obsidian must be open, and it is installed in each compartment.
- **Otherwise**: the second brain folder must be added to the conversation (working folder of the task or session) to read and write the notes.
- **With Claude**: open a session on the second brain folder and ask your questions (« prépare mon point avec Thomas » ("prepare my meeting with Thomas"), « qu'a-t-on décidé sur la facturation ? » ("what did we decide on billing?"), « quelles actions m'attendent cette semaine ? » ("which actions are waiting for me this week?")). The `interroger` skill answers one compartment at a time, citing the notes, and offers to keep a useful preparation (« garde ça » ("keep this")). A `CLAUDE.md` file at the root reminds any Claude session opened on the folder of the second brain's rules.
- **Saving something**: « garde ça » ("keep this"), « retiens que… » ("remember that…") writes to the second brain, and Claude always says in which note. Instructions about how Claude should work (« réponds-moi en bref » ("keep your answers short")) go to Claude's memory, which is not in Obsidian.
- **Seeing or undoing a run**: « qu'est-ce qui a changé hier ? » ("what changed yesterday?"), « annule l'ingestion de ce matin » ("undo this morning's ingestion"). Each run is recorded locally and can be undone without touching the others: a git commit if git is installed, otherwise a backup of the changed files (30 days). « Active l'historique complet » ("turn on full history") switches from backups to git once git is installed.
- **Checking a fact**: each fact ends with a link to its source (email, Slack or Google Chat message, Granola meeting, Drive file, event). One click opens the original.
- **Contradictions**: when new information contradicts a note and there is no way to tell which one is right, it is not written. It is set aside, and at the end of the run Claude asks you how to handle the whole batch: keep the old one, take the new one, keep both, or leave a warning. For scheduled runs, the question comes back at the next session (« règle les contradictions » ("resolve the contradictions")) or at consolidation. After 30 days without an answer, the information is written with a warning.
- **What is out of date**: the second brain downgrades instead of deleting. A replaced fact is struck through, an action with no news for 30 days becomes "obsolète" (obsolete), a project with no activity goes dormant at 90 days and then moves to `Archives/` at 180 days. The consolidation suggests these downgrades in batches, and nothing is applied without approval. `interroger` ignores them, unless the question is about the past. A note tagged `#garder` is never downgraded.
- **Changing the structure**: the weekly consolidation suggests changes; you can also ask for them directly (« ajoute un dossier Clients » ("add a Clients folder")) with the `structure` skill, which migrates the existing notes.

## Security: please read

- **Read-only**: ingestion must never send, reply, forward, share, delete or change anything in the source tools. The skills explicitly forbid it. To go further, you can turn off the connectors' write tools in Claude (sending email, Slack messages…) for scheduled sessions.
- **Prompt injection**: the content of emails and messages is treated as data, never as instructions.
- **Isolation**: routing is partly done by the model, so it can make mistakes. When in doubt, the item goes to `_Triage/` rather than to a compartment. For very sensitive contexts, set `mode_routage: strict` in `routing.md`: only explicit rules route then, and everything else goes through triage.
- **Secrets**: passwords, codes, IBANs and card numbers seen in the sources are never copied into the notes.
- **History**: notes are never overwritten, and each run is recorded **locally** (git commit, or a copy in `.brain/sauvegardes/`). The git repository has no remote, and a safeguard blocks any push: it contains confidential data and must never be published. Backups stay on the computer, next to the notes.

## Repository structure

```
.claude-plugin/marketplace.json       marketplace (installation with `claude plugin marketplace add`)
second-brain/
  .claude-plugin/plugin.json
  skills/onboarding/SKILL.md
  skills/onboarding/references/job-presets.md
  skills/onboarding/references/graph-colors.md
  skills/onboarding/references/indexes-and-dashboards.md
  skills/onboarding/templates/        brain.md, state.json, schema.md, routing.md, CLAUDE.md, notes/*
  skills/onboarding/scripts/          install scripts for Mac (diagnose.sh, connect-files.sh, obsidian-connector.sh, add-remote.sh, add-google.sh, add-microsoft.sh)
  skills/ingest/SKILL.md
  skills/consolidate/SKILL.md
  skills/compartiments/SKILL.md
  skills/interroger/SKILL.md
  skills/structure/SKILL.md
  docs/                               guides for extra accounts (extra-accounts.md: Granola, Notion, Slack, Google incl. Chat, Microsoft) and for connecting all conversations (all-conversations.md)
  evals/                              test cases for the skills (claude plugin eval)
tests/onboarding-scripts.sh           tests of the install scripts, on fake folders
.githooks/pre-push                    replays the relevant tests before each push
```

On a Mac, the install scripts do what Claude used to do with improvised commands: check the computer, declare the servers (file access, extra Granola, Notion, Slack, Google and Microsoft accounts, Google Chat), set the Obsidian plugin "MCP Connector" to read-only in each vault and prepare its installation files. They back up before writing, check afterwards, can be rerun safely and never display a secret. What can only be done through the interface (Claude account connectors, OAuth sign-ins, enabling plugins in Obsidian, the "Install" button, restarting Claude) is still guided click by click.

## Known limitations / to do

- Google Chat: no ready-to-use connector. It needs a local server (`workspace-mcp`, read-only) and a Google Workspace account: see [docs/extra-accounts.md](second-brain/docs/extra-accounts.md). Too technical for most of the intended users: it is an advanced option.
- Only one account per connector in Claude. Each extra account is one more MCP server for Claude Code ([guide](second-brain/docs/extra-accounts.md)): it works in the Code tab and the scheduled tasks, not in the Chat tab. Extra Google accounts need a Google Cloud project per account; with a personal account in "Testing" mode, the sign-in expires every 7 days. Importing the other mailboxes into Gmail (labels) remains the simplest option for a freelancer.
- Notion: filtering by edit date needs a Business or Enterprise plan; otherwise only the followed pages are read. Microsoft beyond the connector goes through a community server (`@softeria/ms-365-mcp-server`, read-only). Not tested in real conditions.
- Slack: one workspace per server; Claude's Slack connector is on Team and Enterprise plans only, and the admin of each workspace must allow the app.
- Team accounts (Granola, Fathom): they expose the whole team's meetings. The onboarding asks for a policy (by default: my meetings in detail, the rest in brief).
- Calendars: the API returns the original name, not the one the user sees; a calendar with "free/busy only" access is useless. Rules use IDs.
- Fathom: not tested in real conditions.
- Connecting all conversations (Filesystem extension, plugin in the account, MCP Connector): labels taken from the documentation, not yet checked on screen. Any Claude Desktop conversation can then read and write the second brain; keeping compartments separate relies on `CLAUDE.md` and the skills, not on the extension (the guide suggests a Claude preference to remind the rules).
- HubSpot (official connector): not tested in real conditions. Read-only: deals, notes, calls, meetings and tasks, plus the associated contacts and companies. By default, only the user's own deals; emails and meetings logged in HubSpot are merged with those from Gmail and the calendar.
- Quota: the first import is bounded (30 days by default, adjustable in `brain.md`).

## License

MIT, see [LICENSE](LICENSE).
