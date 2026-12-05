# Couleurs de la vue graphe

La vue graphe d'Obsidian colore les notes avec des **groupes** : une recherche et une couleur. On colore par la propriété `type:` des notes, avec une couleur par **famille** de types, la même dans tous les compartiments. Ainsi, une personne est toujours bleue, quel que soit le métier ou le compartiment.

## Palette

Obsidian applique le **premier** groupe qui correspond : le groupe « déclassé » vient donc en tête, pour que ce qui est périmé apparaisse en gris pâle quel que soit son type.

| Ordre | Famille | Types concernés (exemples des presets) | Couleur | `rgb` |
|---|---|---|---|---|
| 1 | Déclassé | `statut: dormant`, `remplacée`, `annulée`, notes rangées dans `Archives/` | gris pâle `#D0D0D0` | 13684944 |
| 2 | Personnes | personne, candidat, manager, contact | bleu `#4C8BF5` | 5016565 |
| 3 | Organisations | organisation, compte, client, prospect, fournisseur | turquoise `#26A69A` | 2533018 |
| 4 | Suivi | projet, initiative, mission, dossier, opportunité, poste, investissement | vert `#43A047` | 4431943 |
| 5 | Décisions | decision | orange `#FB8C00` | 16485376 |
| 6 | Réunions | reunion | violet `#8E24AA` | 9315498 |
| 7 | Rituels | rituel, comité | mauve `#BA68C8` | 12216520 |
| 8 | Échéances | echeance | rouge `#E53935` | 15022389 |
| 9 | Connaissances | sujet, source, publication, cours, livrable, piece | jaune `#F9A825` | 16361509 |
| 10 | Journal | journal | gris `#9E9E9E` | 10395294 |
| 11 | Synthèses | synthese | gris foncé `#616161` | 6381921 |

Un type qui n'est dans aucune famille rejoint la plus proche (un « chantier » est du suivi, un « partenaire » une organisation). S'il n'en a aucune, il n'a pas de groupe et reste de la couleur par défaut.

## Requêtes

Une famille ne contient que les types **définis dans le `schema.md` du compartiment** (ou de tous les compartiments si la racine est ouverte comme un seul coffre). Plusieurs types se combinent avec `OR`. Écris les valeurs exactement comme dans les notes (souvent sans accent : `decision`, `reunion`).

- Déclassé : `[statut:dormant] OR [statut:remplacée] OR [statut:annulée] OR path:Archives/`
- Une famille : `[type:projet] OR [type:initiative]`

## Fichier à écrire

`<coffre>/.obsidian/graph.json`, clé `colorGroups`, un objet par famille utilisée, dans l'ordre du tableau :

```json
{"query": "[type:personne]", "color": {"a": 1, "rgb": 5016565}}
```

- **Le coffre** : chaque dossier de compartiment (et `_Triage/` n'en a pas besoin). Si l'utilisateur a ouvert la racine comme un seul coffre (il y a un `.obsidian/` à la racine), écris-y aussi, avec les types de tous les compartiments.
- **Si le fichier existe**, ne modifie que `colorGroups`, et garde les autres réglages. Garde aussi les groupes que l'utilisateur a créés lui-même (requête qui n'est pas de la forme ci-dessus) : ils viennent après les nôtres.
- **Si le fichier n'existe pas**, crée-le avec la seule clé `colorGroups` : Obsidian complète le reste.
- Obsidian garde ses réglages en mémoire. S'il est ouvert, dis à l'utilisateur d'utiliser la commande « Recharger l'application sans enregistrer » (palette de commandes, `Cmd+P` ou `Ctrl+P`) pour voir les couleurs ; sinon, elles apparaîtront à la prochaine ouverture.
- Montre la légende à l'utilisateur en une ligne : « Personnes en bleu, initiatives en vert, décisions en orange… ». Elle est aussi visible dans Obsidian : vue graphe, réglages (roue crantée), « Groupes ».
