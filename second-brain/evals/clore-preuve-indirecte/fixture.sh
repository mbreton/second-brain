#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../_lib/base.sh"
base_vault
SRC='(source : [slack, 2026-11-16](slack://channel?team=T0ACME&id=D0TDURAND&message=1794853439.771449))'
person "Thomas Durand" thomas.durand@gamma.example "CTO" Gamma '[]' \
  "- [ ] @Moi transmettre une clé GPG à Thomas Durand pour recevoir le fichier de flux $SRC"
cat > "Acme/Projets/API partenaires.md" <<EOF
---
type: projet
statut: actif
cree: 2026-11-05
maj: 2026-11-16
sources: []
tags: [api]
aliases: []
---

# API partenaires

## État actuel
Intégration du fichier de flux de Gamma ; clé GPG à transmettre à [[Thomas Durand]].

## Actions ouvertes
- [ ] @Moi transmettre une clé GPG à [[Thomas Durand]] pour recevoir le fichier de flux $SRC

## Historique
- 2026-11-16 – Thomas demande une clé GPG pour transmettre le fichier de flux $SRC
EOF
index_line "API partenaires" "fichier de flux Gamma, clé GPG à transmettre"
actions_ouvertes "transmettre une clé GPG à Thomas Durand pour recevoir le fichier de flux, [[API partenaires]]"
