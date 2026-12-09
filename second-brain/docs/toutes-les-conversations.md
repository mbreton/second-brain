# Brancher le second brain sur toutes les conversations de Claude Desktop

> **Guide pour Claude, qui accompagne l'utilisateur pas à pas.** Les libellés viennent de la documentation officielle (décembre 2026). Ils ne sont pas encore vérifiés sur un écran. Si l'écran affiche autre chose, suis l'écran et corrige ce guide.

## Ce que ça change

Sans branchement, une conversation ne voit le second brain que si on lui ajoute le dossier à chaque fois. Avec :

| Pièce | Ce qu'elle permet | Indispensable ? |
|---|---|---|
| **A. Le plugin second-brain dans le compte Claude** | les conversations savent répondre (« prépare mon point avec… ») et garder (« retiens que… ») en suivant les règles du second brain | oui |
| **B. L'extension « Filesystem »** (faite par Anthropic) | toute conversation peut **lire et écrire** dans le dossier du second brain, et seulement lui | oui |
| **C. Le plugin Obsidian « MCP Connector »** | recherche d'Obsidian (rétroliens, propriétés, recherche sémantique), en **lecture seule** | non, un plus |

A et B suffisent. C est un confort pour la recherche. Il a deux contraintes : Obsidian doit être ouvert, et l'installation se refait dans chaque compartiment (chaque coffre).

**Ce que Claude fait, ce que l'utilisateur fait.** Claude ouvre les bonnes pages, copie les chemins, ouvre les fichiers à installer et vérifie le résultat. L'utilisateur fait les clics qui ajoutent quelque chose à ses applications (« Installer », « Autoriser »). Claude ne clique jamais à sa place, ne télécharge ni n'exécute d'installeur, et ne modifie ni les fichiers d'Obsidian ni ses préférences Claude.

**Comment guider.** Donne **une étape à la fois** : ce qu'il voit, où cliquer (libellé exact, entre guillemets, avec la traduction si l'écran est en anglais), et ce qu'il doit voir après. Attends son « c'est fait » avant l'étape suivante. S'il bloque, demande-lui ce qu'il voit, ou une capture d'écran, plutôt que de répéter la même consigne.

## A. Ajouter le plugin au compte Claude

Un plugin installé seulement dans Claude Code n'apparaît pas dans les conversations. Il faut l'ajouter au compte, une fois pour toutes. Il suit ensuite l'utilisateur sur le web, l'application et le téléphone.

1. Dans Claude Desktop, menu de gauche : **« Personnaliser »** (« Customize »), puis l'onglet **« Plugins »**.
2. Si « second-brain » est déjà dans la liste, passer à B.
3. Sinon : **« Ajouter »** (« Add »), puis **« Ajouter une marketplace »** (« Add marketplace »), puis **« Depuis un dépôt »** (« Add from a repository »). Coller `mbreton/second-brain`. Copie-le pour lui avant (sur Mac : `printf 'mbreton/second-brain' | pbcopy`) et dis-lui qu'il n'a plus qu'à coller (Cmd+V).
4. Dans la marketplace ajoutée, installer **second-brain**.

Si son compte n'offre pas les plugins (offre ou réglage de son entreprise), passe à B quand même. Les conversations liront et écriront les fichiers avec les règles de `CLAUDE.md` (étape D), sans les skills.

## B. Installer l'extension « Filesystem » sur le dossier du second brain

1. Prépare le chemin : copie la racine du second brain (`printf '%s' '<racine absolue>' | pbcopy`).
2. Claude Desktop → **Paramètres** (Cmd+,) → **« Application de bureau »** (« Desktop app ») → **« Gérer »** (« Manage ») à côté de **« Extensions »**. Dans les anciennes versions, il y a directement un onglet **« Extensions »**.
3. **« Parcourir les extensions »** (« Browse extensions »), chercher **Filesystem**. Vérifier qu'elle est **faite par Anthropic** (« Made by Anthropic »), puis **« Installer »** (« Install »).
4. Dans ses réglages, **« Dossiers autorisés »** (« Allowed Directories ») : ajouter **uniquement la racine du second brain**, pas tout le dossier personnel. Dans la fenêtre de choix du dossier, Cmd+Maj+G puis Cmd+V colle le chemin copié à l'étape 1.
5. Vérifier que l'extension est **activée** (interrupteur), puis enregistrer.

Les compartiments restent étanches : c'est `CLAUDE.md` et les skills qui l'imposent, pas l'extension. Elle donne accès à tout le dossier, `.brain/` compris (configuration, journaux). Si l'utilisateur veut moins, il peut n'autoriser que certains compartiments. Dans ce cas, `brain.md` n'est pas lisible : les conversations demanderont le compartiment.

**Si l'extension n'est pas proposée** (application trop ancienne, entreprise qui bloque le catalogue) : propose de mettre l'application à jour, ou de demander à son administrateur. Pour un utilisateur à l'aise, une autre voie existe : déclarer le serveur dans le fichier de configuration de Claude Desktop. Fais-le seulement avec son accord explicite, et seulement si `node -v` répond 24 ou plus :
- sauvegarde d'abord `~/Library/Application Support/Claude/claude_desktop_config.json` (copie datée à côté) ;
- ajoute, sans toucher au reste du fichier, une entrée `mcpServers` → `second-brain-fichiers` avec `"command": "npx"` et `"args": ["-y", "@modelcontextprotocol/server-filesystem", "<racine absolue>"]` ;
- relis le fichier pour vérifier qu'il est valide ;
- dis-lui de **quitter complètement** Claude (Cmd+Q) puis de le rouvrir. Préviens que la conversation en cours s'arrêtera : fais-le en dernier.

## C. (Facultatif) Recherche Obsidian en lecture seule : « MCP Connector »

Plugin communautaire d'un développeur indépendant (istefox, licence MIT), non vérifié par Anthropic ni par Obsidian. Il ne sert qu'à **lire**. Les mises à jour passent par B et les skills.

Chaque compartiment est un coffre Obsidian : refais ces étapes **dans chaque compartiment** où il veut la recherche Obsidian. Commence par celui qu'il interroge le plus.

1. **Ouvrir la page du plugin dans le bon coffre.** Ouvre d'abord le coffre (`open "obsidian://open?vault=<nom du dossier du compartiment>"`), puis la page du plugin (`open "obsidian://show-plugin?id=mcp-tools-istefox"`). Si Obsidian affiche « Mode restreint » (« Restricted mode »), dis-lui de cliquer sur **« Activer les plugins communautaires »** (« Turn on community plugins »), puis rouvre la page.
2. Vérifier que l'auteur est **istefox**, puis **« Installer »** (« Install »), puis **« Activer »** (« Enable »).
3. **Limiter aux outils de lecture.** Paramètres d'Obsidian → **MCP Connector** → **« Access control »**. Il y a déjà un jeton nommé *Default*. Sur sa ligne, cocher **« Limit to specific tools »**, puis ne garder que :
   - les outils dont le nom commence par `get_`, `list_` ou `search_`, **sauf** `get_or_create_daily_note` (il crée une note) et `search_and_replace` (il modifie) ;
   - `tool_catalog`.
   Tout le reste est décoché : `create_…`, `append_…`, `patch_…`, `update_…`, `delete_…`, `rename_…`, `set_…`, et tout ce qui crée, modifie, déplace ou supprime.
4. **Masquer la mécanique du second brain.** Sous « MCP Tools », **« Folders hidden from MCP »** : ajouter `_brain`.
5. **Brancher Claude Desktop.** Sur la ligne du jeton, cliquer sur le bouton **« .mcpb »** et enregistrer le fichier dans Téléchargements. Ouvre-le ensuite pour lui : `open ~/Downloads/obsidian-mcp-connector-<coffre>.mcpb`. Vérifie d'abord le nom exact avec `ls ~/Downloads/*.mcpb`, et n'ouvre que le fichier qui vient d'être enregistré. Claude Desktop affiche alors l'installation : il clique sur **« Installer »** (« Install »). L'extension apparaît dans Paramètres → Extensions sous le nom `obsidian_<coffre>`.
6. Le fichier `.mcpb` contient le jeton : ne pas le partager ni le coller dans une conversation. Une fois installé, il peut le supprimer de Téléchargements.

Si le bouton « .mcpb » échoue (le plugin peut demander Node.js), ne cherche pas à contourner : arrête C. A et B suffisent.

## D. Rappeler les règles aux conversations

Les skills chargent les règles du second brain quand on leur parle de lui. Pour qu'une conversation les respecte même sans skill, propose à l'utilisateur d'ajouter lui-même, dans **Paramètres → Profil → Préférences personnelles** (« Personal preferences »), une phrase comme :

> Quand tu accèdes à mon second brain (dossier `<racine>` ou connecteur Obsidian), lis d'abord son fichier CLAUDE.md et respecte-le : un seul compartiment par réponse, rien de ses notes dans un autre compartiment, aucun secret répété, et aucune écriture par le connecteur Obsidian.

Copie-la pour lui (`pbcopy`). C'est lui qui la colle : Claude ne modifie pas ses préférences.

## Vérifier, ensemble

Demande-lui d'ouvrir une **nouvelle conversation** (onglet Chat, pas de dossier ajouté) et d'y taper, l'un après l'autre :
1. « À quels dossiers as-tu accès ? » : la racine du second brain doit apparaître. Claude demandera, souvent en anglais, la permission d'utiliser l'extension : préviens-le avant, et dis-lui de choisir d'autoriser (une fois, ou toujours s'il préfère ne plus être interrompu).
2. « Qui est <une personne de l'index> dans mon second brain ? » : une réponse sourcée, avec le compartiment.
3. Si C est installé : « Liste les outils du connecteur Obsidian. » Aucun ne doit créer, modifier ou supprimer. Sinon, retour à C.3.
4. « Retiens que <un petit fait sans importance> » : Claude doit dire dans quelle note il a écrit. Vérifie de ton côté que la note existe et que l'ajout est daté. Propose ensuite de le retirer si c'était un test.

Depuis la session d'onboarding, tu peux aussi regarder (en lecture seule) le dossier `~/Library/Application Support/Claude/Claude Extensions/` : une extension installée y a un sous-dossier. Si tu ne reconnais rien, fie-toi au test dans la conversation.

## Retirer

- B ou C : Paramètres → Extensions, désinstaller l'extension. Pour C, désactiver aussi le plugin dans Obsidian.
- A : Personnaliser → Plugins, désinstaller second-brain du compte. Avant, vérifie que les tâches planifiées trouvent encore les skills (plugin installé dans Claude Code, ou chemin du SKILL.md dans leur prompt).

Le second brain lui-même n'est jamais modifié par ces retraits.
