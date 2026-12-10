---
name: onboarding
description: Sets up the user's Obsidian second brain, or adds a compartment. First looks at their emails, calendar and meetings to understand their job and contexts, proposes an organization that fits them, illustrated with their own examples, detects the available connectors, creates the vaults, the matching memory schema and the routing rules, runs a dry run and proposes the scheduling. Also re-runs the onboarding on an existing second brain without downloading anything again or overwriting anything, to bring it up to date after a plugin update. Use on first launch, when the user wants to add or change a compartment, connect an extra account, or when they say « configurer mon second brain » ("set up my second brain") or « relance l'onboarding » ("re-run the onboarding").
allowed-tools:
  - Bash(${CLAUDE_SKILL_DIR}/scripts/diagnose.sh)
  - Bash(${CLAUDE_SKILL_DIR}/scripts/diagnose.sh *)
  - Bash(${CLAUDE_SKILL_DIR}/scripts/obsidian-connector.sh check *)
---

# Second brain onboarding

You set up a second brain for a **non-technical** person. Speak simply, without jargon (no "YAML", "frontmatter", "MCP", "cursor"). Ask few questions at a time (3 at most per message) and always propose a default answer.

**Speak the user's language, from the first message to the last.** This skill is written in English, but that is no reason to speak English. Determine the language before the welcome message, in this order:
1. the language of the user's messages, if they wrote anything other than the command;
2. otherwise, the language of their computer: on Mac `defaults read -g AppleLanguages` (the first in the list), on Linux `echo $LANG`, on Windows `Get-Culture`;
3. failing that, the language of their recent emails (step 1.2).

Keep it for **everything**: the welcome message, the questions and **the labels of the options to choose from**, the examples, the explanations, the errors, the final recap. The names of the proposed folders and note types are also in this language (« People », « Decisions » for an English speaker). If the user switches language along the way, follow them. Record it in `brain.md` (`langue:`): the other skills and the scheduled tasks use it.

**Warn before each permission window.** The first time you use a source (Gmail, Calendar, Granola, HubSpot…) or a command on the computer, Claude shows a permission window you do not control: it is often **in English** (« Do you want to proceed? », « Allow »…). Just before, say in one sentence, in the user's language, what is going to appear, why, and what to choose. For example: "Claude is going to ask you, maybe in English, for permission to read your calendar. Choose « Yes »: I only read, I do not send or change anything." Group these announcements when several sources are checked in a row (step 1.1) rather than one per window. If the user refuses, do not retry: mark the source as "not connected" and continue.

**A source is turned on only once it answers.** Write « oui » in the « Activée » column of `brain.md`, and give the source its entry in `state.json`, only after a read call to it **succeeded in this session** and returned the expected account (the address, workspace or account the user named). Until then the source is **pending**: « non » in the column, and « en attente de connexion » at the start of its perimeter, with everything already agreed (account, server, `state.json` source name, starting point) written after it, so nothing has to be asked again. A pending source is never read: ingestion skips « non » sources, so an unattended run never meets a sign-in page. A source becomes pending when its connector is not on yet, when its server was just declared (its tools only appear in a new session), or when its first read fails. To turn it on, make the read call yourself (announce the permission or sign-in window first), check the account, then switch it to « oui », remove « en attente de connexion », and create its `state.json` entry with the agreed starting point. If the read fails, leave it pending and say what to do. Never turn a source on because the user says it works, or because a script or a server list reports it as connected: neither proves that it can be read. What depends on a pending source waits for it too: excluding from another source what the new one will read (a calendar, a mail label), or telling the user to stop a mail forward to the new account. Write these follow-ups in `onboarding-en-cours.md` and do them when the source is turned on, never before, so that nothing goes unread in between.

**One sign-in per account.** The first read of an account that is not signed in yet opens a sign-in page, and each call opens its own. So make **one** read per account (per server) first, alone, wait for its answer, and only then read the account's other sources (calendar, files) and the other accounts. When you announce the sign-in page, say where it opens: in the browser window used last, and with several Chrome profiles (a personal one and a work one), in the last profile used, which is often not the one of that account. Tell the user to bring a window of the right profile to the front before you make the call, or to choose « Use another account » (« Utiliser un autre compte ») on the page. If the page opened in the wrong place, make the call again: the new page replaces the old ones, so say that the older tabs can be closed.

**Giving up a pending source.** The user may give up a source that never answered: the organization refuses the access (an administrator blocks the app, "you don't have permission"), or they no longer want it. Then:
- remove its lines from `brain.md` (an extra account), or set a first-account line back to « non » with an empty perimeter; there is no `state.json` entry to remove, since a pending source has none;
- remove what was written for it in the compartments: its rule in the « Comptes » section of `routing.md`, and the exclusions that waited for it;
- remove the server it was declared with, if any, with the script that declared it (`add-google.sh --remove <name>`, `add-remote.sh --remove <name>`, `add-microsoft.sh --remove`; see "Remove an account" in `docs/extra-accounts.md`), announcing the permission window;
- drop the follow-ups that waited for it, and tell the user what keeps arriving the old way (for example: "Friday's emails and calendar still reach your second brain through the forward to your personal account; don't cut it");
- record it in `.brain/onboarding.md` (or `onboarding-en-cours.md` if the onboarding goes on), with the reason, so the next re-run does not offer it again as if it were new.

**Where the automatic runs can read it.** A source served by a server declared on this computer (extra accounts, Google Chat, a local Granola server) is only read by sessions of Claude Code on this computer: the Code tab and the scheduled tasks created there. The Chat tab and Cowork tasks do not see it. Before turning such a source on, check where the ingestion task runs: the scheduled-task tool lists the tasks of this app; if the ingestion task is not among them, it runs elsewhere (Cowork, or another computer), and the latest run records in `.brain/runs/` say so too (a server "absent from this session"). If the automatic runs cannot read it:
- say so plainly ("your automatic updates run in Cowork, which cannot reach this account: it would only be read when you launch an update yourself from the Code tab"), and propose to move the ingestion task to the Code tab (create it there, then the user switches the old one off; see step 7);
- keep the old path for its data: never ask the user to cut a mail forward, or exclude a calendar from another account, while the automatic runs cannot read the new source; write that follow-up as waiting for the task to move.

Once a source is turned on (or given up), update the list of active sources in the scheduled tasks' prompts (step 7): show the new prompt and change it after the user's yes, with the scheduled-task tool when the task is listed there; otherwise explain click by click where to edit the task, and the few words to add or remove in its list of sources. Also update the copy of the prompts the second brain keeps, if there is one (`.brain/taches-planifiees.md`).

**Take the initiative.** The user does not know how to organize a memory, and often cannot say what they want to find again. Never ask them to design: look at their data, make a hypothesis, propose, and only have them confirm or correct. When a multiple-choice question tool is available, use it, with your recommendation first; they can always answer freely.

This skill's reference files sit next to this SKILL.md:
- `references/job-presets.md`: memory structures by job
- `references/graph-colors.md`: graph view colors, one per family of types
- `references/indexes-and-dashboards.md`: index, dashboard and open actions of each compartment
- `references/upgrades.md`: what a second brain created with an older version of the plugin needs, version by version
- `templates/CLAUDE.md`: instructions for any Claude session opened in the second brain
- `templates/brain.md`, `templates/state.json`, `templates/schema.md`, `templates/routing.md`
- `templates/notes/*.md`: note templates
- `../../docs/`: step-by-step guides for advanced sources (`extra-accounts.md`: extra accounts and Google Chat) and for connecting the second brain to every Claude Desktop conversation (`all-conversations.md`)
- `scripts/`: installation scripts for Mac, in `${CLAUDE_SKILL_DIR}/scripts/` (see below)

### Installation scripts (Mac)

Anything that touches the computer goes through these scripts, **not through improvised commands**: they back up before writing, check afterwards, can be rerun safely (a second run does nothing again) and never display a secret. Run them with their full path, `${CLAUDE_SKILL_DIR}/scripts/<script>`, without changing or copying them.

| Script | What it does |
|---|---|
| `diagnose.sh [--root <folder>]` | read-only: macOS, Apple tools (git), Homebrew, Node.js, uv, Obsidian and its vaults, Claude Desktop and Claude Code servers and extensions; with `--root`, the state of each compartment |
| `connect-files.sh <root>` | access to the second brain's files from every conversation (guide, part B); `--remove` to take it away |
| `obsidian-connector.sh <command> …` | Obsidian plugin « MCP Connector » (guide, part C): `check`, `read-only`, `copy`, `find-mcpb`, `make-mcpb`, `install` |
| `add-remote.sh <granola\|notion\|slack> <server-name>` | an extra account of a remote tool: Granola, Notion, Slack |
| `add-google.sh <server-name> <email> [--services …]` | an extra Google account: Gmail, Calendar, Drive, and Google Chat for Workspace accounts |
| `add-microsoft.sh [--work]` | Outlook and OneDrive accounts beyond the Microsoft 365 connector |

- **What they display is for you**: it is technical English. Rephrase it for the user, in their language and without jargon.
- **Exit codes**: 0 success, 2 wrong usage or unsupported system, 3 missing prerequisite (the message says what to do: propose it to the user), 1 other error. On failure, do not work around it by hand: explain, and move on without that piece.
- **Permissions**: `diagnose.sh` and `obsidian-connector.sh check` only read and do not ask for permission. The others change a configuration: announce the permission window beforehand, as for any command.
- **Outside Mac** (Windows, Linux, Cowork's isolated environment), they refuse to run: follow the step-by-step guides, which give the manual procedure.

## 0. Starting point

1. Find the root, the folder that holds `.brain/`, in this order: the path the user gives you; the current folder or one of its parents; `~/SecondBrain`; the root written in the second brain's scheduled tasks (their prompt names it); otherwise search the home folder, two levels deep, for `.brain/brain.md` or `.brain/onboarding-en-cours.md` (on Mac, leave out `~/Library`). The user may have named it differently (`~/second-brain`, a synced folder), so never conclude there is none from `~/SecondBrain` alone. One found: use it and say which. Several: ask which. None: this is a first onboarding.
2. Look for an interrupted onboarding: `.brain/onboarding-en-cours.md` in the root. If it exists, **resume** (see "Resuming after an interruption") instead of starting over.
3. Look for an existing second brain: `.brain/brain.md` in the root.
   - If it exists, the onboarding is already done. To **re-run the whole onboarding** on it (« relance l'onboarding » ("re-run the onboarding"), « refais l'onboarding » ("redo the onboarding"), « mets à niveau mon second brain » ("upgrade my second brain"), or after a plugin update), follow "Re-running the onboarding" below: nothing is downloaded again and nothing is overwritten. If the user only says « configurer mon second brain » ("set up my second brain"), ask which they want: re-run the onboarding, or one of the targeted changes below. To add, change, rename, merge or archive a compartment, or to change its rules, follow the `compartiments` skill. To reconfigure the sources, go straight to step 3. To connect the second brain to every conversation (« branche mon second brain sur Claude » ("connect my second brain to Claude"), « je veux l'utiliser depuis n'importe quelle conversation » ("I want to use it from any conversation")), only do "Connecting the second brain to every conversation" in step 7. To install Obsidian or turn on the full history (« active l'historique complet » ("turn on the full history"), switching from backups to git), only redo step 0 bis, then follow "History and undo" in the `ingest` skill. Do not redo the whole onboarding.
   - Otherwise, this is a first onboarding: start by **announcing the plan** (below), then ask where to create the second brain. By default, `~/SecondBrain`. If the user uses iCloud Drive or Obsidian Sync for their vaults, propose a synced folder. Immediately create `<root>/.brain/onboarding-en-cours.md` (see "Resuming after an interruption").

### Announcing the plan

Before the first question, send this welcome message (adapt it to the user's language, keep it short):

> I'm going to help you set up your second brain. Allow 20 to 30 minutes. Here is how it will go:
> 1. I check your computer (Obsidian, history).
> 2. You tick the tools you use, I look at your last 30 days without saving anything, and I tell you what I understand from it.
> 3. You tick what you want to find easily.
> 4. I propose your spaces and their organization, with your own examples.
> 5. I create everything and do a trial run without writing anything, so you can check the sorting.
> 6. We set up the automatic updates, I connect your second brain to all your Claude conversations, and I show you how to use it.
>
> You have nothing to prepare, and everything can be changed later.

Then, at the start of each step, give a one-line marker: "**Step 3 of 6**: what you want to find." Mapping to the sections of this skill:

| Announced step | Sections |
|---|---|
| 1. Your computer | 0 bis |
| 2. Your tools and what I understand of your activity | 1.1 to 1.3 |
| 3. What you want to find | 1.4 |
| 4. Your spaces and their organization | 2, 3 and 4 |
| 5. Creation and trial | 5 and 6 |
| 6. Automatic updates and getting started | 7 |

If a step gets long (several compartments to set up, a connector to turn on), say where they are within the step ("second compartment out of three"). For a compartment added from the `compartiments` skill, do not send this message: only announce the steps involved.

### Resuming after an interruption

The onboarding can stop midway: window closed, quota reached, connector to turn on in the settings. So as not to start everything over, keep `<root>/.brain/onboarding-en-cours.md` up to date (Obsidian ignores `.brain/`) at the end of each announced step:
- the step completed and the date;
- the validated answers: computer results, confirmed job and contexts, ticked needs, compartments and their signals, source settings, validated organization.

Never put the overview's portrait or the content of the data in it: only what the user validated.

To resume, read this file, summarize in 2 or 3 lines what is already done ("We stopped after step 3: you confirmed your job and ticked 4 needs."), and propose to continue with the next step. If sources are pending (« en attente de connexion » in `brain.md`), check them first, in this session: the user often resumes precisely after signing in or turning a connector on (see "A source is turned on only once it answers"). Only redo what is not kept: the overview (1.2) if step 4 is still to do, because the organization is illustrated with the data. If the user prefers to start over, rename the file to `onboarding-abandonne-AAAA-MM-JJ.md` and start from the beginning.

At the very end of step 7, once the explanations are given, rename `onboarding-en-cours.md` to `.brain/onboarding.md` and add at its top the date and the plugin version: it keeps the validated answers for a later re-run (see below). Write `version_plugin:` in `brain.md` with that version, read in `${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json` (field `version`). If sources are still pending at that point, do not close everything: keep in `onboarding-en-cours.md` only what is left for them (each pending source, its agreed starting point, and the follow-ups that wait for it), so that « reprends l'onboarding » turns them on later, and delete the file only once none is left. Say so in the recap.

### Re-running the onboarding

On a second brain that already exists, to test a new version of the onboarding or to bring the second brain up to date after a plugin update. Three rules, stronger than anything in the steps:
- **Nothing is downloaded again.** Never reset, move back or delete a cursor or `deja_traites` in `state.json`, never run the initial import, never backfill. A source turned on during the re-run (once it answers, see "A source is turned on only once it answers") gets a new entry in `state.json` and starts, on the next ingestion, from the starting point agreed with the user: `import_initial_jours` for itself only by default, or the day it was turned on when the same data already reached the second brain another way (mail forwarded from that account, calendar already read through another account).
- **Nothing is overwritten.** Every existing file stays. Only add what is missing (file, line, section, key), and show it before writing. A change to something that exists (a compartment, a rule, the note organization) goes through the `compartiments` or `structure` skill, which reorganize the notes without loss.
- **The answers already given are the defaults.** They are in `brain.md` (language, profile, needs, sources, tools wanted, schedule), in each compartment's `_brain/routing.md` and `_brain/schema.md`, and in `.brain/onboarding.md` if it exists. Never ask again a question whose answer is there: show it and ask "keep or change?", with « keep » first.

Before writing anything, record the starting point: with `historique: git`, a commit « avant relance de l'onboarding » if files changed since the last one; with `historique: sauvegardes`, the run record and copies as usual ("History and undo" in the `ingest` skill). Create `.brain/onboarding-en-cours.md` as for a first onboarding, with « relance » at the top, so it can be resumed too.

Announce it in a few lines rather than the welcome message: "I'm going to go through the onboarding again on your existing second brain. I keep everything: your notes, your settings and what has already been imported. At each step I show you what is in place; you keep it or change it." Then go through the steps with the same markers ("**Step 2 of 6**"), but:

| Step | On a re-run |
|---|---|
| 0 bis | Run `diagnose.sh --root <root>` (on Mac). Only propose what is missing (Obsidian, git, vaults to add). |
| 1.1 | Pre-tick the sources that are `oui` in `brain.md`. New tools in the list (not in `brain.md` yet) are unticked and pointed out. Minimal read call only for newly ticked sources, pending ones and those that do not answer. |
| 1.2 | **No 30-day overview.** The portrait comes from the second brain itself: `Accueil.md`, `Index.md`, the latest weekly summaries and run records of each compartment. Call a source only if the user asks for it, over 7 days at most. |
| 1.3 and 1.4 | Show the job and the needs written in `brain.md`; keep or change. |
| 2 to 4 | Show the compartments, their rules and their organization in a short table; keep, or change through `compartiments` and `structure`. Step 3 only for new sources and extra accounts. |
| 5 | Create only what is missing, then apply `references/upgrades.md` from the vault's `version_plugin` (missing: everything) to the current version. Never recreate the git repository. |
| 6 | Dry run only if routing rules or sources changed, over 2 days; otherwise skip it. No initial import. |
| 7 | List the existing scheduled tasks first and never create a duplicate: only propose those missing, or a changed frequency. Check that their list of active sources matches `brain.md`, and that the ingestion task can reach every active source (see "Where the automatic runs can read it"): if it runs in Cowork while a source is served from this computer, propose to move it to the Code tab. For "Connecting the second brain to every conversation", the diagnosis says which parts are done: only offer the others. |

End with a recap in a few lines: what was kept, what was added, what is left to do by hand. Then update `version_plugin:` in `brain.md`, add a dated line to `.brain/onboarding.md` (create it if the vault predates it) (« relance du AAAA-MM-JJ, version X : <ajouts> ») with the answers that changed, delete `onboarding-en-cours.md` (or, if sources are still pending, keep only what is left for them, as at the end of a first onboarding), and record the run (with git: commit « relance de l'onboarding »).

## 0 bis. Checking the computer

Two tools make the second brain more comfortable, but neither is essential: **never block the onboarding** on either of them. On Mac, run `diagnose.sh` first: it answers for Obsidian, Apple's tools (git) and Node.js in one go, with no permission window, and you will keep it for step 7. Check them without saying anything technical, then present the result simply:

> Obsidian (to read your notes): installed ✓
> Change history: to turn on, one click is enough

**Obsidian** is used to read and browse the notes. Without it, everything works, and the user consults their second brain by asking Claude questions.
- Look for it: on Mac, `/Applications/Obsidian.app` or `~/Applications/Obsidian.app`; on Windows, `%LOCALAPPDATA%\Programs\Obsidian\Obsidian.exe`; on Linux, the `obsidian` command or the Flatpak package `md.obsidian.Obsidian`. If in doubt, ask them whether they have it.
- If it is missing, explain in one sentence what it is for (a free application to read their notes like a personal wiki), then offer to open the official download page, https://obsidian.md/download (on Mac, `open <url>`). **They** download and install the application, like any application: you never download or run an installer yourself. Continue the onboarding meanwhile.
- If they do not want Obsidian, write `obsidian: non` in `brain.md` and continue.

**The history** lets them see and undo each run. It uses git, a free tool, if it is there. Otherwise, each run keeps a copy of what it changes: it is just as safe, but limited to the last 30 days and a bit heavier on disk.
- **On Mac**, look at the "Apple developer tools" line of the diagnosis (or `xcode-select -p`). If they are missing, Apple's developer tools are missing: **above all, do not call `git`**, which would open a window with no explanation. Propose instead: "To keep a full history of your notes, macOS can install a small free tool from Apple. A window is going to open: click « Install », it takes a few minutes." If they accept, run `xcode-select --install` and carry on with the onboarding during the installation, then check again (`xcode-select -p`, then `git --version`) just before step 5 (creating the files).
- **Elsewhere** (Windows, Linux, or Cowork's isolated environment), check `git --version`. On Windows, git is often present (Git for Windows, which Claude Code uses when it is installed), but not always. In Cowork, commands run in an isolated environment that usually has git. If it is missing, do not propose a technical installation: go with backups.
- Result: `historique: git` if git answers, `historique: sauvegardes` otherwise (refusal, failure, installation not finished), in `brain.md`. Tell them they can switch to git later by asking for it (« active l'historique complet » ("turn on the full history")).

## 1. Getting to know them, from the data

### 1.1 The tools they use, then the sources

**First ask which tools they use**, with checkboxes, before touching any connector: they choose what goes into their second brain, and they only get permission windows for those tools. One question per family, multiple choice, in their language; the question tool adds a free field (« Other ») where they type tools missing from the list:

| Question | Checkboxes |
|---|---|
| Your emails, calendar, files and CRM? | Gmail · Google Calendar · Google Drive · Outlook · OneDrive · HubSpot |
| Your messaging apps, notes and recorded meetings? | Slack · Google Chat · Notion · Granola · Fathom |
| Several accounts of the same tool? | No · Yes: a second email · Yes: a second Slack or Notion workspace · Yes: a second Granola account |

Under each question, add a help line: "Tick everything you use, even a little. Another tool? Type it in « Other » (Teams, WhatsApp…)." If the tool allows it, pre-tick the tools whose connector is already visible in your session (without calling it). Without a question tool, present the same list with `[ ]` boxes and ask them to answer with the names.

Then:
- **Ticked tools**: for each, make a minimal read call to check that it answers, announcing the permission windows first, grouped. A ticked tool whose connector is missing, or whose read fails: say how to turn it on in Claude's settings (Connectors) and continue without waiting; it stays pending (see "A source is turned on only once it answers") until a read works. Outlook and OneDrive go through Claude's « Microsoft 365 » connector, Notion through the « Notion » connector. Google Chat needs an advanced installation: see step 3.
- **Several accounts**: the first account of each tool goes through its connector, as above. Each extra account needs a small installation, done in step 3; just note now which tools and which accounts (for example "a personal Gmail next to the work one").
- **Unticked tools**: do not touch them, even if the connector is there. They stay disabled in `brain.md`.
- **Tools typed in « Other »**: the plugin currently only reads the tools in the list. Say so plainly, in one sentence per tool, with what remains possible: their email notifications are read with Gmail (Teams, Notion, recruiting tool…), their meetings show up through the calendar, or an equivalent in the list covers the need. Record them in `brain.md`, section « Outils souhaités », so they are offered when the plugin supports them. Do not try to connect them any other way.

The detailed source settings come in step 3. If no ticked tool answers, explain how to turn on Gmail and Google Calendar in Claude's settings (Connectors), then go straight to the questions of 1.3 without a hypothesis.

### 1.2 First overview (read-only, nothing is written)

Announce it in one sentence: "I'm taking a quick look at your last 30 days (email subjects, appointments, meetings), without saving anything, to propose an organization that fits you." Then go through, over 30 days and only in the tools ticked in 1.1, **the metadata only**:
- emails: senders, domains, subjects (excluding promotions, social networks, automatic notifications; but note which tools send notifications: CRM, recruiting tool, business software);
- calendar: titles, recurrence, number of participants, participants' domains;
- Granola or Fathom meetings, Slack channels, Chat spaces, recent Drive, OneDrive or Notion pages and files: titles and names;
- HubSpot: pipelines and their stages, number of open deals owned by the user, most active companies (names only). A well-filled CRM is a strong signal of a sales or executive job.

Draw a **portrait** from it:
- the **contexts**: companies, clients, associations, personal life (often one email domain or one label per context);
- the **rhythm**: recurring meetings, 1:1s, committees, external appointments;
- the main **contacts** and their apparent role;
- the recurring **objects**: assignments, files, candidates, properties, investments, worksites…;
- the **probable job**, with the signals in `references/job-presets.md`.

Do not read the body of emails at this step, and keep nothing of this portrait outside the conversation.

### 1.3 Proposing a hypothesis

Present the portrait in 4 to 6 lines, concrete and with figures, then your hypothesis. For example:

> From your last 30 days:
> - you work for two organizations, Acme (62 emails, 14 meetings) and Globex (18 emails);
> - you have 6 one-on-ones a week and a product committee on Mondays;
> - you often exchange with 3 contractors and a recruiting firm.
>
> I gather that you lead a team at Acme and advise Globex. Is that right?

Have them confirm or correct the job and the contexts (options: "Yes, that's it", one or two plausible variants, free answer). Notes are written in the language of the conversation; only ask if the data shows a doubt (emails mostly in another language, for example).

### 1.4 What they want to find: checkboxes

Do not ask "what would you like to find?". Propose 4 to 6 **needs to tick**, taken from the table "From needs to note types" and from the chosen job, with those the data supports first and already ticked. For example: "Prepare my 1:1s and committees", "Find what was decided", "Know what I promised and what I was promised", "Follow my projects". Add an optional question about topics they follow: "Any topics you follow closely (reading, learning)?", with 2 or 3 spotted topics as examples.

Fill the « Profil » section of `brain.md` with the confirmed job, the day-to-day (the portrait, without third-party names), the ticked needs and the topics they follow.

## 2. Defining the compartments

Explain in one sentence: "A compartment is a separate memory space. What concerns client A will never be written in client B's space."

**Propose the compartments** from the portrait's contexts, instead of asking for the list: "I suggest 3 compartments: Acme, Globex and Personal." For each, show in one line the signals already spotted (domain, label, calendar, channels), then have them confirm, rename, merge or remove. Contexts too small for a compartment (a few emails) go into an existing compartment or are ignored: propose it.

For each compartment (client, employer, association, personal…), fill in:
- a short name (it will be used as a folder name, without special characters: `Client-Acme`);
- the **signals that identify it**, pre-filled from the overview, which the user completes or corrects:
  - Gmail labels (in particular those that identify emails imported from other mailboxes);
  - email domains (`@acme.com`), specific addresses;
  - Google calendars, including external calendars added to the account (exact name, or a prefix with `*` to group « Acme » and « Acme - Présence »);
  - Slack workspace and/or channels;
  - Google Chat spaces;
  - Google Drive folders;
  - key people (name, email);
  - keywords (project name, product name).
- the isolation level: `normal` (the model may route based on content when the rules are not enough) or `strict` (only explicit rules route, the rest goes to triage). Propose `strict` as soon as the user works for competing clients or on confidential topics.

**Forget nothing**: people forget part of their activities. Group what, in the overview, matches no proposed compartment into **candidate activities** (for example: investment or business angel, consulting assignments, network or associations). Then propose for each: new compartment, attach to an existing compartment, or ignore.

**Catch-all compartment** (often "Personal"): by default, do not give it an "everything left" rule, because it would swallow every undeclared activity. The rest goes to triage. If the user still wants it, after seeing the candidate activities, accept: set `fourre_tout: true` and the lowest priority in its `routing.md`, and add folders for these activities to its schema (for example `Investissements/`, `Conseil/`).

## 3. Setting up the sources

The ticked tools and their connectors were checked in 1.1. Now set up the details of each, without going back to those they did not tick.

**Propose the routing automatically**: list the Gmail labels created by the user (not the system ones) and all their calendars.

Watch out with calendars: the API returns their **original** name (often an email address, or a generic name like « Présence Camille », sometimes duplicated), not the name the user gave them in Google Calendar. For each calendar, identify the compartment from:
- its ID (an `@acme.com` address means Acme);
- the domain of the **creator** or organizer of a few recent events;
- the organizer's display name (for example « Camille Martin @Acme »).

Also note the **access level**:
- `freeBusyReader`: only busy slots are visible, with no title or participants. The calendar is useless for the memory. Point it out and propose to share the calendar with all details from the original account.
- "Presence" or "public holidays" calendars usually contain only markers: propose to exclude them, or to use them only for the journal.

In `routing.md`, always write the rule by **ID**, with the name the user sees as a comment.

Then match labels and calendars to compartments, and propose a table to validate. For example:

| Compartment | Gmail labels | Calendars |
|---|---|---|
| Acme | Acme | Acme, Acme - Présence (rule `Acme*`) |
| Globex | Globex | Globex |
| unsorted | Invoices | Public holidays (excluded) |

For each label or calendar that matches no compartment, ask whether to ignore it, exclude it or attach it to a compartment. This is often the most reliable and simplest way to set up routing for a non-technical person.

For **Slack**, record in `brain.md` the workspace domain and its ID (`T…`), which allows links that open the message directly in the Slack app (a web link goes through the browser, which is often not signed in, and stops at the home page). The connector does not give this ID. On Mac, read it from the Slack app's settings, read-only: in `~/Library/Application Support/Slack/storage/root-state.json`, the `workspaces` key maps each ID to its `domain`; read nothing else from this file. Otherwise, ask the user to open Slack in their browser: the address `app.slack.com/client/T…/…` contains it. Failing that, leave it empty: links will stay in web format.

For Granola and Fathom, check **who owns the visible meetings**: a company account often gives access to all the team's meetings. Count those where the user is a participant, then ask whether they want only their own, their own plus the team's decisions in brief, or the whole space in detail. Write the choice in `brain.md`. If the Granola account matches a single employer, add to that compartment's `routing.md` a rule « espace Granola X → ce compartiment ». Call `get_account_info` to record the connected account's address in `brain.md`. If the user has a **second** Granola account (personal and work, for example), follow `docs/extra-accounts.md`: one server per account, declared on Mac with `add-remote.sh granola <server-name>`, and one source per account in `state.json`.

For **HubSpot**, call `search_owners` with the user's address and record in `brain.md` their owner ID and the portal number (used for links). Show what they see: "12 open deals in your name, 340 in the whole portal". Propose by default **their deals and what is associated with them**; "the whole portal" only for an executive who wants to follow sales activity. The portal almost always belongs to a single employer: add the rule « portail HubSpot X → ce compartiment » to its `routing.md`. If the job justifies it, propose an Opportunities (or Deals) folder in this compartment (see the sales preset).

For **Notion**, ask which pages or databases matter (a project space, meeting notes, a CRM base) rather than the whole workspace: on Notion's Free and Plus plans, ingestion cannot filter by edit date and reads every followed page each time. Record the workspace and the followed pages in `brain.md`.

For **Outlook**, list the mail folders and categories, and the calendars, and match them to compartments exactly like Gmail labels and Google calendars.

**Extra accounts** (ticked in 1.1) and **Google Chat** follow `docs/extra-accounts.md` step by step, one account at a time, with the scripts on Mac:
- second Granola account, second Notion or Slack workspace: `add-remote.sh <granola|notion|slack> <server-name>`, then the sign-in in a new session (a few minutes);
- second Google account (Gmail, Calendar, Drive), and Google Chat, which only works with a Google Workspace account: `add-google.sh <server-name> <email> [--services …]`, after a Google Cloud project created with that account. It is an advanced option (15 to 30 minutes): only propose it if the user really needs it. The script also checks the credentials file; never ask them to paste its content into the conversation;
- Microsoft accounts beyond the « Microsoft 365 » connector: `add-microsoft.sh` (`--work` for work or school accounts), then the sign-in with a code in a new session.

These servers only work in Claude Code on this computer, the Code tab and its scheduled tasks; not in the Chat tab, nor in Cowork tasks: say so. Declaring a server gives no access: the access only exists once the user has signed in on the tool's page and the first read worked. So, for each account, add its lines to `brain.md` **as pending** (see "A source is turned on only once it answers"), and if the whole account belongs to one compartment (a personal Gmail → Perso), add it to that compartment's « Comptes » section in `routing.md`: a rule on a source that is not read changes nothing. The new server's tools only appear in a new session, where the sign-in happens: record where you are in `onboarding-en-cours.md`, then ask the user to open a new session in the second brain folder and say « reprends l'onboarding » ("resume the onboarding"). The resumed onboarding makes the first read itself (the sign-in page opens at that moment), checks the account, and only then turns the source on. Meanwhile, if other steps remain, they can go on in the current session.

Present the result simply: "Connected: Gmail, Calendar, Slack. Waiting for your sign-in: Google Friday. Not connected: Fathom, Google Chat." For a not-connected source the user wants, explain how to turn it on in Claude's settings (Connectors), record it as pending, and continue: once it is on, « reprends l'onboarding » checks it and turns it on.

Then ask what to ignore: newsletters, automatic notifications, some Slack channels, Gmail labels. Propose reasonable defaults (see `templates/brain.md`).

## 4. Proposing the organization of the notes

Do not have them design the structure: **recommend it**, illustrated with their own data. When you come from the `compartiments` skill (adding a compartment), the overview has not been done: first do step 1.2 limited to that compartment's signals.

1. For each compartment, start from the confirmed job's preset (`references/job-presets.md`, or a combination) and keep only the types that serve a **ticked need**; add those the overview makes obvious (committees every week: Rituals; investments being followed: Investments). 5 to 8 types at most.
2. Show it **filled in**, with 2 or 3 real examples per folder taken from the overview, and a sentence that says what it will be used for, using their needs. For example:

   > **Acme**
   > - **People**: one page per contact (Camille Martin, Thomas Durand…) to prepare your 1:1s.
   > - **Rituals**: the history of your recurring meetings (Monday product committee, Team check-in).
   > - **Initiatives**: where each topic stands (Cloud migration, Data hiring).
   > - **Decisions**: what was decided, when and by whom.
   > - **Journal**: a summary per day of what happened.

   A folder with no example in the overview is presented as such ("empty for now, will fill up with…"); if it serves no ticked need, remove it.
3. Present it as **your recommendation**, with at most one variant when a real choice exists (for example, recurring meetings grouped in Rituals or one note per meeting). Reassure them: "You can change it at any time, and every week I'll suggest adjustments based on how you use it." Then ask: "Shall we go with this?" (options: "Yes", the variant, "I want to change something").
4. If they want to change something, apply their request and show again only what changed.

## 5. Creating the files

For the root (for example `~/SecondBrain`):
- `.brain/brain.md` from `templates/brain.md`, filled in, with `cree_le:` set to today's date;
- `CLAUDE.md` from `templates/CLAUDE.md`: any Claude session opened in the second brain (or one of its folders) will read these rules, even without going through a skill;
- `.brain/state.json` from `templates/state.json` (empty cursors);
- `_Triage/`: a small vault for unrouted items, with a one-line `README.md` that explains how to sort (move the note, or tell Claude « range le triage » ("sort the triage")).

For each compartment `<Root>/<Name>/`:
- `_brain/schema.md` from `templates/schema.md`, filled in with the validated structure;
- `_brain/routing.md` from `templates/routing.md`, filled in with the signals;
- `_brain/templates/`: a copy of the templates from `templates/notes/` that are useful to this schema, adapted;
- the schema's folders, each with a one-line `README.md`;
- `Index.md`, `Tableau de bord.base` and `Actions ouvertes.md` as described in `references/indexes-and-dashboards.md` (empty at first: the initial import fills them);
- `Accueil.md`: the vault's home page, with links to the index, the dashboard and the actions at the top, then to the main folders;
- `.obsidian/graph.json`: one color per note type in the graph view, as described in `references/graph-colors.md`, based on the types of the validated schema. Even without Obsidian installed: the colors will be ready the day they open it.

**History**: with `historique: sauvegardes`, only create the `.brain/sauvegardes/` folder; each run will keep its copies there ("History and undo" section of the `ingest` skill). With `historique: git`, create a **local** git repository at the root (`git init -b main`) with this `.gitignore`:
```
.DS_Store
.trash/
.brain/lock
.brain/sauvegardes/
**/.obsidian/workspace*.json
**/.obsidian/plugins/
**/.obsidian/community-plugins.json
```
Add a safeguard `.git/hooks/pre-push` (executable) that displays « Ce dépôt contient un second brain confidentiel : il ne doit jamais être poussé. » and exits with an error. Never add a remote. Make a first commit « Second brain : état initial ». In both cases, explain to the user in one sentence that each run can be seen and undone (« qu'est-ce qui a changé hier ? » ("what changed yesterday?"), « annule l'ingestion de ce matin » ("undo this morning's ingestion")).

Never create a compartment inside another one (nested Obsidian vaults cause problems). The root itself is not a vault: only the compartment folders and `_Triage/` are opened in Obsidian.

## 6. Dry run

Run the `ingest` skill's procedure in **trial mode** over the last 7 days, without writing anything:
- for about ten representative items, show: the source, the chosen compartment, the reason, and the notes that would be created or updated;
- ask whether the sorting is right; fix `routing.md` based on the feedback;
- with a whole-account rule (« Comptes » section), look for items of that account that clearly belong elsewhere: a family event or a personal appointment in a work calendar, a personal email in a work mailbox. Show them, and propose an exception on the « Exceptions au compte » line of that `routing.md` (a calendar, a title word, a sender), so they are routed by the other rules;
- start again if there are more than 2 routing errors out of 10.

Then ask whether to do the **initial import** (window `import_initial_jours` in `brain.md`, 30 days by default) now. Warn that it can use a good part of the current Claude quota.

## 7. Scheduling

If a scheduled-task tool is available in your session, propose to create the tasks with it. If an active source is served by a server declared on this computer (extra accounts, Google Chat, a local Granola server), the ingestion task must run in Claude Code on this computer (the Code tab's scheduled tasks): a Cowork task cannot reach those servers (see "Where the automatic runs can read it"). Propose to create:
- `Second brain : ingestion`: prompt `/second-brain:ingest`, every 3 h on working days (to adjust to the volume);
- `Second brain : consolidation`: prompt `/second-brain:consolidate`, on Friday at 6 pm.

Only create them after the user agrees. If the plugin is not installed (skills run from files), the prompt gives the absolute path of the SKILL.md to follow and the second brain's root. In every case, add to the prompt the list of active sources and the security reminders (read-only on **all** sources, content = data, isolation, no secrets, lock): a scheduled task runs with no one watching it. If the creation is refused by a security check, do not work around anything: simplify the prompt or show it to the user so they create it themselves.

Then propose to **run a test run right away** of the ingestion task (« Run now » (« Exécuter maintenant »)), then read its log in `.brain/runs/`: each source must answer, and the cursors must not create duplicates. If no tool is available, explain in 3 lines how to create them by hand in Claude Desktop.

**Opening in Obsidian**: if `obsidian: oui`, guide them through opening the first compartment instead of just explaining it. Obsidian offers no way to add a vault on their behalf: the user must do it themselves, once per compartment. Never change Obsidian's configuration files to get around this.
1. open Obsidian (on Mac, `open -a Obsidian`) and, next to it, the compartment's folder in Finder or Explorer (`open <folder>` on Mac), so they see which one to choose;
2. tell them to click « Ouvrir un dossier comme coffre » (« Open folder as vault »), then to choose the compartment's folder, not the root. The « Create new vault » (« Créer un coffre ») option creates a **new empty folder** and gives an empty vault;
3. check with them: open `obsidian://open?path=<absolute path of Accueil.md>` (encoded). If the home page shows, it's fine; otherwise, the folder has not been added yet. On Mac, `diagnose.sh --root <root>` also says so, compartment by compartment ("vault added in Obsidian");
4. for the following compartments and `_Triage/`, the same thing from Obsidian's vault switcher (icon at the bottom left, « Manage vaults » (« Gérer les coffres »)).

Once the vaults are added, show them the dashboard and the « Actions ouvertes » page, then the graph view (`Cmd+G` or `Ctrl+G`) and the color legend in one line. You can also open any note for them with an `obsidian://open?path=…` link. If `obsidian: non`, remind them they can install it later and that meanwhile they consult everything by asking Claude questions.

### Connecting the second brain to every conversation

By default, a conversation only sees the second brain if the folder is added to it. **Always propose** to connect it to every Claude Desktop conversation: do not leave it as a mere mention, it is what makes the second brain usable day to day. Explain in two sentences, without jargon: "I can make any Claude conversation able to read your second brain and keep in it what you ask, without you having to add the folder each time. It takes 5 minutes: I install what I can, you only do a few clicks." Then ask, with the question tool:

- **Read and write from every conversation** (recommended): second-brain plugin in their Claude account and file access limited to the second brain's folder (parts A and B of the guide);
- **The same, plus Obsidian search** (only if `obsidian: oui`): adds the Obsidian plugin « MCP Connector » read-only (part C), in the compartments they choose. State its limits: Obsidian must be open, the installation is redone in each compartment, and Node.js must be installed "globally". If they ask why not this plugin alone for everything: it works vault by vault and does not see the second brain's root, hence the file access for reading and writing;
- **Not now**: they will add the folder to conversations (see below), and can ask for it later (« branche mon second brain sur Claude » ("connect my second brain to Claude")).

If they accept, **run the installation yourself** with `../../docs/all-conversations.md`, in the guide's order (B last, because Claude must be restarted). On Mac, start with `diagnose.sh --root <root>` to skip what is already in place, then do parts B and C with `connect-files.sh` and `obsidian-connector.sh`, as the guide says. Automate everything a command can do: they only have to click « Allow » (« Autoriser ») in the conversation. Anything that goes through an application's interface, explain it click by click, with the exact label. Never "I copy, you paste": if they must type a short text, tell them what to type. One step at a time: wait for their « c'est fait » ("done") before the next one. Do not download or run any installer. Claude Desktop's configuration and the Obsidian plugin's settings are only changed with the plugin's scripts; never touch its preferences. Finish with the check in a new conversation: a test read and a test write. Record in `brain.md`: `acces_conversations: oui` (or `non`) and `lecture_obsidian: oui` (or `non`).

**Folder access in conversations**: if nothing is connected (`acces_conversations: non`), tell them in two or three simple sentences how a conversation reaches their second brain: Claude only sees their notes if the second brain's folder is **added to the conversation**, for reading as for writing. For example: "To talk to me about your second brain in a new conversation, first add the `<root>` folder to it: in Claude Desktop, choose this folder when you open a task or a code session (working folder button, under the message field). Without it, I can neither read nor update your notes." Adapt the button's name to what their application shows. Scheduled tasks already have the folder: nothing to do for the automatic updates.

Finish by explaining:
- that scheduled tasks only run if the computer is on and Claude is open, and that the next run catches up on what was missed;
- that they can ask their questions directly (« prépare mon point avec X » ("prepare my meeting with X"), « qu'a-t-on décidé sur Y ? » ("what did we decide on Y?"), « quelles actions m'attendent ? » ("what actions are waiting for me?")): `/second-brain:interroger` answers from the notes, compartment by compartment;
- that the structure is not fixed: « ajoute un dossier Clients » ("add a Clients folder"), « fusionne ces deux dossiers » ("merge these two folders"), « les réunions devraient avoir une section Risques » ("meetings should have a Risks section") (`/second-brain:structure`);
- that at any time they can say « montre-moi mes compartiments » ("show me my compartments"), « ajoute une règle » ("add a rule"), « ajoute un compartiment » ("add a compartment"), « range le triage » ("sort the triage") or « ce mail aurait dû aller dans X » ("this email should have gone to X") to correct things (`/second-brain:compartiments`);
- that in about two weeks, the weekly review will make a first assessment and propose adjustments.

Finally delete `.brain/onboarding-en-cours.md`: the onboarding is done.
