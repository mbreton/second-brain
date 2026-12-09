#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../_lib/base.sh"
base_vault
person "Karim Haddad" karim.haddad@acme.example "ingénieur sécurité" Acme
person "Paul Girard" paul.girard@acme.example "directeur général" Acme
cat > "Acme/Réunions/2026-12-04 Point sécurité.md" <<'EOF'
---
type: reunion
date: 2026-12-04
participants: ["[[Karim Haddad]]", "[[Paul Girard]]"]
sources: ['https://notes.granola.ai/d/not_eval0000secu']
tags: [securite]
---

# 2026-12-04 Point sécurité

Source : [granola](https://notes.granola.ai/d/not_eval0000secu)

## Résumé
- Centralisation des services : Cloudflare (environ 50 €/mois) ou Azure Front Door (300 €/mois) ; solution maison écartée.
- La sécurisation du SI sera le prochain chantier de Karim.

## Actions
- [ ] @Karim Haddad envoyer le comparatif Cloudflare / Azure Front Door
EOF
index_line "2026-12-04 Point sécurité" "Cloudflare ou Front Door ; sécurisation du SI à lancer"
actions_ouvertes
