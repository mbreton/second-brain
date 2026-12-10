---
compartiment: <!-- Client-Acme -->
mode_routage: normal   # normal : le contenu peut servir à router si aucune règle ne s'applique | strict : règles explicites uniquement
priorite: 50           # en cas de conflit entre compartiments, le plus élevé gagne
---

# Règles de routage

Un élément va dans ce compartiment s'il correspond à **au moins une** règle ci-dessous, et à aucune exclusion.

**Comparaison des noms** (labels, agendas, canaux, dossiers) : sans tenir compte des majuscules ni des accents. Un nom écrit `Acme` correspond exactement à « Acme ». Un nom écrit `Acme*` correspond à tout ce qui **commence** par « Acme » : « Acme - Présence », le sous-label « Acme/Factures »…

**Ordre de fiabilité des règles**, utilisé quand deux compartiments revendiquent le même élément : compte, label Gmail, dossier Outlook ou agenda > adresse > domaine > personne clé > mots-clés. La règle la plus fiable l'emporte. À fiabilité égale, c'est `priorite` qui tranche.

## Comptes
<!-- Un compte entier qui n'appartient qu'à ce compartiment (souvent un 2e compte : perso, ancien employeur). Nom de la source tel qu'écrit dans brain.md. -->
- Comptes : <!-- Gmail (2e compte) perso@gmail.com ; Notion (2e compte) espace « Perso » -->
- Exceptions au compte : <!-- ce qui, dans ces comptes, n'appartient pas à ce compartiment et suit les autres règles : agenda « Famille », titre contenant « anniversaire », expéditeur école@exemple.fr -->

## Email
- Labels Gmail : <!-- Acme*  (mails importés d'une autre boîte, filtres…) -->
- Dossiers ou catégories Outlook : <!-- Acme* -->
- Domaines : <!-- @acme.com, @acme.fr -->
- Adresses : <!-- jane@partenaire.com -->

## Agenda
<!-- Identifier un agenda par son ID est fiable. Son nom l'est moins : l'API renvoie le nom d'origine
     (souvent une adresse email ou « Présence Camille »), pas le nom que l'utilisateur a pu lui donner dans Google Agenda.
     Indique l'ID, et en commentaire le nom que l'utilisateur voit. -->
- Agendas (ID) : <!-- camille.martin@acme.com  # « Acme » ; c_0a55…@group.calendar.google.com  # « Acme - Présence » -->
- Agendas (nom renvoyé par l'API) : <!-- Acme*  (à n'utiliser que si le nom est unique et stable) -->
- Un événement va aussi ici si un participant correspond à une règle Email (adresse ou domaine).

## Slack / Google Chat
- Workspaces : <!-- acme-corp -->
- Canaux ou espaces : <!-- #proj-acme -->
- Google Chat : <!-- tout le compte camille.martin@acme.com, ou des espaces précis -->

## Drive / OneDrive
- Dossiers : <!-- Clients/Acme -->

## Notion
- Espaces : <!-- « Acme » -->
- Pages ou bases (et tout ce qu'elles contiennent) : <!-- Projets Acme -->

## Réunions (Granola / Fathom)
- Espace ou compte Granola : <!-- espace « Acme » → ce compartiment (si le compte n'appartient qu'à cet employeur) -->
- Dossiers Granola : <!-- facultatif -->
- Sinon, routées selon les participants (règles Email) ou le titre.

## CRM (HubSpot)
- Portail : <!-- 12345678 → ce compartiment (un portail appartient en général à un seul employeur) -->
- Pipelines : <!-- facultatif, si un portail sert plusieurs compartiments -->
- Sinon, routé selon le domaine de l'entreprise associée (règles Email).

## Personnes clés
- <!-- Jane Doe – jane@acme.com – sponsor -->

## Mots-clés (pris en compte en mode normal seulement)
- <!-- Projet Phoenix, ACME-CRM -->

## Exclusions
- <!-- ex. newsletter@acme.com -->
