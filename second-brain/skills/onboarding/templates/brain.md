---
version: 1
racine: ~/SecondBrain
langue: fr  # langue de l'utilisateur : conversation, notes, résumés des passages planifiés
import_initial_jours: 30
max_elements_par_source: 150
cree_le: AAAA-MM-JJ
bilan_demarrage:  # rempli par la consolidation, environ 2 semaines après la création
historique: git  # git (si installé) ou sauvegardes ; choisi à l'onboarding
obsidian: oui  # oui / non ; sans Obsidian, on consulte le second brain par Claude
acces_conversations: non  # oui si toutes les conversations de Claude Desktop lisent et écrivent le second brain : plugin dans le compte + extension « Filesystem » (docs/toutes-les-conversations.md)
lecture_obsidian: non  # oui si le plugin Obsidian « MCP Connector » expose les coffres à Claude Desktop, en lecture seule (même guide, partie C)
---

# Configuration du second brain

## Profil
- Métier : <!-- ex. consultante freelance en stratégie produit -->
- Au quotidien : <!-- ce que la personne fait concrètement -->
- À retrouver facilement : <!-- besoins cochés à l'onboarding, ex. préparer mes 1:1, retrouver les décisions, ce que j'ai promis -->
- Centres d'intérêt / veille : <!-- sujets -->

## Compartiments
| Dossier | Description | Mode de routage |
|---|---|---|
| <!-- Client-Acme --> | <!-- mission produit 2026 --> | <!-- normal / strict --> |

Le dossier `_Triage/` reçoit tout ce qui n'a pas pu être classé avec certitude.

## Sources
| Source | Activée | Périmètre | Exclusions |
|---|---|---|---|
| Gmail | oui | compte <!-- adresse, sert aussi aux liens vers les mails --> ; tous les mails hors spam et corbeille, y compris archivés et importés d'autres boîtes (identifiés par label) | catégories Promotions, Réseaux sociaux, Notifications ; expéditeurs no-reply |
| Google Calendar | oui | tous les agendas affichés : principal, partagés, abonnés ou importés (ex. Acme, Acme - Présence, Globex) | agendas de jours fériés et d'anniversaires ; événements sans participant ni description |
| Google Drive | oui | dossiers suivis : <!-- liste --> | fichiers > 20 Mo, images, vidéos |
| Slack | oui | espace <!-- domaine, ex. acme.slack.com -->, identifiant <!-- T…, pour les liens qui ouvrent l'application -->, canaux suivis : <!-- liste -->, DMs : non | canaux de bots |
| Google Chat | non | <!-- compte Workspace -->, espaces : <!-- liste ou « tous » --> (serveur local `google-chat`, voir docs/google-chat.md) | messages purement sociaux |
| Granola | oui | compte <!-- adresse -->, espace <!-- nom -->. Politique : **mes réunions** → note complète ; **réunions d'équipe sans moi** → <!-- en bref (décisions et actions) / ignorées / en détail --> | doublons d'enregistrement |
| Fathom | oui | toutes les réunions (même politique que Granola pour un compte d'équipe) | |
| HubSpot | non | portail <!-- numéro, sert aux liens -->, propriétaire <!-- identifiant de l'utilisateur, trouvé par search_owners -->. Périmètre : <!-- mes affaires et ce qui leur est associé / tout le portail --> | engagements automatiques (ouvertures de mail, séquences, visites) |

<!-- Pour un 2e compte Granola : ligne « Granola (2e compte) », serveur `granola-perso`, source `granola_2` dans state.json (voir docs/granola-plusieurs-comptes.md). -->
<!-- « Activée : oui » seulement pour les outils cochés par l'utilisateur à l'onboarding (étape 1.1) et dont le connecteur répond. -->

## Outils souhaités
<!-- Outils tapés par l'utilisateur dans « Autre » et que le plugin ne lit pas encore (ex. Outlook, Teams, Notion), avec ce qui les couvre en partie (notifications par mail, agenda). À proposer quand le plugin les prendra en charge. -->
- 

## Agendas « présence »
<!-- Les agendas qui ne contiennent que des marqueurs de présence ne produisent pas de note : une ligne « Présent chez <compartiment> » dans le journal du jour. -->

## Planification
- Ingestion : toutes les 3 h, jours ouvrés
- Consolidation : vendredi 18 h
