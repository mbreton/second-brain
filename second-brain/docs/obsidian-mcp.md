# Lire le second brain depuis n'importe quelle conversation (Obsidian + MCP Connector)

> **Non testé en conditions réelles.** Les noms des réglages et des outils du plugin peuvent différer : suis ce que l'écran affiche, et corrige ce guide au premier essai.

## Le principe : Obsidian pour lire, le plugin second-brain pour écrire

- **Lecture** : le plugin communautaire Obsidian **MCP Connector** (`mcp-tools-istefox`, licence MIT) expose le coffre à Claude Desktop. Claude profite alors de ce qu'Obsidian sait du coffre : recherche plein texte, rétroliens et liens sortants, propriétés, requêtes Dataview, recherche sémantique sur l'ordinateur. Il répond mieux qu'en lisant les fichiers un par un, surtout dans une conversation qui n'a pas accès au disque.
- **Écriture** : seulement par les skills du plugin `second-brain` (ingestion, consolidation, structure, « garde ça »). Ils écrivent directement les fichiers en suivant le schéma, l'index, l'historique et l'isolation des compartiments. Le jeton MCP est donc **limité aux outils de lecture** : une écriture par ce canal contournerait toutes ces règles.

Limites :
- Obsidian doit être **ouvert** pour que Claude puisse lire (le serveur tourne dans Obsidian).
- C'est un plugin tiers, non vérifié par Anthropic ni par Obsidian.
- Toute conversation de Claude Desktop peut lire les compartiments exposés. Les règles du second brain (`CLAUDE.md`) ne sont pas chargées automatiquement : l'étape 4 les rappelle.

## 1. Installer le plugin (l'utilisateur, dans Obsidian)

C'est l'utilisateur qui installe : Claude ne télécharge ni n'exécute rien, et ne modifie aucun fichier de configuration d'Obsidian.

1. Dans Obsidian : **Paramètres → Plugins communautaires**. S'ils sont en mode restreint, cliquer sur « Activer les plugins communautaires ».
2. **Parcourir**, chercher « MCP Connector », vérifier que l'auteur est **istefox**, puis **Installer** et **Activer**.
3. Coffres : si la racine du second brain est ouverte comme un seul coffre, une installation suffit. Si chaque compartiment est un coffre, l'installer dans chaque coffre à exposer. Le plugin gère plusieurs coffres en même temps.

## 2. Créer un jeton en lecture seule

Dans les réglages du plugin :
1. créer un jeton (client) nommé « Claude Desktop » ;
2. dans **Limiter à certains outils** (« Limit to specific tools »), garder seulement les outils de lecture : lire une note, lister, rechercher (simple, structurée, sémantique), rétroliens, liens sortants, propriétés, requête Dataview. **Décocher** tout ce qui crée, modifie, déplace, renomme, supprime ou exécute une commande ;
3. dans **Dossiers masqués**, ajouter `.brain` (configuration et journaux) ; `.obsidian` et `.git` le sont déjà en général.

## 3. Brancher Claude Desktop

1. Dans les réglages du plugin, télécharger le fichier **.mcpb** du jeton « Claude Desktop ».
2. Le double-cliquer, ou le glisser dans la fenêtre de Claude Desktop, puis confirmer l'installation (fenêtre de Claude, souvent en anglais : choisir « Install »).
3. Le jeton est dans ce fichier : ne pas le coller dans une conversation, ne pas le partager.

**Vérification (lecture seule)** : dans une nouvelle conversation, demander à Claude la liste des outils du connecteur Obsidian. Aucun outil ne doit créer, modifier ou supprimer. S'il y en a, revenir à l'étape 2. Puis poser une question simple (« qui est <une personne de l'index> ? ») pour vérifier qu'il lit.

## 4. Rappeler les règles aux autres conversations

Proposer à l'utilisateur d'ajouter lui-même, dans **Claude → Paramètres → Profil → Préférences personnelles**, une phrase comme :

> Quand tu lis mon second brain par le connecteur Obsidian, lis d'abord son fichier CLAUDE.md et respecte-le : un seul compartiment par réponse, rien de ses notes dans un autre compartiment, aucun secret répété, et aucune écriture par ce connecteur.

C'est l'utilisateur qui l'ajoute : Claude ne modifie pas ses préférences.

## Retirer

Désinstaller l'extension dans Claude Desktop (Paramètres → Extensions), puis désactiver le plugin dans Obsidian. Le second brain n'est pas touché.
