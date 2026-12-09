# Index, tableau de bord et actions ouvertes

Trois notes générées à la racine de chaque compartiment, à côté d'`Accueil.md`, qui les lie en premier. Elles sont **écrites par le second brain** : chacune le dit en tête, et l'utilisateur n'a pas à les modifier.

**Chemins** : si la racine du second brain est ouverte comme un seul coffre (il y a un `.obsidian/` à la racine), Obsidian voit les chemins depuis la racine : préfixe-les par `<Compartiment>/`. Sinon (chaque compartiment ouvert comme coffre), n'en mets pas. Le même choix vaut pour les couleurs du graphe.

## 1. `Index.md` : le catalogue du compartiment

Une ligne par note, pour trouver vite la bonne note sans tout relire (c'est par lui que `interroger` commence). Format :

```markdown
# Index – <Compartiment>

> Tenu à jour par le second brain à chaque passage. Une ligne par note : ce qu'elle contient aujourd'hui.

## Initiatives
- [[Abonnement Claude Enterprise]] : contrat Enterprise jusqu'au 19/03/2027 ; passage à Teams décidé le 04/12. *(maj 2026-12-04)*

## Personnes
- [[Florian Chauviere]] : EM WIM/Alfons, référent WIM de l'authentification. *(maj 2026-12-04)*
```

- Une section par type de note, dans l'ordre de `schema.md`. Les Journal et Synthèses n'y figurent pas (leur nom est déjà leur date) ; une ligne en bas les signale avec la plage de dates couverte.
- Le résumé : 15 mots au plus, l'état **actuel** (celui de la section « État actuel » s'il y en a une), sans secret ni contenu d'un autre compartiment.
- Notes déclassées : dans une dernière section « En sommeil et archives », avec leur statut.
- Mise à jour : `ingest` ajoute ou réécrit la ligne de chaque note créée ou modifiée ; `structure` et la fusion de doublons corrigent les lignes concernées ; `consolidate` vérifie chaque semaine que l'index est complet et sans ligne morte.

## 2. `Tableau de bord.base` : des vues dans Obsidian

Un fichier Bases (intégré à Obsidian depuis la version 1.9, rien à installer). Adapte les types à `schema.md` : la vue « Suivi » liste les types de suivi (projet, initiative, mission, dossier, investissement…), la vue « Personnes » le type personne et ses équivalents. Retire une vue dont le type n'existe pas dans le compartiment.

```yaml
filters:
  and:
    - file.inFolder("<Compartiment>")        # seulement si la racine est ouverte comme coffre
    - '!file.inFolder("<Compartiment>/_brain")'
views:
  - type: table
    name: Suivi en cours
    filters:
      and:
        - or:
            - note.type == "projet"
            - note.type == "initiative"
        - note.statut != "dormant"
        - note.statut != "terminé"
        - note.statut != "décliné"
        - note.statut != "annulé"
        - '!file.inFolder("<Compartiment>/Archives")'
    order:
      - file.name
      - note.statut
      - note.echeance
      - note.maj
    sort:
      - property: note.maj
        direction: DESC
  - type: table
    name: Décisions récentes
    filters:
      and:
        - note.type == "decision"
        - note.statut == "actée"
    order:
      - file.name
      - note.date
      - note.decideurs
    sort:
      - property: note.date
        direction: DESC
    limit: 30
  - type: table
    name: Personnes
    filters:
      and:
        - note.type == "personne"
    order:
      - file.name
      - note.role
      - note.organisation
      - note.dernier_contact
    sort:
      - property: note.dernier_contact
        direction: DESC
  - type: table
    name: À relancer
    filters:
      and:
        - note.type == "personne"
        - note.dernier_contact < today() - "30d"
    order:
      - file.name
      - note.role
      - note.dernier_contact
    sort:
      - property: note.dernier_contact
        direction: ASC
```

Sans préfixe de compartiment, les filtres de dossier deviennent `'!file.inFolder("_brain")'` et `'!file.inFolder("Archives")'`.

## 3. `Actions ouvertes.md` : ce qui attend

Bases ne sait pas lister les cases à cocher : cette note est donc **régénérée entièrement** à la fin de chaque ingestion et de chaque consolidation, à partir des lignes `- [ ]` du compartiment (hors `_brain/`, `Archives/` et cette note). Les règles de lecture (responsable, échéance, doublons) sont celles de `interroger`.

```markdown
# Actions ouvertes – <Compartiment>

> Régénérée par le second brain le AAAA-MM-JJ à HH:MM. Pour cocher une action, ouvre sa note d'origine (le lien) : une case cochée ici serait effacée au prochain passage.

## Les miennes
### En retard (3)
- Envoyer les Swaggers à Tristan, échéance 2026-11-20, [[2026-11-05 Échange MPP]]
### Cette semaine (2)
### Plus tard (4)
### Sans échéance (6)

## Attendues des autres
### Florian Chauviere (2)
- Communiquer les choix de LLM et d'OCR, échéance 2026-11-27, [[Florian Chauviere]]

## À préciser (1)
- Fournir la documentation sur la sécurisation du SI : moi ou Karim ?, [[2026-12-04 Point sécurité]]
```

- Une action recopiée dans plusieurs notes (réunion, projet, fiche) n'apparaît qu'une fois, avec le lien vers la réunion ou la note la plus précise.
- Deux actions sur le même objet (même décision, même livrable, même blocage) forment une seule ligne : celle qui dépend de l'autre s'écrit en dessous, en retrait, avec « après : ».
- Les actions `(responsable à préciser)` vont dans « À préciser », jamais dans « Les miennes ». Omets la section si elle est vide.
- Avant de régénérer, vérifie qu'aucune action ouverte n'a déjà une copie cochée ailleurs (`- [x]` ou `- [-]` dans une autre note) : si c'est le cas, coche les copies restées ouvertes plutôt que de la lister.
- Les dates « cette semaine » se calculent au moment de la génération : dis-le dans l'en-tête.
- Pas d'actions `- [x]` ni `- [-]`.

## 4. `Accueil.md`

En tête, avant les dossiers : `[[Index]] · [[Tableau de bord.base|Tableau de bord]] · [[Actions ouvertes]]`.
