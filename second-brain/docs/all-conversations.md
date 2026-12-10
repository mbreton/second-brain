# Connect the second brain to all Claude Desktop conversations

> **Guide for Claude, which walks the user through it step by step.** The labels come from the official documentation (December 2026). They have not yet been checked on a screen. If the screen shows something else, follow the screen and correct this guide.

## What it changes

Without this connection, a conversation sees the second brain only if the folder is added to it each time. With it:

| Piece | What it allows | Required? |
|---|---|---|
| **A. The second-brain plugin in the Claude account** | conversations can answer (« prépare mon point avec… », "prepare my catch-up with…") and keep things (« retiens que… », "remember that…") following the second brain's rules | yes |
| **B. The « Filesystem » extension** (made by Anthropic) | any conversation can **read and write** in the second brain folder, and only there | yes |
| **C. The Obsidian plugin « MCP Connector »** | Obsidian search (backlinks, properties, semantic search), **read-only** | no, a bonus |

A and B are enough: **a single access to the notes, B, does both reading and writing**. C cannot replace it, even though the Obsidian plugin can write: it works vault by vault, so it does not see the root (`.brain/brain.md`, the lock, `CLAUDE.md`), and it only answers if Obsidian is open. C is a convenience for search. It has two constraints: Obsidian must be open, and the installation is repeated in each compartment (each vault).

**On a Mac, use the plugin's scripts** (`skills/onboarding/scripts/`, full path given by the onboarding skill): `diagnose.sh --root <root>` first, to see what is already in place and skip those steps, then `connect-files.sh` (B) and `obsidian-connector.sh` (C). They back up before writing, check afterwards and can be rerun safely. The detailed commands below are the manual route, to understand or if a script cannot run.

**Automate first, explain second.** Anything a command can do, do it yourself: the user only has to click « Autoriser » ("Allow") when Claude asks permission to run the command (warn them beforehand, in one sentence). That covers file access (B, through the Claude Desktop configuration), opening Obsidian pages and opening the files to install (C). What can only be done through an application's interface (adding the plugin to the account, clicking « Installer » ("Install") in Obsidian): explain the clicks precisely. **Never "I copy, you paste"**: put nothing in their clipboard to ask them to paste it. If they must type a short text, tell them what to type. You do not download or run an installer, and you do not modify Obsidian's files.

**How to guide.** Give **one step at a time**: what they see, where to click (exact label, in quotes, with the translation if the screen is in another language than theirs), and what they should see afterwards. Wait for their "done" before the next step. If they get stuck, ask what they see, or for a screenshot, rather than repeating the same instruction.

**Order.** A, then C if chosen, then D if needed, and **B last**: afterwards Claude Desktop must be quit and reopened, which stops the current conversation. The check is done afterwards, in a new conversation.

## A. Add the plugin to the Claude account

A plugin installed only in Claude Code does not appear in conversations. It must be added to the account, once and for all. It then follows the user on the web, the desktop app and the phone.

1. In Claude Desktop, left menu: **« Personnaliser »** (« Customize »), then the **« Plugins »** tab.
2. If « second-brain » is already in the list, go to the next step.
3. Otherwise: **« Ajouter »** (« Add »), then **« Ajouter une marketplace »** (« Add marketplace »), then **« Depuis un dépôt »** (« Add from a repository »). Type `mbreton/second-brain` and confirm.
4. In the added marketplace, install **second-brain**.

If their account does not offer plugins (plan or company setting), go to B anyway. Conversations will read and write the files following the rules in `CLAUDE.md` (step D), without the skills.

## B. Connect access to the second brain files (last)

**By default, Claude installs it itself** if Node.js 24 or later is installed ("Node.js" line of the diagnostic). It declares the official file server (`@modelcontextprotocol/server-filesystem`, the one behind the « Filesystem » extension), limited to the second brain root, in the Claude Desktop configuration. The user allows the command, then quits and reopens Claude.
1. Warn: "Claude will ask you to allow a change to its configuration: choose Allow. Then you will need to quit Claude (Cmd+Q) and reopen it, which will close this conversation."
2. Run `connect-files.sh <root>`. If it answers "Already connected", there is nothing to do and nothing to restart. Exit code 3: Node.js is missing or too old, switch to the extension (below). To undo: `connect-files.sh --remove`.

   What the script does, and the manual route if it cannot run: back up `~/Library/Application Support/Claude/claude_desktop_config.json` (dated copy next to it), then read the JSON, add or replace **only** `mcpServers.second-brain-fichiers` with `{"command": "<absolute path of npx>", "args": ["-y", "@modelcontextprotocol/server-filesystem@<current version on npm>", "<absolute root>"], "env": {"PATH": "<node folder>:/usr/bin:/bin"}}`, and rewrite the file without touching the rest (Claude Desktop also stores its preferences there). Claude Desktop does not see the terminal's PATH: the absolute path of `npx` and the `PATH` in `env` (the folder that contains `node`) make sure they are found. Prefer a "global" Node (`/opt/homebrew/bin`) to one from a version manager, whose path can change. Read the file again to check that it is valid.
3. Tell them to **fully quit** Claude (Claude menu → Quit, or Cmd+Q), reopen it, then do the check below. If the access does not appear, Claude Desktop may have rewritten its configuration: rerun the script from a new session, then restart again.

**Otherwise, through the extension** (no Node.js 24, or they prefer the interface):
1. Claude Desktop → **« Paramètres »** ("Settings", Cmd+,) → **« Application de bureau »** (« Desktop app ») → **« Gérer »** (« Manage ») next to **« Extensions »**. In older versions, there is an **« Extensions »** tab directly.
2. **« Parcourir les extensions »** (« Browse extensions »), search for **Filesystem**. Check that it is **made by Anthropic** (« Made by Anthropic »), then **« Installer »** (« Install »).
3. In its settings, **« Dossiers autorisés »** (« Allowed Directories »): add **only the second brain root**, not the whole home folder. Tell them where to navigate in the picker window (for example: their home folder, then `second-brain`).
4. Check that the extension is **enabled** (toggle), then save.

Compartments stay sealed off from each other: it is `CLAUDE.md` and the skills that enforce this, not the extension. The extension gives access to the whole folder, `.brain/` included (configuration, logs). If the user wants less, they can allow only some compartments. In that case, `brain.md` cannot be read: conversations will ask for the compartment.

**If neither is possible** (no Node.js 24, catalogue blocked by their company): they will add the folder to conversations case by case.

## C. (Optional) Read-only Obsidian search: « MCP Connector »

Community plugin by an independent developer (istefox, MIT licence), not verified by Anthropic or by Obsidian. It is used only to **read**. Updates go through B and the skills.

Each compartment is an Obsidian vault: the plugin is installed **in each compartment** where they want Obsidian search. Do steps 1 to 7 in the first one, then **automate the next ones** (see "Next compartments" below). A compartment's connector only answers if its vault is **open** in an Obsidian window.

1. **Open the plugin page in the right vault.** First open the vault (`open "obsidian://open?vault=<compartment folder name>"`), then the plugin page (`open "obsidian://show-plugin?id=mcp-tools-istefox"`). If Obsidian shows « Mode restreint » (« Restricted mode »), tell them to click **« Activer les plugins communautaires »** (« Turn on community plugins »), then open the page again.
2. Check that the author is **istefox**, then **« Installer »** (« Install »), then **« Activer »** (« Enable »).
3. **Limit to the read tools and hide the second brain's machinery: `obsidian-connector.sh read-only <vault>`.** Warn that the script quits Obsidian and reopens it. It refuses (exit code 3) as long as the plugin has not started once in this vault. It writes the list of read tools, hides `_brain`, reopens the vault, waits for the plugin to restart and checks that the setting held. In the interface, the tool list only appears after a first connection from Claude, and 32 boxes would have to be ticked; the « Disable write operations » button described in the documentation is not shown in version 3.4.0. What the script does, for the manual route:
   - Obsidian must be **quit**, otherwise it overwrites the setting. Closing the window is not enough on a Mac: quit it cleanly (`osascript -e 'tell application "Obsidian" to quit'`) and check with `pgrep -x Obsidian`;
   - back up `<vault>/.obsidian/plugins/mcp-tools-istefox/data.json` (dated copy next to it), then put in `toolLoading.profiles.default.allowed` (create the keys if needed, without touching the rest) exactly: `get_server_info`, `get_active_file`, `list_vault_files`, `list_vault_folders`, `get_vault_tree`, `get_vault_file`, `get_vault_files`, `get_vault_file_partial`, `get_file_info`, `list_attachments`, `search_vault`, `search_vault_simple`, `search_vault_smart`, `search_files_by_name`, `list_obsidian_commands`, `execute_dataview_query`, `find_broken_links`, `find_orphaned_notes`, `get_backlinks`, `get_outgoing_links`, `get_files_by_tag`, `list_tags`, `list_property_values`, `get_note_outline`, `get_note_property`, `get_note_properties`, `get_workspace_state`, `list_tasks`, `get_recent_files`, `get_vault_overview`, `list_bookmarks`, `get_canvas`, `tool_catalog` (the tools the plugin marks as read-only). Everything else is excluded, including `fetch` (web access) and `execute_obsidian_command`;
   - never display or copy the tokens in the file;
   - reopen Obsidian (`open -a Obsidian`), wait a few seconds and read the file again: the list must still be there.

   If the user prefers the interface: Access Control → click the token's row → Tool Loading → **« Limit to specific tools »**, after a first connection from Claude.
4. **Hide the second brain's machinery** (done by the same script). By hand: **« MCP Tools »** section, **« Folders hidden from MCP »**: add `_brain`. Or, with Obsidian quit, `mcpTools.excludedFolders` in the same file.
5. **"Global" Node.js.** The « .mcpb » button stays **greyed out** as long as the plugin does not find Node.js. It only looks in the usual locations (`/opt/homebrew/bin/node`, `/usr/local/bin/node`), not in a version manager (mise, nvm, fnm, asdf). Check with the "Node.js" line of the diagnostic ("global") or `ls /opt/homebrew/bin/node /usr/local/bin/node`. If it is missing: with Homebrew, offer to run `brew install node` (if the command is refused to you, give it to them to run in a terminal); otherwise, the plugin's « Install Node.js » button opens the official download page, and they do the install. Then, in Settings → MCP Connector → « Claude Desktop integration », **« Verify again »**.
6. **Connect Claude Desktop.** **« Access Control »** section, row of the *Default* token: **« .mcpb »** button. The save window often opens **inside the vault**: `obsidian-connector.sh find-mcpb <vault>` finds the file and moves it out of the second brain (to Downloads), then `obsidian-connector.sh install <file>` opens it. The file does not contain the token: the extension reads it from Obsidian at startup. Claude Desktop shows the installation: they click **« Installer »** (« Install »). Then check with `obsidian-connector.sh check <vault>` (line "Claude Desktop extension: installed"), meaning that a folder `local.mcpb.…obsidian-mcp-connector-<vault>` has appeared in `~/Library/Application Support/Claude/Claude Extensions/`.
7. Once it is installed, they can delete the `.mcpb` file from Downloads.

If the « .mcpb » button stays greyed out or fails despite Node.js, do not try to work around it: stop C. A and B are enough.

### Next compartments

Once the first compartment is done, do not redo everything by hand. The user has only two clicks per compartment: turn on community plugins, then « Installer » ("Install") in Claude Desktop. Below, `<model>` is the first vault, already configured.
1. **Copy the plugin**: `obsidian-connector.sh copy <model> <vault>…`. The script quits Obsidian, copies `main.js`, `manifest.json` (and `styles.css`) without `data.json` (tokens specific to each vault), adds the plugin to `.obsidian/community-plugins.json`, then reopens each vault. Nothing is downloaded: it is the version the user installed.
2. **Turn on**: Obsidian's restricted mode cannot be set through a file. In each window, they click « Paramètres » ("Settings") → **« Plugins communautaires »** (« Community plugins ») → **« Activer les plugins communautaires »** (« Turn on community plugins »), then switch MCP Connector on if it is off. `obsidian-connector.sh check <vault>…` must then show "started: yes".
3. **Read-only**: `obsidian-connector.sh read-only <vault>…`, all vaults at once. On first start, the plugin creates the token and **resets the tool list**: that is why the script waits for it to have started (step 2). If it reports a vault that has not restarted, reopen it with `obsidian://open?vault=` and run it again.
4. **The `.mcpb` files**: `obsidian-connector.sh make-mcpb <model> <vault>…` creates them in Downloads from the extension already installed for the model, without going through the button again. Only the vault path (`const vaultPath = …` in `server/index.js`), the name and the display name of the extension change.
5. **Install one at a time**: `obsidian-connector.sh install <file>`, they click « Installer » ("Install"), then `check` on that vault must show "Claude Desktop extension: installed" before opening the next one. Several installation windows at once get in each other's way.
6. Check that `mcpServers` is still in `claude_desktop_config.json` if B is already done, then offer to delete the `.mcpb` files from Downloads.

## D. Remind conversations of the rules (if A could not be done)

With the plugin in the account (A), the skills load the second brain's rules as soon as it is mentioned to them: nothing to do. Without it, for a conversation to respect them, suggest that the user add themselves, in **« Paramètres »** ("Settings") → **« Profil »** ("Profile") → **« Préférences personnelles »** (« Personal preferences »), a sentence such as:

> When you access my second brain (folder `<root>` or Obsidian connector), first read its CLAUDE.md file and respect it: one compartment per answer, nothing from its notes in another compartment, no secret repeated, and no writing through the Obsidian connector.

They add it themselves: Claude does not change their preferences.

## Check, together

Ask them to open a **new conversation** (Chat tab, no folder added) and to type in it, one after the other:
1. « À quels dossiers as-tu accès ? » ("Which folders can you access?"): the second brain root must appear. Claude will ask, often in English, for permission to use the file access: warn them beforehand, and tell them to choose to allow (once, or always if they prefer not to be interrupted again).
2. « Qui est <une personne de l'index> dans mon second brain ? » ("Who is <a person from the index> in my second brain?"): a sourced answer, with the compartment.
3. If C is installed: « Liste les outils du connecteur Obsidian. » ("List the Obsidian connector's tools."). None of them may create, modify or delete. Otherwise, back to C.3.
4. « Retiens que <un petit fait sans importance> » ("Remember that <a small unimportant fact>"): Claude must say which note it wrote in. On your side, check that the note exists and that the addition is dated. Then offer to remove it if it was a test.

Do this test in the **Chat** tab: in a code session or a task (Cowork), the file server follows the session's working folder (it receives it from Claude Desktop and it replaces the configured folder), and `list_allowed_directories` shows that folder there, not the second brain. This is not a failure.

From a session that has access to the computer, you can also look, read-only, at `mcpServers` in `claude_desktop_config.json`, and at the folder `~/Library/Application Support/Claude/Claude Extensions/` (an installed extension has a subfolder there). If you recognise nothing, rely on the test in the conversation.

## Remove

- B: `connect-files.sh --remove` (by hand: remove `second-brain-fichiers` from `mcpServers`, backing up first), or uninstall the extension in Settings → Extensions, then restart Claude.
- C: Settings → Extensions, uninstall the extension. For C, also disable the plugin in Obsidian.
- A: Customize → Plugins, uninstall second-brain from the account. Before that, check that the scheduled tasks still find the skills (plugin installed in Claude Code, or the SKILL.md path in their prompt).

The second brain itself is never modified by these removals.
