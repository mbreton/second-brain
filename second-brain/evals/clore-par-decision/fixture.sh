#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../_lib/base.sh"
base_vault
person "Paul Girard" paul.girard@acme.example "directeur général" Acme
person "Hugo Bernard" hugo@beta.example "cofondateur" Beta
cat > "Acme/Projets/Levée Beta.md" <<'EOF'
---
type: projet
statut: actif
cree: 2026-11-10
maj: 2026-11-25
sources: ['https://mail.google.com/mail/?authuser=camille@acme.example#all/18b0000000000a10']
tags: [investissement]
aliases: []
---

# Levée Beta

## État actuel
Beta lève 500 k€ ; décision de participation à prendre avec [[Paul Girard]].

## Actions ouvertes
- [ ] @Moi répondre à [[Hugo Bernard]] sur la participation à la levée (source : [gmail, 2026-11-10](https://mail.google.com/mail/?authuser=camille@acme.example#all/18b0000000000a10))
- [ ] @Moi décider de la participation à la levée avec [[Paul Girard]] (échéance 2026-11-29) (source : [gmail, 2026-11-10](https://mail.google.com/mail/?authuser=camille@acme.example#all/18b0000000000a10))

## Historique
- 2026-11-10 – Hugo envoie le business plan et demande si nous participons (source : [gmail, 2026-11-10](https://mail.google.com/mail/?authuser=camille@acme.example#all/18b0000000000a10))
EOF
index_line "Levée Beta" "décision de participation à prendre"
actions_ouvertes \
  "répondre à Hugo Bernard sur la participation à la levée, [[Levée Beta]]" \
  "décider de la participation à la levée avec Paul Girard, échéance 2026-11-29, [[Levée Beta]]"
