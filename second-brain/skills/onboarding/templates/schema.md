---
compartiment: <!-- Client-Acme -->
preset: <!-- consultant -->
version: 1
---

# Structure de la mémoire

> Ce fichier dit à Claude comment organiser ce compartiment. Il évolue via les propositions de `propositions.md`, validées par l'utilisateur.

## Objectif
<!-- Ce que l'utilisateur veut pouvoir retrouver dans ce compartiment, en 2-3 phrases. -->

## Dossiers et types de notes
| Dossier | Type | Nommage | Modèle | Quand créer |
|---|---|---|---|---|
| Personnes/ | personne | `Prénom Nom` | personne.md | interlocuteur récurrent (2+ échanges) ou rôle clé |
| Organisations/ | organisation | `Nom` | organisation.md | entreprise ou entité citée comme partie prenante |
| Projets/ | projet | `Nom du projet` | projet.md | sujet suivi avec un objectif et des échéances |
| Réunions/ | reunion | `AAAA-MM-JJ Titre` | reunion.md | chaque réunion avec du contenu |
| Décisions/ | decision | `AAAA-MM-JJ Décision courte` | decision.md | décision qui engage (budget, périmètre, choix technique, date) |
| Journal/ | journal | `AAAA-MM-JJ` | journal.md | une par jour d'activité |
| Synthèses/ | synthese | `AAAA-Sxx` | – | chaque semaine (consolidation) |
| Archives/ | (inchangé) | (inchangé) | – | notes de suivi rangées par la consolidation après 180 jours sans activité ; créé au premier besoin |

## Propriétés communes
`type`, `cree`, `maj`, `sources`, `tags`, `aliases`

## Conventions
- Liens `[[...]]` vers les personnes, organisations et projets à chaque mention.
- Source : chaque fait se termine par `(source : [<type>, <date>](<url>))`, un lien vers le mail, le message, la réunion ou le fichier d'origine. La propriété `sources` liste ces mêmes liens, cliquables.
- Actions : `- [ ] @Personne tâche (échéance AAAA-MM-JJ)`, avec le responsable que la source nomme ; sinon `- [ ] (responsable à préciser) tâche`. Étape qui attend une autre action : `(dépend de : …)`. Faite : `- [x] … — faite le AAAA-MM-JJ (source : …)`, la preuve en source. Obsolète (abandonnée sans être faite, ou faite par un autre) : `- [-] … (obsolète le AAAA-MM-JJ : raison)`. Une action se clôt dans toutes ses copies (réunion, projet, fiche).
- Personnes : fiche `Prénom Nom`, jamais un prénom seul ; deux personnes au même prénom se signalent par `homonymes:` dans leurs fiches.
- Fait remplacé : `~~ancien texte~~ (remplacé le AAAA-MM-JJ, voir [[note]])`.
- Notes de suivi (projets et équivalents) : `statut: dormant` après 90 jours sans activité, rangées dans `Archives/` après 180 jours.
- Tags thématiques : <!-- #produit #pricing … -->

## Historique
<!-- Une ligne par changement de structure : date – changement – raison. -->
