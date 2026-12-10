# Index, dashboard and open actions

Three generated notes at the root of each compartment, next to `Accueil.md`, which links them first. They are **written by the second brain**: each one says so at the top, and the user does not have to edit them.

**Paths**: if the second brain root is opened as a single vault (there is a `.obsidian/` at the root), Obsidian sees paths from the root: prefix them with `<Compartiment>/`. Otherwise (each compartment opened as a vault), do not add one. The same choice applies to the graph colours.

## 1. `Index.md`: the compartment's catalogue

One line per note, to find the right note quickly without rereading everything (it is where `interroger` starts). Format:

```markdown
# Index – <Compartiment>

> Tenu à jour par le second brain à chaque passage. Une ligne par note : ce qu'elle contient aujourd'hui.

## Initiatives
- [[Abonnement Claude Enterprise]] : contrat Enterprise jusqu'au 19/03/2027 ; passage à Teams décidé le 04/12. *(maj 2026-12-04)*

## Personnes
- [[Paul Mercier]] : responsable d'équipe plateforme, référent de l'authentification. *(maj 2026-12-04)*
```

- One section per note type, in the order of `schema.md`. Journal and Synthèses notes are not listed (their name is already their date); a line at the bottom mentions them with the date range covered.
- The summary: 15 words at most, the **current** state (the one in the « État actuel » section if there is one), with no secrets and no content from another compartment.
- Retired notes: in a last section « En sommeil et archives », with their status.
- Updating: `ingest` adds or rewrites the line of each created or modified note; `structure` and duplicate merging fix the lines concerned; `consolidate` checks every week that the index is complete and has no dead lines.

## 2. `Tableau de bord.base`: views in Obsidian

A Bases file (built into Obsidian since version 1.9, nothing to install). Adapt the types to `schema.md`: the « Suivi » view lists the tracking types (projet, initiative, mission, dossier, investissement…), the « Personnes » view the personne type and its equivalents. Remove a view whose type does not exist in the compartment.

```yaml
filters:
  and:
    - file.inFolder("<Compartiment>")        # only if the root is opened as a vault
    - '!file.inFolder("<Compartiment>/_brain")'
views:
  - type: table
    name: Suivi en cours
    filters:
      and:
        - or:
            - note.type == "projet"
            - note.type == "initiative"
        - note.statut != "dormant"
        - note.statut != "terminé"
        - note.statut != "décliné"
        - note.statut != "annulé"
        - '!file.inFolder("<Compartiment>/Archives")'
    order:
      - file.name
      - note.statut
      - note.echeance
      - note.maj
    sort:
      - property: note.maj
        direction: DESC
  - type: table
    name: Décisions récentes
    filters:
      and:
        - note.type == "decision"
        - note.statut == "actée"
    order:
      - file.name
      - note.date
      - note.decideurs
    sort:
      - property: note.date
        direction: DESC
    limit: 30
  - type: table
    name: Personnes
    filters:
      and:
        - note.type == "personne"
    order:
      - file.name
      - note.role
      - note.organisation
      - note.dernier_contact
    sort:
      - property: note.dernier_contact
        direction: DESC
  - type: table
    name: À relancer
    filters:
      and:
        - note.type == "personne"
        - note.dernier_contact < today() - "30d"
    order:
      - file.name
      - note.role
      - note.dernier_contact
    sort:
      - property: note.dernier_contact
        direction: ASC
```

Without a compartment prefix, the folder filters become `'!file.inFolder("_brain")'` and `'!file.inFolder("Archives")'`.

## 3. `Actions ouvertes.md`: what is waiting

Bases cannot list checkboxes: this note is therefore **fully regenerated** at the end of each ingestion and each consolidation, from the compartment's `- [ ]` lines (excluding `_brain/`, `Archives/` and this note). The reading rules (owner, due date, duplicates) are those of `interroger`.

```markdown
# Actions ouvertes – <Compartiment>

> Régénérée par le second brain le AAAA-MM-JJ à HH:MM. Pour cocher une action, ouvre sa note d'origine (le lien) : une case cochée ici serait effacée au prochain passage.

## Les miennes
### En retard (3)
- Envoyer les spécifications d'API à Hugo, échéance 2026-11-20, [[2026-11-05 Échange paiements]]
### Cette semaine (2)
### Plus tard (4)
### Sans échéance (6)

## Attendues des autres
### Paul Mercier (2)
- Communiquer les choix de LLM et d'OCR, échéance 2026-11-27, [[Paul Mercier]]

## À préciser (1)
- Fournir la documentation sur la sécurisation du SI : moi ou Karim ?, [[2026-12-04 Point sécurité]]
```

- An action copied into several notes (meeting, project, person note) appears only once, with the link to the meeting or the most specific note.
- Two actions on the same object (same decision, same deliverable, same blocker) form a single line: the one that depends on the other is written below it, indented, with « après : ».
- `(responsable à préciser)` actions go in « À préciser », never in « Les miennes ». Omit the section if it is empty.
- Before regenerating, check that no open action already has a ticked copy elsewhere (`- [x]` or `- [-]` in another note): if so, tick the copies still open rather than listing it.
- « Cette semaine » dates are computed at generation time: say so in the header.
- No `- [x]` or `- [-]` actions.

## 4. `Accueil.md`

At the top, before the folders: `[[Index]] · [[Tableau de bord.base|Tableau de bord]] · [[Actions ouvertes]]`.
