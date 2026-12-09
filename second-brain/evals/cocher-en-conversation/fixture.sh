#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../_lib/base.sh"
base_vault
SRC='(source : [granola, 2026-12-01](https://notes.granola.ai/d/not_eval0000comi))'
person "Paul Girard" paul.girard@acme.example "directeur général" Acme '[]' \
  "- [ ] @Moi envoyer à Paul Girard le compte rendu du comité produit (échéance 2026-12-08) $SRC"
cat > "Acme/Réunions/2026-12-01 Comité produit.md" <<EOF
---
type: reunion
date: 2026-12-01
participants: ["[[Paul Girard]]"]
projet: "[[Roadmap 2027]]"
sources: ['https://notes.granola.ai/d/not_eval0000comi']
tags: [produit]
---

# 2026-12-01 Comité produit

Source : [granola](https://notes.granola.ai/d/not_eval0000comi)

## Résumé
- Priorités 2027 revues ; trois chantiers retenus.

## Actions
- [ ] @Moi envoyer à [[Paul Girard]] le compte rendu du comité produit (échéance 2026-12-08)
EOF
cat > "Acme/Projets/Roadmap 2027.md" <<EOF
---
type: projet
statut: actif
cree: 2026-11-15
maj: 2026-12-01
sources: ['https://notes.granola.ai/d/not_eval0000comi']
tags: [produit]
aliases: []
---

# Roadmap 2027

## État actuel
Trois chantiers retenus au comité du 1/12 ; compte rendu à envoyer à [[Paul Girard]].

## Actions ouvertes
- [ ] @Moi envoyer à [[Paul Girard]] le compte rendu du comité produit (échéance 2026-12-08) $SRC
EOF
index_line "2026-12-01 Comité produit" "priorités 2027, trois chantiers retenus"
index_line "Roadmap 2027" "trois chantiers retenus ; compte rendu à envoyer"
actions_ouvertes "envoyer à Paul Girard le compte rendu du comité produit, échéance 2026-12-08, [[2026-12-01 Comité produit]]"
