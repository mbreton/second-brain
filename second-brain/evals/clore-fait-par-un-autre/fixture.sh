#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../_lib/base.sh"
base_vault
person "Julie Moreau" julie.moreau@acme.example "directrice des opérations" Acme
cat > "Acme/Projets/Abonnement IA.md" <<'EOF'
---
type: projet
statut: actif
cree: 2026-11-12
maj: 2026-12-04
sources: ['https://notes.granola.ai/d/not_eval0000comex']
tags: [ia]
aliases: []
---

# Abonnement IA

## État actuel
Passage à une offre d'équipe décidé au comité du 4/12 ; instance de test à déployer.

## Actions ouvertes
- [ ] @Moi déployer l'instance Claude sur acme.example pour tester la nouvelle configuration (source : [granola, 2026-12-04](https://notes.granola.ai/d/not_eval0000comex))

## Historique
- 2026-12-04 – comité : passage à une offre d'équipe, sièges de test d'abord (source : [granola, 2026-12-04](https://notes.granola.ai/d/not_eval0000comex))
EOF
index_line "Abonnement IA" "offre d'équipe décidée, instance de test à déployer"
actions_ouvertes "déployer l'instance Claude sur acme.example pour tester la nouvelle configuration, [[Abonnement IA]]"
