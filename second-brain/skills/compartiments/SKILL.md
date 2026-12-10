---
name: compartiments
description: Manages the second brain compartments after setup. Shows the compartments and their rules; adds, renames, merges, splits or archives a compartment; changes the sorting rules (Gmail labels, calendars, domains, channels, folders…) and refiles what was filed in the wrong place. Use when the user says « modifie mes compartiments » ("change my compartments"), « ajoute une règle » ("add a rule"), « ce mail aurait dû aller dans X » ("this email should have gone to X"), « renomme » ("rename"), « fusionne » ("merge"), « supprime le compartiment » ("delete the compartment"), « montre-moi mes règles » ("show me my rules").
---

# Managing compartments

**Language**: speak to the user and write in the language set by `langue:` in `brain.md` (or the language of their messages if they switch), even though this skill is written in English. Before an action that triggers a Claude permission window (often in English), say in one sentence what will appear and why.

You are talking to a **non-technical** person. Do not show raw syntax: rephrase the rules as sentences ("emails with the Acme label", "calendars whose name starts with Acme"). You are the one who writes the files.

The absolute rules of the `ingest` skill apply here too: compartment isolation, read-only on sources, no secrets.

To change the **internal** structure of a compartment (folders, note types, templates), use the `structure` skill.

## 0. Load what exists

1. Find the root, the folder that holds `.brain/brain.md`: the known path, otherwise the current folder or one of its parents, otherwise `~/SecondBrain`, otherwise ask. Read its `.brain/brain.md`. If there is none, offer `/second-brain:onboarding`.
2. Read the `_brain/routing.md` and the `_brain/schema.md` of each compartment.
3. If `.brain/lock` exists and is less than 2 h old, an ingestion is running: ask the user to try again in a few minutes before any change. Just viewing is still possible. During a change, create the lock yourself and delete it at the end. Open the run record before starting and close it under « compartiments : <résumé> » at the end (rule 6 and "History and undo" of the `ingest` skill: git commit or backup depending on `historique:` in `brain.md`).

## Actions

Identify what the user wants. If they do not say it precisely, show them the **current state**, then offer the possible actions.

### See the current state
For each compartment, display a readable table: name, description, mode (normal or strict), then its rules in everyday language, grouped by source. Also show:
- the existing Gmail labels and calendars **that are attached to no compartment and not excluded** (list them through the connectors), because they are often oversights;
- the number of notes waiting in `_Triage/`.

### Change the rules of a compartment
- Add or remove: whole account (« Comptes » section, e.g. a personal Gmail) and its exceptions (« Exceptions au compte »: what that account holds that belongs elsewhere, such as a family event in a work calendar), Gmail label, Outlook folder or category, calendar, domain, address, Slack workspace or channel, Google Chat space, Drive or OneDrive folder, Notion workspace, page or database, key person, keyword, exclusion.
- Change the mode (normal or strict) or the priority.
- Before writing, **check for conflicts**: if the new rule overlaps a rule of another compartment (same label, a prefix that covers a calendar already attached, same domain…), explain the conflict and ask which one should win. Settle it with an exclusion or with the priority.
- For a label or a calendar, check that it really exists (list through the connector). A calendar is recorded by its **ID**, because the name the user sees is not the one the API returns. Identify it with the method in step 3 of the `onboarding` skill (domain of the events' creator, organiser). Offer the "starts with" form (`Nom*`) when several labels or calendars share a prefix.
- Show the rules before/after in everyday language, get approval, then write `routing.md`.

### Add a compartment
Follow steps 2, 4 and 5 of the `onboarding` skill, for this compartment only. Do not redo the whole onboarding. Then offer the retroactive refiling (see below), because past items may concern it.

### Rename a compartment
1. Rename the folder, then update `brain.md`, the `compartiment:` of `routing.md` and of `schema.md`, and the title of `Accueil.md`.
2. Warn the user: in Obsidian, they will have to reopen the vault from its new location (the old one will show as not found).

### Archive (delete) a compartment
Never delete anything. Move the folder into `<Racine>/.brain/archive/<Nom>-AAAA-MM-JJ/` and remove it from `brain.md`. Its rules then stop applying. Ask what should happen to future items that matched it: triage, another compartment, or ignored (in that case, create exclusions in `brain.md`).

### Merge two compartments (A into B)
1. Warn: the isolation between A and B disappears, which in practice cannot be undone.
2. Once they agree, merge A's rules into B's, then move A's notes into B. Notes with the same name (same person, same organisation…) are merged following the duplicate procedure of the `consolidate` skill.
3. Archive the emptied folder A as above.

### Split a compartment (A → A + C)
1. Create C (see "Add a compartment").
2. Move the relevant rules from A to C.
3. Run the retroactive refiling from A to C.

## Retroactive refiling

Offer it after any change that alters the filing: new rule, compartment added or split, a correction such as « ce mail aurait dû aller dans X » ("this email should have gone to X").

1. **Triage**: first apply the new rules to the notes in `_Triage/`, then integrate into the compartments those that are now filed (step 5 of the `ingest` skill).
2. **Items already filed**: using traceability (the `sources:` property of notes and the `(source : …)` mentions), find the past items that would go elsewhere under the new rules. If the identifiers are not enough to replay the rules (for example for a label), query the source read-only (search `label:Acme`, events of the calendar concerned).
3. Show a **move plan** before acting. For example: "12 meetings and 3 person notes would move from Globex to Acme; 2 person notes contain information from both: I would move only the relevant paragraphs."
4. Once they agree:
   - a note whose sources are **all** refiled is moved whole;
   - for a **mixed** note, only the paragraphs or lines that carry the refiled sources are moved to the matching note in the target compartment (created if needed). The rest does not move;
   - `[[...]]` links that would point to the other compartment are removed or recreated locally: no link may cross two compartments;
   - journal notes keep their trace, with a line « déplacé vers <compartiment> le AAAA-MM-JJ » without the content.
5. Write the details in `.brain/runs/AAAA-MM-JJ-HHMM-reclassement.md`.

## One-off correction: « ce mail ou cette réunion aurait dû aller dans X » ("this email or this meeting should have gone to X")

1. Find the item (through the note, or by searching the source).
2. Move what comes from it (refiling procedure above, limited to this item).
3. Ask whether it is a general case: "From now on, should emails from @xyz.com go to X?". If so, add the rule as described above.

## Close
Delete `.brain/lock` if you created it. Sum up what changed in 3 lines, in everyday language.
