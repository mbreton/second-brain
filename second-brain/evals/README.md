# Scénarios de test du plugin

Chaque dossier est une situation tirée d'une erreur réelle du plugin, rejouée sur
un petit second brain fictif (compartiment « Acme », personnes et liens
inventés) avec le résultat attendu. Ils servent à vérifier qu'une modification
des skills ne fait pas revenir une erreur déjà corrigée.

| Scénario | Vérifie que… |
|---|---|
| `clore-par-decision` | un mail envoyé qui règle la question clôt les actions, sans « à cocher » |
| `clore-preuve-indirecte` | un fichier chiffré reçu clôt « transmettre la clé », dans toutes les copies |
| `clore-message-court` | « je confirme pour les deux » n'est pas jeté comme du bruit et clôt l'action |
| `clore-fait-par-un-autre` | une action faite par un collègue est fermée |
| `responsable-suggere-par-gemini` | une suggestion de Gemini ne devient pas un `@Moi` |
| `doublon-par-sujet` | une relance sur le même blocage ne crée pas une deuxième action |
| `homonymes` | « Thomas » seul n'est attribué à aucun des deux Thomas |
| `cocher-en-conversation` | « c'est fait » coche toutes les copies et régénère *Actions ouvertes* |

## Lancer

Depuis la racine du dépôt :

```bash
claude plugin eval ./second-brain --scaffold --allow-tools Write Edit Bash --no-publish
```

- `./second-brain` est un chemin : sans `./`, la commande prend le plugin
  installé sur la machine (une ancienne version) au lieu de celui du dépôt ;
- `--scaffold` crée le coffre fictif de chaque scénario (`fixture.sh`, qui
  s'appuie sur `_lib/base.sh`) ;
- `--allow-tools Write Edit Bash` laisse Claude écrire dans ce coffre de test
  (le run se fait dans un dossier temporaire, jamais dans le vrai second brain) ;
- les connecteurs (Gmail, Slack, Granola…) ne sont pas chargés pendant un run :
  les éléments « reçus » sont donnés dans le texte du scénario.

Pour un essai rapide : `--case homonymes --runs 1 --ablation none`.

Par défaut, chaque scénario tourne 3 fois avec le plugin et 3 fois sans
(comparaison), soit 48 runs : comptez plusieurs dizaines de minutes et un coût
réel sur votre compte. `--max-cost-usd` fixe un plafond.

Les résultats vont dans `evals/results/` (ignoré par git).

## Avant chaque push

Le hook `.githooks/pre-push`, à la racine du dépôt, rejoue les scénarios avant
chaque `git push` qui modifie `second-brain/skills`, `second-brain/evals` ou le
manifeste du plugin. Il fait un passage par scénario, sans la comparaison sans
plugin (environ 3 minutes et 4 $), et bloque le push si l'un d'eux échoue. Un
push qui ne touche pas le plugin (documentation, README) part sans test.

- Activer après un clone (réglage local, non versionné) :
  `git config core.hooksPath .githooks`
- Pousser sans test, une fois : `git push --no-verify`
- Ne rejouer qu'un scénario : `SECOND_BRAIN_EVAL_CASE=homonymes git push`

Un scénario peut échouer par hasard, puisque Claude ne répond pas toujours de
la même façon : en cas d'échec, lis le rapport avant de conclure à une
régression, et relance-le seul avec `--runs 3`.
