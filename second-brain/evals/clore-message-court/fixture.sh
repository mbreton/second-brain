#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../_lib/base.sh"
base_vault
person "Julie Moreau" julie.moreau@acme.example "office manager" Acme '[]' \
  "- [ ] @Moi confirmer à Julie Moreau ma présence aux séminaires du 8-10/02 et du 31/05-2/06 (source : [slack, 2026-12-07](slack://channel?team=T0ACME&id=C0LOGIST&message=1796662975.739509))"
actions_ouvertes "confirmer à Julie Moreau ma présence aux séminaires du 8-10/02 et du 31/05-2/06, [[Julie Moreau]]"
