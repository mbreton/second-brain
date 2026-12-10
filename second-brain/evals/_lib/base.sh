# Test vault shared by all cases: a minimal second brain with a single
# compartment "Acme", entirely fictional data.
# Sourced by each case's fixture.sh, in the run's working directory.

EVAL_LIB="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="$(cd "$EVAL_LIB/../.." && pwd)"

base_vault() {
  mkdir -p .brain Acme/_brain/templates Acme/Personnes Acme/Organisations Acme/Projets Acme/Réunions Acme/Journal
  cp "$PLUGIN_DIR"/skills/onboarding/templates/notes/*.md Acme/_brain/templates/

  cat > .brain/brain.md <<'EOF'
---
version: 1
racine: .
langue: fr
import_initial_jours: 30
max_elements_par_source: 150
cree_le: 2026-11-01
bilan_demarrage: fait le 2026-11-20
historique: sauvegardes
obsidian: oui
---

# Configuration du second brain

## Profil
- Métier : directrice technique (Camille Leroy, camille@acme.example)
- À retrouver facilement : ce que j'ai promis, ce qu'on m'a promis, les décisions

## Compartiments
| Dossier | Description | Mode de routage |
|---|---|---|
| Acme | employeur | normal |

## Sources
| Source | Activée | Périmètre | Exclusions |
|---|---|---|---|
| Gmail | oui | compte camille@acme.example | expéditeurs no-reply |
| Slack | oui | espace acme.slack.com, identifiant T0ACME ; tous les canaux, DMs : oui | canaux de bots |
| Google Chat | oui | compte camille@acme.example, espaces : tous | messages purement sociaux |
| Granola | oui | compte camille@acme.example. Politique : mes réunions → note complète | doublons d'enregistrement |
EOF

  echo '{"version": 1, "sources": {}}' > .brain/state.json

  cat > Acme/_brain/routing.md <<'EOF'
---
compartiment: Acme
mode_routage: normal
priorite: 50
---

# Règles de routage

## Email
- Domaines : @acme.example, @gamma.example, @beta.example

## Slack / Google Chat
- Workspaces : acme
- Google Chat : tout le compte camille@acme.example

## Réunions (Granola / Fathom)
- Espace ou compte Granola : compte camille@acme.example → ce compartiment
EOF

  cat > Acme/_brain/schema.md <<'EOF'
---
compartiment: Acme
preset: salarie
version: 1
---

# Structure de la mémoire

## Dossiers et types de notes
| Dossier | Type | Nommage | Modèle | Quand créer |
|---|---|---|---|---|
| Personnes/ | personne | `Prénom Nom` | personne.md | interlocuteur récurrent ou rôle clé |
| Organisations/ | organisation | `Nom` | organisation.md | entreprise citée comme partie prenante |
| Projets/ | projet | `Nom du projet` | projet.md | sujet suivi avec un objectif |
| Réunions/ | reunion | `AAAA-MM-JJ Titre` | reunion.md | chaque réunion avec du contenu |
| Journal/ | journal | `AAAA-MM-JJ` | journal.md | une par jour d'activité |

## Propriétés communes
`type`, `cree`, `maj`, `sources`, `tags`, `aliases`

## Conventions
- Source : chaque fait se termine par `(source : [<type>, <date>](<url>))`.
- Actions : `- [ ] @Personne tâche (échéance AAAA-MM-JJ)`, avec le responsable que la source nomme ; sinon `- [ ] (responsable à préciser) tâche`. Faite : `- [x] … — faite le AAAA-MM-JJ (source : …)`. Obsolète : `- [-] … (obsolète le AAAA-MM-JJ : raison)`.
EOF

  printf '# Contradictions – Acme\n\n' > Acme/_brain/contradictions.md
  printf '# Acme\n\n[[Index]] · [[Actions ouvertes]]\n' > Acme/Accueil.md
  printf '# Index – Acme\n\n> Tenu à jour par le second brain à chaque passage.\n\n' > Acme/Index.md
}

# Adds a note line to the index (title, summary).
index_line() {
  printf -- '- [[%s]] : %s *(maj 2026-12-01)*\n' "$1" "$2" >> Acme/Index.md
}

# Writes Actions ouvertes.md with the given lines (one per argument).
open_actions() {
  {
    printf '# Actions ouvertes – Acme\n\n> Régénérée par le second brain le 2026-12-01 à 09:00.\n\n## Les miennes\n'
    for l in "$@"; do printf -- '- %s\n' "$l"; done
  } > Acme/Actions\ ouvertes.md
}

# First Last name, email, role, organization, homonyms (YAML list), optional body.
person() {
  cat > "Acme/Personnes/$1.md" <<EOF
---
type: personne
cree: 2026-11-05
maj: 2026-11-20
aliases: []
email: $2
organisation: $4
role: $3
homonymes: ${5:-[]}
dernier_contact: 2026-11-20
sources: []
tags: []
---

# $1

## État actuel
$3 ($4).

## Engagements
${6:-}

## Historique
EOF
  index_line "$1" "$3 ($4)"
}
