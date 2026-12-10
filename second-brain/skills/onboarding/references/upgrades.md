# Upgrades of an existing second brain

What a second brain created with an older version of the plugin needs in order to match the current templates. Used by "Re-running the onboarding" (SKILL.md). The vault's version is `version_plugin:` in `.brain/brain.md`; if it is missing, the vault predates 0.13.0: check every entry below.

Rules for every entry:
- **Add, never replace.** Only add what is missing: a key, a line, a section, a file. A value the user or the ingestion already wrote stays as it is, even if the template's default differs.
- **Check before adding.** Each entry says how to see that it is already there; skip it if so.
- **Show, then apply.** List the additions per file in plain words, apply them after the user's yes, in one recorded run (« mise à niveau du second brain »).
- The vault content stays in its language and format: keys, file names and section headings are those of the templates (French), whatever the language of this file.

## 0.8.0: index, dashboard, open actions
- In each compartment: `Index.md`, `Tableau de bord.base`, `Actions ouvertes.md` (see `indexes-and-dashboards.md`) if missing. Fill them from the existing notes, as the consolidation does.
- `CLAUDE.md` at the root: the paragraphs on the index and the open actions, if missing (compare with `templates/CLAUDE.md`).
- Person template (`_brain/templates/`): `dernier_contact:` property if missing.

## 0.9.0: HubSpot
- `brain.md`: a « HubSpot » line in the sources table (`non` unless the user ticks it).
- `state.json`: source `hubspot` if missing.
- `routing.md` of each compartment: the « CRM » section if missing (from `templates/routing.md`).

## 0.9.2: tools wanted
- `brain.md`: section « Outils souhaités » if missing.

## 0.10.0 and 0.11.0: every conversation
- `brain.md`: keys `acces_conversations:` and `lecture_obsidian:` if missing. Set them from `diagnose.sh --root` (files connected → `acces_conversations: oui` when the plugin is also in the account; MCP Connector read-only in the vaults → `lecture_obsidian: oui`), not to the template's `non`.
- `CLAUDE.md` at the root: the paragraph on writing through the skills only, if missing.

## 0.12.0: actions and namesakes
- `schema.md` of each compartment, « Conventions » section: the « Actions » line with the explicit owner, « (responsable à préciser) », « (dépend de : …) », the proof when done, the reason when obsolete, closing in every copy; and the « Personnes » line (never a first name alone, `homonymes:`). Replace the old « Actions » line only if it is still the template's old wording; if the user changed it, add the missing parts after it.
- Person template: comment on `role:` (only when a source states it) and property `homonymes: []`.
- Meeting template: the comment on actions without an owner.
- `Actions ouvertes.md`: section « À préciser » if missing.

## 0.13.0: Obsidian local files, more sources, extra accounts
- Root `.gitignore` (with `historique: git`): the lines `**/.obsidian/workspace*.json`, `**/.obsidian/plugins/`, `**/.obsidian/community-plugins.json` if missing. If those files are already in the repository, untrack them (`git rm -r --cached` on each, files kept on disk) in the same run.
- `brain.md`: lines « Notion », « Outlook », « Outlook Agenda », « OneDrive » in the sources table (`non` unless the user ticks them); key `version_plugin:`; the comment on extra accounts below the table. A second account already recorded with the old convention (for example « Granola (2e compte) » with source `granola_2`) is already right: keep it.
- `state.json`: sources `notion`, `outlook`, `outlook_agenda`, `onedrive` if missing. Never touch the existing sources.
- `routing.md` of each compartment: sections « Comptes » (with its « Exceptions au compte » line) and « Notion », and the « Drive / OneDrive » and Outlook folder lines, if missing. Empty: the user fills them only if they use them.
- `brain.md`, « Outils souhaités »: if Notion, Outlook or OneDrive is listed there, tell the user it is now supported and offer to turn it on (step 1.1, then 3).
