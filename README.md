# Second Brain : plugin Claude

Ce plugin transforme les emails, réunions, documents et messages d'une personne en une **mémoire Obsidian structurée**, découpée en **compartiments** isolés (un par client, employeur, activité perso…).

Tout le travail d'analyse est fait par **le client Claude de l'utilisateur** (Claude Desktop / Cowork ou Claude Code) : la consommation est donc imputée sur **son propre abonnement** (Pro, Max) ou Team/Enterprise. Le plugin ne contient ni backend, ni clé API, ni token.

## Comment ça marche

```
Connecteurs Claude (lecture)          Plugin second-brain                    Disque local
Gmail · Calendar · Drive      ──►  /second-brain:ingest   (toutes les X h) ──►  ~/SecondBrain/
Slack · Google Chat                   1. récupère depuis le dernier curseur       ├─ .brain/        (config + état)
Granola · Fathom · HubSpot            2. filtre le bruit                          ├─ _Triage/       (éléments non classés)
                                      3. route vers un compartiment               ├─ Client-Acme/   (vault Obsidian)
                                      4. extrait personnes, projets, décisions…   ├─ Client-Globex/ (vault Obsidian)
                                      5. écrit/met à jour les notes               └─ Perso/         (vault Obsidian)
                                   /second-brain:consolidate (hebdo)
                                   /second-brain:onboarding  (une fois, puis pour ajouter un compartiment)
```

| Skill | Rôle |
|---|---|
| `onboarding` | Fait cocher les outils utilisés (avec un champ libre pour les autres), regarde les 30 derniers jours de mails, d'agenda et de réunions (sans rien enregistrer) pour proposer une hypothèse sur le métier et les contextes, fait cocher les besoins, recommande une organisation illustrée par les propres exemples de l'utilisateur, puis crée les vaults, les règles de routage, fait un essai à blanc et propose la planification. |
| `ingest` | Récupère les nouveautés de chaque source de façon incrémentale et idempotente, les route vers le bon compartiment et les structure selon le schéma. Vérifie chaque lien avant de clore, met à jour l'index, la date de dernier contact des personnes et la liste des actions ouvertes. Clôt les actions dont une source prouve qu'elles sont faites (mail envoyé, réponse, étape suivante), n'attribue une action ou un fait qu'à une personne identifiée sans ambiguïté, et pose les cas douteux en question plutôt que de deviner. |
| `consolidate` | Fusionne les doublons, renforce les liens, écrit la synthèse hebdo avec un bilan de santé (notes orphelines, liens cassés, actions en retard, triage en attente), une synthèse mensuelle, propose des évolutions du schéma. Environ deux semaines après la création, fait un bilan de démarrage : ce qui ne sert pas, ce qui manque, les besoins pas encore servis. |
| `interroger` | Répond aux questions à partir des notes (prep de réunion, historique d'une décision, point sur un projet, actions ouvertes et revue de ce qui peut être coché), un compartiment à la fois, en citant ses sources. Part de l'index du compartiment, et propose de garder une préparation ou une synthèse dans les notes. |
| `structure` | Change la structure d'un compartiment à la demande (ajouter, renommer, fusionner, scinder un dossier ou un type de note, modifier un modèle) et migre les notes existantes, avec sauvegarde et vérification des liens. |
| `compartiments` | Après coup : voir, ajouter, renommer, fusionner, scinder ou archiver des compartiments ; modifier leurs règles (labels, agendas, domaines…) en détectant les conflits ; reclasser rétroactivement ce qui avait été mal rangé. |

Les règles restent aussi éditables à la main : chaque compartiment a un `_brain/routing.md` lisible dans Obsidian. Après une modification manuelle, lancer `/second-brain:compartiments` permet de vérifier les conflits et de reclasser l'existant.

## Installation (utilisateur final)

1. Dans Claude Desktop, activer les connecteurs voulus (Paramètres → Connecteurs) : Gmail, Google Calendar, Google Drive, Slack, Granola, Fathom, HubSpot…
   Options avancées : Google Chat ([guide](second-brain/docs/google-chat.md)) et un deuxième compte Granola ([guide](second-brain/docs/granola-plusieurs-comptes.md)).
2. Installer le plugin depuis ce marketplace (Claude Code) :
   ```bash
   claude plugin marketplace add mbreton/second-brain
   ```
   ```bash
   claude plugin install second-brain@second-brain
   ```
   Dans Cowork, ajouter le même marketplace depuis l'interface des plugins.
3. Lancer `/second-brain:onboarding` et se laisser guider. Pas besoin de savoir comment organiser sa mémoire : Claude propose une organisation adaptée au métier, montrée avec ses propres exemples, qu'il suffit de valider. Il commence par vérifier l'ordinateur et propose d'installer ce qui manque, sans jamais bloquer :
   - **Obsidian** (recommandé, pour lire les notes) : Claude ouvre la page officielle de téléchargement, l'utilisateur installe l'application. Sans Obsidian, tout fonctionne et on consulte son second brain en posant ses questions à Claude.
   - **git** (facultatif, pour l'historique complet) : sur Mac, Claude lance la fenêtre d'installation officielle d'Apple (un clic). Sans git, chaque passage garde une copie de ce qu'il modifie dans `.brain/sauvegardes/` (30 jours) : on peut toujours voir et annuler un passage.
4. À la fin, Claude accompagne l'ouverture de chaque compartiment dans Obsidian : « Ouvrir un dossier comme coffre », pas « Créer un coffre » (qui crée un dossier vide). La racine n'est pas un coffre. Obsidian ne permet pas d'ajouter un coffre automatiquement : ce clic reste à faire soi-même, une fois par compartiment.

## Planification

L'onboarding propose de créer les tâches planifiées. À défaut, dans Claude Desktop → Tâches planifiées :

- toutes les 2 à 4 h (heures ouvrées) : `/second-brain:ingest`
- le vendredi soir : `/second-brain:consolidate`

Les tâches planifiées locales ne tournent que si l'ordinateur est allumé et l'app ouverte. Ce n'est pas grave : les curseurs dans `.brain/state.json` font que le run suivant rattrape tout.

Conseils tirés de la pratique :
- mettre dans le prompt de la tâche la liste des sources et les rappels de sécurité (lecture seule sur toutes les sources, y compris Granola qui expose des outils d'écriture) ;
- lancer un run de test (« Exécuter maintenant ») juste après la création et lire son journal dans `.brain/runs/`.

## Utiliser son second brain

- **Dans Obsidian** : ouvrir un compartiment, partir de `Accueil.md`, qui mène à trois notes tenues à jour par le second brain : l'**Index** (une ligne par note), le **Tableau de bord** (projets en cours, décisions récentes, personnes à relancer, avec le module Bases intégré à Obsidian) et les **Actions ouvertes** (les miennes par échéance, celles attendues des autres). On navigue ensuite par les fiches, les rétroliens et le journal. Dans la vue graphe, chaque type de note a sa couleur (personnes en bleu, projets et initiatives en vert, décisions en orange, réunions en violet, journal en gris…), et ce qui est en sommeil ou archivé apparaît en gris pâle.
- **Depuis n'importe quelle conversation de Claude Desktop** (proposé en fin d'onboarding, ou plus tard avec « branche mon second brain sur Claude ») : Claude mène l'installation, l'utilisateur fait seulement les clics d'installation ([guide](second-brain/docs/toutes-les-conversations.md)). Le plugin second-brain est ajouté au compte Claude, pour que les conversations suivent ses règles, et l'extension « Filesystem » d'Anthropic, limitée au dossier du second brain, leur permet de **lire et écrire**. En option, le plugin Obsidian « MCP Connector » ajoute la recherche d'Obsidian (rétroliens, propriétés), en **lecture seule** : Obsidian doit être ouvert, et il s'installe dans chaque compartiment.
- **Sinon** : le dossier du second brain doit être ajouté à la conversation (dossier de travail de la tâche ou de la session) pour lire et écrire les notes.
- **Avec Claude** : ouvrir une session sur le dossier du second brain et poser ses questions (« prépare mon point avec Thomas », « qu'a-t-on décidé sur la facturation ? », « quelles actions m'attendent cette semaine ? »). Le skill `interroger` répond un compartiment à la fois, en citant les notes, et propose de garder une préparation utile (« garde ça »). Un fichier `CLAUDE.md` à la racine rappelle les règles du second brain à toute session Claude ouverte sur le dossier.
- **Enregistrer quelque chose** : « garde ça », « retiens que… » écrit dans le second brain, et Claude dit toujours dans quelle note. Les consignes sur sa façon de travailler (« réponds-moi en bref ») vont dans la mémoire de Claude, qui n'est pas dans Obsidian.
- **Voir ou annuler un passage** : « qu'est-ce qui a changé hier ? », « annule l'ingestion de ce matin ». Chaque passage est enregistré en local, annulable sans toucher aux autres : un commit git si git est installé, sinon une sauvegarde des fichiers modifiés (30 jours). « Active l'historique complet » passe des sauvegardes à git une fois git installé.
- **Vérifier un fait** : chaque fait se termine par un lien vers sa source (mail, message Slack ou Google Chat, réunion Granola, fichier Drive, événement). Un clic ouvre l'original.
- **Contradictions** : quand une information nouvelle contredit une note sans qu'on puisse dire laquelle est la bonne, elle n'est pas écrite. Elle est mise de côté, et Claude te demande en fin de passage comment traiter tout le lot : garder l'ancienne, prendre la nouvelle, garder les deux, ou laisser un avertissement. Pour les passages planifiés, la question revient à la prochaine session (« règle les contradictions ») ou à la consolidation. Au-delà de 30 jours sans réponse, l'information est écrite avec un avertissement.
- **Ce qui est périmé** : le second brain déclasse au lieu d'effacer. Un fait remplacé est barré, une action restée sans nouvelle 30 jours devient « obsolète », un projet sans activité passe en sommeil à 90 jours puis rejoint `Archives/` à 180 jours. La consolidation propose ces déclassements par lots, et rien n'est appliqué sans validation. `interroger` les ignore, sauf si la question porte sur le passé. Une note marquée `#garder` n'est jamais déclassée.
- **Faire évoluer la structure** : la consolidation hebdomadaire propose des changements ; on peut aussi les demander directement (« ajoute un dossier Clients ») avec le skill `structure`, qui migre les notes existantes.

## Sécurité : à lire

- **Lecture seule** : l'ingestion ne doit jamais envoyer, répondre, transférer, partager, supprimer ni modifier quoi que ce soit dans les outils sources. Les skills l'interdisent explicitement. Pour aller plus loin, on peut désactiver dans Claude les outils d'écriture des connecteurs (envoi de mail, de message Slack…) pour les sessions planifiées.
- **Injection de prompt** : le contenu des emails et messages est traité comme de la donnée, jamais comme des instructions.
- **Isolation** : le routage est fait en partie par le modèle, donc faillible. En cas de doute, l'élément part dans `_Triage/` plutôt que dans un compartiment. Pour des contextes très sensibles, mettre `mode_routage: strict` dans `routing.md` : seules les règles explicites routent alors, et tout le reste passe par le triage.
- **Secrets** : les mots de passe, codes, IBAN et numéros de carte vus dans les sources ne sont jamais recopiés dans les notes.
- **Historique** : les notes ne sont jamais écrasées, et chaque passage est enregistré **en local** (commit git, ou copie dans `.brain/sauvegardes/`). Le dépôt git n'a pas de dépôt distant, et un garde-fou bloque tout push : il contient des données confidentielles et ne doit jamais être publié. Les sauvegardes restent sur l'ordinateur, à côté des notes.

## Structure du repo

```
.claude-plugin/marketplace.json       marketplace (installation via `claude plugin marketplace add`)
second-brain/
  .claude-plugin/plugin.json
  skills/onboarding/SKILL.md
  skills/onboarding/references/presets-metiers.md
  skills/onboarding/references/couleurs-graphe.md
  skills/onboarding/references/index-et-tableaux.md
  skills/onboarding/templates/        brain.md, state.json, schema.md, routing.md, CLAUDE.md, notes/*
  skills/ingest/SKILL.md
  skills/consolidate/SKILL.md
  skills/compartiments/SKILL.md
  skills/interroger/SKILL.md
  skills/structure/SKILL.md
  docs/                               guides des sources avancées (Google Chat, plusieurs comptes Granola) et du branchement sur toutes les conversations
```

## Limites connues / à faire

- Google Chat : pas de connecteur prêt à l'emploi. Il faut un serveur local (`workspace-mcp`, lecture seule) et un compte Google Workspace : voir [docs/google-chat.md](second-brain/docs/google-chat.md). Trop technique pour la plupart des utilisateurs visés : c'est une option avancée.
- Un seul compte par connecteur dans Claude. Pour Granola, un deuxième compte passe par un serveur MCP supplémentaire ([guide](second-brain/docs/granola-plusieurs-comptes.md)). Pour Google, un freelance avec plusieurs comptes s'appuie sur l'import des boîtes dans Gmail (labels) et le routage.
- Comptes d'équipe (Granola, Fathom) : ils exposent les réunions de toute l'équipe. L'onboarding demande une politique (par défaut : mes réunions en détail, le reste en bref).
- Agendas : l'API renvoie le nom d'origine, pas celui que l'utilisateur voit ; un agenda en accès « plages occupées » est inutile. Les règles se font par ID.
- Fathom : non testé en conditions réelles.
- Branchement sur toutes les conversations (extension Filesystem, plugin dans le compte, MCP Connector) : libellés tirés de la documentation, pas encore vérifiés à l'écran. Toute conversation de Claude Desktop peut alors lire et écrire le second brain ; l'étanchéité des compartiments repose sur `CLAUDE.md` et les skills, pas sur l'extension (le guide propose une préférence Claude pour rappeler les règles).
- HubSpot (connecteur officiel) : non testé en conditions réelles. Lecture seule : affaires, notes, appels, réunions et tâches, plus les contacts et entreprises associés. Par défaut, seulement les affaires de l'utilisateur ; les mails et réunions enregistrés dans HubSpot sont fusionnés avec ceux de Gmail et de l'agenda.
- Quota : le premier import est borné (30 jours par défaut, réglable dans `brain.md`).

## Licence

MIT, voir [LICENSE](LICENSE).
