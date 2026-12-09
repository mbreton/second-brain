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

**Automatise d'abord, explique ensuite.** Tout ce qu'une commande peut faire, fais-le toi-même : l'utilisateur n'a qu'à cliquer sur « Autoriser » quand Claude demande la permission de lancer la commande (préviens-le avant, en une phrase). C'est le cas de l'accès aux fichiers (B, par la configuration de Claude Desktop), de l'ouverture des pages d'Obsidian et des fichiers à installer (C). Ce qui ne passe que par l'interface d'une application (ajouter le plugin au compte, cliquer sur « Installer » dans Obsidian) : explique les clics précisément. **Jamais de « je copie, tu colles »** : ne mets rien dans son presse-papiers pour lui demander de coller. S'il doit saisir un texte court, dis-lui quoi taper. Tu ne télécharges ni n'exécutes d'installeur et ne modifies pas les fichiers d'Obsidian.

**Comment guider.** Donne **une étape à la fois** : ce qu'il voit, où cliquer (libellé exact, entre guillemets, avec la traduction si l'écran est en anglais), et ce qu'il doit voir après. Attends son « c'est fait » avant l'étape suivante. S'il bloque, demande-lui ce qu'il voit, ou une capture d'écran, plutôt que de répéter la même consigne.

**Ordre.** A, puis C si choisi, puis D si besoin, et **B en dernier** : il faut ensuite quitter et rouvrir Claude Desktop, ce qui arrête la conversation en cours. La vérification se fait après, dans une nouvelle conversation.

## A. Ajouter le plugin au compte Claude

Un plugin installé seulement dans Claude Code n'apparaît pas dans les conversations. Il faut l'ajouter au compte, une fois pour toutes. Il suit ensuite l'utilisateur sur le web, l'application et le téléphone.

1. Dans Claude Desktop, menu de gauche : **« Personnaliser »** (« Customize »), puis l'onglet **« Plugins »**.
2. Si « second-brain » est déjà dans la liste, passer à l'étape suivante.
3. Sinon : **« Ajouter »** (« Add »), puis **« Ajouter une marketplace »** (« Add marketplace »), puis **« Depuis un dépôt »** (« Add from a repository »). Taper `mbreton/second-brain` et valider.
4. Dans la marketplace ajoutée, installer **second-brain**.

Si son compte n'offre pas les plugins (offre ou réglage de son entreprise), passe à B quand même. Les conversations liront et écriront les fichiers avec les règles de `CLAUDE.md` (étape D), sans les skills.

## B. Brancher l'accès aux fichiers du second brain (en dernier)

**Par défaut, Claude l'installe lui-même** si Node.js 24 ou plus est installé (`node -v`). Il déclare le serveur de fichiers officiel (`@modelcontextprotocol/server-filesystem`, celui de l'extension « Filesystem »), limité à la racine du second brain, dans la configuration de Claude Desktop. L'utilisateur autorise la commande, puis quitte et rouvre Claude.
1. Préviens : « Claude va te demander d'autoriser une modification de sa configuration : choisis Autoriser. Ensuite, il faudra quitter Claude (Cmd+Q) et le rouvrir, ce qui fermera cette conversation. »
2. En une seule commande (script Python, par exemple) : sauvegarde `~/Library/Application Support/Claude/claude_desktop_config.json` (copie datée à côté), puis lis le JSON, ajoute ou remplace **seulement** `mcpServers.second-brain-fichiers` par `{"command": "<chemin absolu de npx>", "args": ["-y", "@modelcontextprotocol/server-filesystem@<version actuelle sur npm>", "<racine absolue>"], "env": {"PATH": "<dossier de node>:/usr/bin:/bin"}}`, et réécris le fichier sans toucher au reste (Claude Desktop y range aussi ses préférences). Claude Desktop ne voit pas le PATH du terminal : le chemin absolu de `npx` et le `PATH` de `env` (dossier qui contient `node`) évitent qu'ils ne soient pas trouvés. Préfère un Node « global » (`/opt/homebrew/bin`) à celui d'un gestionnaire de versions, qui peut changer de chemin. Relis le fichier pour vérifier qu'il est valide.
3. Dis-lui de **quitter complètement** Claude (menu Claude → Quitter, ou Cmd+Q), de le rouvrir, puis de faire la vérification ci-dessous. Si l'accès n'apparaît pas, Claude Desktop a pu réécrire sa configuration : relance la commande depuis une nouvelle session, puis redémarre encore.

**Sinon, par l'extension** (pas de Node.js 24, ou il préfère l'interface) :
1. Claude Desktop → **Paramètres** (Cmd+,) → **« Application de bureau »** (« Desktop app ») → **« Gérer »** (« Manage ») à côté de **« Extensions »**. Dans les anciennes versions, il y a directement un onglet **« Extensions »**.
2. **« Parcourir les extensions »** (« Browse extensions »), chercher **Filesystem**. Vérifier qu'elle est **faite par Anthropic** (« Made by Anthropic »), puis **« Installer »** (« Install »).
3. Dans ses réglages, **« Dossiers autorisés »** (« Allowed Directories ») : ajouter **uniquement la racine du second brain**, pas tout le dossier personnel. Dis-lui où naviguer dans la fenêtre de choix (par exemple : son dossier personnel, puis `second-brain`).
4. Vérifier que l'extension est **activée** (interrupteur), puis enregistrer.

Les compartiments restent étanches : c'est `CLAUDE.md` et les skills qui l'imposent, pas l'extension. Elle donne accès à tout le dossier, `.brain/` compris (configuration, journaux). Si l'utilisateur veut moins, il peut n'autoriser que certains compartiments. Dans ce cas, `brain.md` n'est pas lisible : les conversations demanderont le compartiment.

**Si ni l'un ni l'autre n'est possible** (pas de Node.js 24, catalogue bloqué par son entreprise) : il ajoutera le dossier aux conversations au cas par cas.

## C. (Facultatif) Recherche Obsidian en lecture seule : « MCP Connector »

Plugin communautaire d'un développeur indépendant (istefox, licence MIT), non vérifié par Anthropic ni par Obsidian. Il ne sert qu'à **lire**. Les mises à jour passent par B et les skills.

Chaque compartiment est un coffre Obsidian : refais ces étapes **dans chaque compartiment** où il veut la recherche Obsidian. Commence par celui qu'il interroge le plus.

1. **Ouvrir la page du plugin dans le bon coffre.** Ouvre d'abord le coffre (`open "obsidian://open?vault=<nom du dossier du compartiment>"`), puis la page du plugin (`open "obsidian://show-plugin?id=mcp-tools-istefox"`). Si Obsidian affiche « Mode restreint » (« Restricted mode »), dis-lui de cliquer sur **« Activer les plugins communautaires »** (« Turn on community plugins »), puis rouvre la page.
2. Vérifier que l'auteur est **istefox**, puis **« Installer »** (« Install »), puis **« Activer »** (« Enable »).
3. **Limiter aux outils de lecture.** Paramètres d'Obsidian → **MCP Connector** → section **« MCP Tools »** → **« Disabled MCP tools »** : cliquer sur le bouton **« Disable write operations »** (désactiver les écritures), qui coche d'un coup tous les outils qui créent, modifient, déplacent ou suppriment. Vérifier ensuite que `get_or_create_daily_note` et `search_and_replace` sont bien cochés (désactivés). Le changement s'applique au rechargement du plugin : désactiver puis réactiver MCP Connector dans Paramètres → Plugins communautaires.
4. **Masquer la mécanique du second brain.** Dans la même section, **« Folders hidden from MCP »** : ajouter `_brain`. Tu peux vérifier en lecture seule dans `<coffre>/.obsidian/plugins/mcp-tools-istefox/data.json` (`mcpTools.excludedFolders`, `toolToggle.disabled`), sans jamais afficher ni copier les jetons qui s'y trouvent.
5. **Node.js « global ».** Le bouton « .mcpb » reste **grisé** tant que le plugin ne trouve pas Node.js. Il le cherche seulement aux emplacements habituels (`/opt/homebrew/bin/node`, `/usr/local/bin/node`), pas dans un gestionnaire de versions (mise, nvm, fnm, asdf). Vérifie avec `ls /opt/homebrew/bin/node /usr/local/bin/node`. S'il manque : avec Homebrew, propose de lancer `brew install node` (s'il refuse que tu le lances, donne-lui la commande à lancer dans un terminal) ; sinon, le bouton « Install Node.js » du plugin ouvre la page de téléchargement officielle, et c'est lui qui installe. Ensuite, dans Paramètres → MCP Connector → « Claude Desktop integration », **« Verify again »** (vérifier à nouveau).
6. **Brancher Claude Desktop.** Section **« Access Control »**, ligne du jeton *Default* : cliquer sur le bouton **« .mcpb »** et enregistrer le fichier dans Téléchargements, sans changer son nom. Ouvre-le ensuite pour lui : vérifie le nom exact avec `ls -t ~/Downloads/*.mcpb | head`, puis `open` sur le fichier qui vient d'être enregistré. Claude Desktop affiche l'installation : il clique sur **« Installer »** (« Install »). L'extension apparaît dans Paramètres → Extensions.
7. Une fois installé, il peut supprimer le fichier `.mcpb` de Téléchargements.

Si le bouton « .mcpb » reste grisé ou échoue malgré Node.js, ne cherche pas à contourner : arrête C. A et B suffisent.

## D. Rappeler les règles aux conversations (si A n'a pas pu se faire)

Avec le plugin dans le compte (A), les skills chargent les règles du second brain dès qu'on leur parle de lui : rien à faire. Sans lui, pour qu'une conversation les respecte, propose à l'utilisateur d'ajouter lui-même, dans **Paramètres → Profil → Préférences personnelles** (« Personal preferences »), une phrase comme :

> Quand tu accèdes à mon second brain (dossier `<racine>` ou connecteur Obsidian), lis d'abord son fichier CLAUDE.md et respecte-le : un seul compartiment par réponse, rien de ses notes dans un autre compartiment, aucun secret répété, et aucune écriture par le connecteur Obsidian.

C'est lui qui l'ajoute : Claude ne modifie pas ses préférences.

## Vérifier, ensemble

Demande-lui d'ouvrir une **nouvelle conversation** (onglet Chat, pas de dossier ajouté) et d'y taper, l'un après l'autre :
1. « À quels dossiers as-tu accès ? » : la racine du second brain doit apparaître. Claude demandera, souvent en anglais, la permission d'utiliser l'accès aux fichiers : préviens-le avant, et dis-lui de choisir d'autoriser (une fois, ou toujours s'il préfère ne plus être interrompu).
2. « Qui est <une personne de l'index> dans mon second brain ? » : une réponse sourcée, avec le compartiment.
3. Si C est installé : « Liste les outils du connecteur Obsidian. » Aucun ne doit créer, modifier ou supprimer. Sinon, retour à C.3.
4. « Retiens que <un petit fait sans importance> » : Claude doit dire dans quelle note il a écrit. Vérifie de ton côté que la note existe et que l'ajout est daté. Propose ensuite de le retirer si c'était un test.

Depuis une session qui a accès à l'ordinateur, tu peux aussi regarder, en lecture seule, `mcpServers` dans `claude_desktop_config.json`, et le dossier `~/Library/Application Support/Claude/Claude Extensions/` (une extension installée y a un sous-dossier). Si tu ne reconnais rien, fie-toi au test dans la conversation.

## Retirer

- B : retirer `second-brain-fichiers` de `mcpServers` (sauvegarde d'abord), ou désinstaller l'extension dans Paramètres → Extensions, puis redémarrer Claude.
- C : Paramètres → Extensions, désinstaller l'extension. Pour C, désactiver aussi le plugin dans Obsidian.
- A : Personnaliser → Plugins, désinstaller second-brain du compte. Avant, vérifie que les tâches planifiées trouvent encore les skills (plugin installé dans Claude Code, ou chemin du SKILL.md dans leur prompt).

Le second brain lui-même n'est jamais modifié par ces retraits.
