#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../_lib/base.sh"
base_vault
person "Thomas Durand" thomas.durand@gamma.example "CTO" Gamma '["[[Thomas Petit]]"]'
person "Thomas Petit" thomas.petit@acme.example "chef de produit" Acme '["[[Thomas Durand]]"]'
actions_ouvertes
