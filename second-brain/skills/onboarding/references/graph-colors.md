# Graph view colours

Obsidian's graph view colours notes with **groups**: a search and a colour. We colour by the notes' `type:` property, with one colour per **family** of types, the same in every compartment. That way, a person is always blue, whatever the job or the compartment.

## Palette

Obsidian applies the **first** group that matches: the "retired" group therefore comes first, so that anything out of date shows in pale grey whatever its type.

| Order | Family | Types covered (examples from the presets) | Colour | `rgb` |
|---|---|---|---|---|
| 1 | Retired | `statut: dormant`, `remplacée`, `annulée`, notes filed in `Archives/` | pale grey `#D0D0D0` | 13684944 |
| 2 | People | personne, candidat, manager, contact | blue `#4C8BF5` | 5016565 |
| 3 | Organisations | organisation, compte, client, prospect, fournisseur | teal `#26A69A` | 2533018 |
| 4 | Tracking | projet, initiative, mission, dossier, opportunité, poste, investissement | green `#43A047` | 4431943 |
| 5 | Decisions | decision | orange `#FB8C00` | 16485376 |
| 6 | Meetings | reunion | purple `#8E24AA` | 9315498 |
| 7 | Rituals | rituel, comité | mauve `#BA68C8` | 12216520 |
| 8 | Deadlines | echeance | red `#E53935` | 15022389 |
| 9 | Knowledge | sujet, source, publication, cours, livrable, piece | yellow `#F9A825` | 16361509 |
| 10 | Journal | journal | grey `#9E9E9E` | 10395294 |
| 11 | Summaries | synthese | dark grey `#616161` | 6381921 |

A type that is in no family joins the closest one (a « chantier » is tracking, a « partenaire » an organisation). If it has none, it gets no group and keeps the default colour.

## Queries

A family only contains the types **defined in the compartment's `schema.md`** (or in all compartments if the root is opened as a single vault). Several types are combined with `OR`. Write the values exactly as in the notes (often without accents: `decision`, `reunion`).

- Retired: `[statut:dormant] OR [statut:remplacée] OR [statut:annulée] OR path:Archives/`
- A family: `[type:projet] OR [type:initiative]`

## File to write

`<coffre>/.obsidian/graph.json`, key `colorGroups`, one object per family in use, in the order of the table:

```json
{"query": "[type:personne]", "color": {"a": 1, "rgb": 5016565}}
```

- **The vault**: each compartment folder (and `_Triage/` does not need one). If the user opened the root as a single vault (there is a `.obsidian/` at the root), write there too, with the types of all compartments.
- **If the file exists**, change only `colorGroups`, and keep the other settings. Also keep the groups the user created themselves (a query that is not of the form above): they come after ours.
- **If the file does not exist**, create it with only the `colorGroups` key: Obsidian fills in the rest.
- Obsidian keeps its settings in memory. If it is open, tell the user to use the « Recharger l'application sans enregistrer » (« Reload app without saving ») command (command palette, `Cmd+P` or `Ctrl+P`) to see the colours; otherwise, they will appear the next time it opens.
- Show the legend to the user in one line: "People in blue, initiatives in green, decisions in orange…". It is also visible in Obsidian: graph view, settings (gear icon), « Groupes » (« Groups »).
