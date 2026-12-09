#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../_lib/base.sh"
base_vault
person "Paul Girard" paul.girard@acme.example "directeur général" Acme
person "Claire Martin" claire.martin@acme.example "responsable produit" Acme
cat > "Acme/Projets/Authentification.md" <<'EOF'
---
type: projet
statut: actif
cree: 2026-11-02
maj: 2026-11-16
sources: ['https://chat.google.com/room/AAAAauth001/th0016']
tags: [auth]
aliases: []
---

# Authentification

## État actuel
Refonte de l'authentification ; faut-il mettre en pause les évolutions en cours ? Arbitrage attendu avec [[Paul Girard]].

## Actions ouvertes
- [ ] @Moi arbitrer avec [[Paul Girard]] la mise en pause des évolutions d'authentification en cours (échéance 2026-12-10) (source : [gchat, 2026-11-16](https://chat.google.com/room/AAAAauth001/th0016))

## Historique
- 2026-11-16 – question de la pause des évolutions d'authentification (source : [gchat, 2026-11-16](https://chat.google.com/room/AAAAauth001/th0016))
EOF
index_line "Authentification" "refonte ; arbitrage sur la pause des évolutions attendu"
actions_ouvertes "arbitrer avec Paul Girard la mise en pause des évolutions d'authentification en cours, échéance 2026-12-10, [[Authentification]]"
