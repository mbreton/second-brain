---
name: compartiments
description: Gère les compartiments du second brain après sa mise en place. Permet de voir les compartiments et leurs règles, d'ajouter, renommer, fusionner, scinder ou archiver un compartiment, de modifier les règles de tri (labels Gmail, agendas, domaines, canaux, dossiers…) et de reclasser ce qui avait été mal rangé. À utiliser quand l'utilisateur dit « modifie mes compartiments », « ajoute une règle », « ce mail aurait dû aller dans X », « renomme », « fusionne », « supprime le compartiment », « montre-moi mes règles ».
---

# Gestion des compartiments

**Langue** : parle à l'utilisateur et écris dans la langue indiquée par `langue:` dans `brain.md` (ou celle de ses messages s'il en change), même si ce skill est écrit en français. Avant une action qui déclenche une fenêtre d'autorisation de Claude (souvent en anglais), dis en une phrase ce qui va apparaître et pourquoi.

Tu parles à une personne **non technique**. Ne montre pas de syntaxe brute : reformule les règles en phrases (« les mails avec le label Acme », « les agendas dont le nom commence par Acme »). C'est toi qui écris les fichiers.

Les règles absolues du skill `ingest` s'appliquent ici aussi : isolation des compartiments, lecture seule sur les sources, pas de secrets.

Pour modifier la structure **interne** d'un compartiment (dossiers, types de notes, modèles), utilise le skill `structure`.

## 0. Charger l'existant

1. Lis `~/SecondBrain/.brain/brain.md` (ou la racine connue). S'il n'existe pas, propose `/second-brain:onboarding`.
2. Lis le `_brain/routing.md` et le `_brain/schema.md` de chaque compartiment.
3. Si `.brain/lock` existe et date de moins de 2 h, une ingestion est en cours : demande à l'utilisateur de réessayer dans quelques minutes avant toute modification. La simple consultation reste possible. Pendant une modification, crée toi-même le verrou et supprime-le à la fin. Ouvre l'enregistrement du passage avant de commencer et clos-le sous « compartiments : <résumé> » à la fin (règle 6 et « Historique et annulation » du skill `ingest` : commit git ou sauvegarde selon `historique:` dans `brain.md`).

## Actions

Identifie ce que veut l'utilisateur. S'il ne le dit pas précisément, montre-lui l'**état actuel** puis propose les actions possibles.

### Voir l'état actuel
Pour chaque compartiment, affiche un tableau lisible : nom, description, mode (normal ou strict), puis ses règles en langage courant, groupées par source. Indique aussi :
- les labels Gmail et agendas existants **qui ne sont rattachés à aucun compartiment ni exclus** (liste-les via les connecteurs), car ce sont souvent des oublis ;
- le nombre de notes en attente dans `_Triage/`.

### Modifier les règles d'un compartiment
- Ajouter ou retirer : label Gmail, agenda, domaine, adresse, workspace ou canal Slack, espace Google Chat, dossier Drive, personne clé, mot-clé, exclusion.
- Changer le mode (normal ou strict) ou la priorité.
- Avant d'écrire, **vérifie les conflits** : si la nouvelle règle recouvre une règle d'un autre compartiment (même label, préfixe qui englobe un agenda déjà rattaché, même domaine…), explique le conflit et demande lequel doit l'emporter. Tranche avec une exclusion ou avec la priorité.
- Pour un label ou un agenda, vérifie qu'il existe vraiment (liste via le connecteur). Un agenda s'enregistre par son **ID**, car le nom que voit l'utilisateur n'est pas celui que renvoie l'API. Identifie-le avec la méthode de l'étape 3 du skill `onboarding` (domaine du créateur des événements, organisateur). Propose la forme « commence par » (`Nom*`) quand plusieurs labels ou agendas partagent un préfixe.
- Montre les règles avant/après en langage courant, fais valider, puis écris `routing.md`.

### Ajouter un compartiment
Suis les étapes 2, 4 et 5 du skill `onboarding`, pour ce compartiment uniquement. Ne refais pas tout l'onboarding. Propose ensuite le reclassement rétroactif (voir plus bas), car des éléments passés le concernent peut-être.

### Renommer un compartiment
1. Renomme le dossier, puis mets à jour `brain.md`, le `compartiment:` de `routing.md` et de `schema.md`, et le titre de `Accueil.md`.
2. Préviens l'utilisateur : dans Obsidian, il devra rouvrir le coffre depuis son nouvel emplacement (l'ancien apparaîtra comme introuvable).

### Archiver (supprimer) un compartiment
Ne supprime jamais rien. Déplace le dossier dans `<Racine>/.brain/archive/<Nom>-AAAA-MM-JJ/` et retire-le de `brain.md`. Ses règles cessent alors de s'appliquer. Demande ce que doivent devenir les futurs éléments qui lui correspondaient : triage, autre compartiment, ou ignorés (dans ce cas, crée des exclusions dans `brain.md`).

### Fusionner deux compartiments (A dans B)
1. Préviens : l'isolation entre A et B disparaît, ce qui est irréversible dans les faits.
2. Après accord, fusionne les règles de A dans celles de B, puis déplace les notes de A dans B. Les notes qui portent le même nom (même personne, même organisation…) sont fusionnées selon la procédure de doublons du skill `consolidate`.
3. Archive le dossier A vidé comme ci-dessus.

### Scinder un compartiment (A → A + C)
1. Crée C (voir « Ajouter un compartiment »).
2. Déplace les règles concernées de A vers C.
3. Lance le reclassement rétroactif de A vers C.

## Reclassement rétroactif

À proposer après tout changement qui modifie le classement : nouvelle règle, compartiment ajouté ou scindé, correction du type « ce mail aurait dû aller dans X ».

1. **Triage** : applique d'abord les nouvelles règles aux notes de `_Triage/`, puis intègre dans les compartiments celles qui sont maintenant classées (étape 5 du skill `ingest`).
2. **Éléments déjà rangés** : grâce à la traçabilité (propriété `sources:` des notes et mentions `(source : …)`), trouve les éléments passés qui iraient ailleurs avec les nouvelles règles. Si les identifiants ne suffisent pas à rejouer les règles (par exemple pour un label), interroge la source en lecture seule (recherche `label:Acme`, événements de l'agenda concerné).
3. Montre un **plan de déplacement** avant d'agir. Par exemple : « 12 réunions et 3 fiches personnes passeraient de Globex à Acme ; 2 fiches personnes contiennent des informations des deux : je déplacerais seulement les paragraphes concernés. »
4. Après accord :
   - une note dont **toutes** les sources sont reclassées est déplacée entière ;
   - pour une note **mixte**, seuls les paragraphes ou lignes qui portent les sources reclassées sont déplacés vers la note correspondante du compartiment cible (créée si besoin). Le reste ne bouge pas ;
   - les liens `[[...]]` qui pointeraient vers l'autre compartiment sont retirés ou recréés localement : aucun lien ne doit traverser deux compartiments ;
   - les notes de journal gardent leur trace, avec une ligne « déplacé vers <compartiment> le AAAA-MM-JJ » sans le contenu.
5. Écris le détail dans `.brain/runs/AAAA-MM-JJ-HHMM-reclassement.md`.

## Correction ponctuelle : « ce mail ou cette réunion aurait dû aller dans X »

1. Retrouve l'élément (par la note, ou par recherche dans la source).
2. Déplace ce qui en provient (procédure de reclassement ci-dessus, limitée à cet élément).
3. Demande si c'est un cas général : « Désormais, les mails de @xyz.com iront dans X ? ». Si oui, ajoute la règle comme décrit plus haut.

## Clore
Supprime `.brain/lock` si tu l'as créé. Résume ce qui a changé en 3 lignes, en langage courant.
