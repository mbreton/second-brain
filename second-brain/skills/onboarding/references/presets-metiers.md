# Presets de structure par métier

Ce fichier sert à **proposer**, pas à interroger. L'utilisateur type ne sait pas comment organiser une mémoire : c'est à toi de reconnaître son métier dans ses données, de lui proposer des besoins à cocher, puis une structure remplie avec ses propres exemples.

Tous les presets partent du **socle commun**, puis ajoutent ou renomment des types. Au départ, 5 à 8 types par compartiment au maximum : la consolidation proposera d'en ajouter quand le besoin apparaîtra.

## Socle commun

Personnes · Organisations · Projets · Réunions · Décisions · Journal · Synthèses

## Des besoins aux types de notes

Les besoins se proposent en **cases à cocher** (3 à 6 options, celles du métier en premier, présélectionnées si les données les soutiennent). Chaque besoin coché justifie un dossier ou une section ; un dossier qui ne sert aucun besoin coché ne se crée pas.

| Besoin (formulé pour l'utilisateur) | Ce que ça donne |
|---|---|
| Me souvenir de qui est qui, et de ce qu'on s'est dit | **Personnes**, avec historique des échanges |
| Retrouver ce qui a été décidé, quand et par qui | **Décisions** |
| Savoir ce que j'ai promis, et ce qu'on m'a promis | actions `- [ ]` dans les réunions, section « Engagements » des fiches personnes |
| Préparer mes réunions et mes rendez-vous | **Réunions** ; **Rituels** si des réunions reviennent chaque semaine |
| Suivre l'avancement de mes projets (ou dossiers, missions…) | **Projets**, renommés selon le métier |
| Avoir l'historique de chaque client ou partenaire | **Organisations**, renommées selon le métier (Clients, Comptes…) |
| Garder mes idées, lectures et apprentissages | **Sujets**, **Sources** |
| Ne pas rater une échéance | **Échéances**, ou dates dans les notes de suivi |
| Faire le point chaque semaine | **Synthèses** |

## Métiers

Pour chaque métier : les **signaux** qui le trahissent dans les mails, l'agenda et les réunions, les **besoins** à proposer en premier, et la **structure**.

### Consultant / freelance (stratégie, produit, tech, design)
- Signaux : plusieurs domaines clients en parallèle, devis et factures, mots « mission », « livrable », « proposition », « jours », « TJM » ; ateliers et restitutions dans l'agenda.
- Besoins : historique de chaque client ; avancement des missions ; ce que j'ai promis ; préparer mes rendez-vous.
- Structure : un compartiment **par client**, plus `Activité` (prospection, admin, devis) et éventuellement `Perso`. Projets → **Missions** (périmètre, livrables, jalons, jours vendus). Ajouts : **Livrables** (version, date, retours) ; risques dans la note de mission. Dans `Activité` : **Prospects** (étape, prochaine relance), **Propositions**.

### Entrepreneur / fondateur
- Signaux : investisseurs, banques, levée, « board », « BP », recrutements, prestataires (avocat, expert-comptable), un domaine d'entreprise récent ; agenda très varié.
- Besoins : décisions ; ce que j'ai promis ; suivre les sujets clés (levée, recrutements, produit) ; préparer mes rendez-vous.
- Structure : compartiment par entreprise. Projets → **Chantiers** (levée, recrutement, lancement…). Ajouts : **Investisseurs** (étape, montants évoqués, prochaine relance) si une levée est en cours, **Rituels** (board, comité). Recrutements comme chantiers, sans données sensibles sur les candidats.

### Manager / dirigeant
- Signaux : nombreux 1:1 récurrents, comités hebdomadaires, mots « OKR », « roadmap », « recrutement », « point d'équipe » ; peu de domaines externes.
- Besoins : préparer mes 1:1 et comités ; décisions ; suivre les initiatives ; ce que l'équipe m'a promis.
- Structure : compartiment par entreprise ou entité. Projets → **Initiatives**. Ajouts : **Équipe** (1:1, objectifs, feedbacks ; données RH : rester factuel), **Rituels** (comités, réunions récurrentes et leur historique).

### Chef de produit / product manager
- Signaux : outils produit (Jira, Linear, Figma, Notion) en notifications, « spec », « discovery », « sprint », « roadmap », entretiens utilisateurs.
- Besoins : décisions produit ; retours clients et utilisateurs ; avancement des sujets ; préparer mes réunions.
- Structure : Projets → **Sujets produit** (problème, options, statut). Ajouts : **Retours utilisateurs** (qui, quoi, quel sujet), **Rituels** (revue produit, sprint).

### Commercial / account manager
- Signaux : CRM connecté ou en notifications (HubSpot, Salesforce), « devis », « offre », « relance », « closing », beaucoup de premiers rendez-vous externes.
- Besoins : historique de chaque compte ; suivre les opportunités ; ne pas rater une relance ; préparer mes rendez-vous.
- Structure : compartiment par portefeuille ou par employeur. Organisations → **Comptes** (taille, enjeux, historique d'achat). Projets → **Opportunités** (étape, montant, prochaine action, date de closing). Personnes : rôle dans la décision (décideur, prescripteur, utilisateur). Avec le connecteur HubSpot, les affaires alimentent directement les Opportunités (étape, montant, date de clôture) et les tâches deviennent des actions.

### Avocat / juriste
- Signaux : « dossier », « audience », « conclusions », « assignation », greffes et juridictions, confrères.
- Besoins : suivre chaque dossier ; ne pas rater une échéance ; historique de chaque client.
- Structure : compartiments par client ou par grand dossier ; isolation **strict** recommandée. Projets → **Dossiers** (parties, juridiction, état de la procédure). Ajouts : **Échéances** (date, nature, dossier), **Pièces** (référence vers Drive, jamais de copie du contenu sensible).

### Recruteur / RH
- Signaux : ATS en notifications (Welcome to the Jungle, Lever, Greenhouse), « candidat », « entretien », « poste », « onboarding ».
- Besoins : suivre chaque poste ; suivre les candidats ; préparer mes entretiens.
- Structure : isolation **strict** (données personnelles). Projets → **Postes** ; Personnes → **Candidats** (étape, entretiens, feedbacks) et **Managers**. Ne jamais copier de données sensibles (salaire actuel, santé, situation familiale) sauf demande explicite.

### Santé (médecin, kiné, psychologue…)
- Signaux : logiciel de rendez-vous (Doctolib…), confrères, ordre professionnel, formations.
- Structure : **ne jamais ingérer de données de patients**. Propose un compartiment pour la vie du cabinet (associés, fournisseurs, administratif, formations) en isolation **strict**, et exclus explicitement agendas et boîtes de patientèle. Si l'utilisateur veut quand même y mettre des patients, refuse et explique pourquoi en une phrase (secret médical).
- Besoins : administratif du cabinet ; formations et lectures ; échanges avec les confrères.

### Enseignant / formateur
- Signaux : établissement ou organisme de formation, « cours », « classe », « session », « programme », parents ou stagiaires.
- Besoins : préparer mes cours ; garder mes ressources ; suivre les échanges (collègues, parents, clients de formation).
- Structure : Projets → **Cours** ou **Formations** (programme, séances, retours). Ajouts : **Ressources** (supports, références). Données d'élèves : rester factuel, pas de notes ni d'appréciations individuelles sauf demande explicite.

### Chercheur / créateur de contenu
- Signaux : revues, conférences, éditeurs, plateformes (YouTube, Substack), « article », « publication », « épisode ».
- Besoins : garder mes idées et lectures ; suivre mes publications ; relations (éditeurs, co-auteurs).
- Structure : compartiments `Recherche` ou `Contenus`, `Admin`. Ajouts : **Sujets** (notes evergreen, une idée par note), **Sources** (articles, livres, avec les idées-clés), **Publications**. La veille alimente Sujets et Sources plus que Projets.

### Immobilier (agent, gestionnaire, investisseur)
- Signaux : biens, mandats, visites, notaires, syndics, locataires.
- Besoins : suivre chaque bien ; historique avec chaque client ou locataire ; ne pas rater une échéance.
- Structure : Projets → **Biens** (adresse, statut, prochaines étapes). Organisations → **Partenaires** (notaires, syndics, artisans). Ajouts : **Échéances** (baux, assemblées, diagnostics).

### Investisseur / business angel
- Signaux : decks, « pitch », « BSA », « term sheet », plateformes d'investissement, réseaux de BA.
- Besoins : suivre chaque investissement ; historique avec les fondateurs ; décisions d'investir ou non.
- Structure : Projets → **Investissements** (statut : à l'étude, en portefeuille, décliné ; montants ; prochaines étapes). Souvent un compartiment dédié, ou un dossier dans `Perso`.

### Artisan, commerçant, indépendant
- Signaux : devis, factures, fournisseurs, chantiers ou commandes, clients particuliers.
- Besoins : historique de chaque client ; suivre les chantiers ou commandes ; ne pas oublier une relance.
- Structure : Projets → **Chantiers** ou **Commandes**. Organisations → **Fournisseurs**. Peu de types : Personnes, Chantiers, Fournisseurs, Journal suffisent souvent.

### Associatif, élu, bénévole
- Signaux : association, mairie, conseil, assemblée générale, adhérents, subventions.
- Besoins : décisions des réunions ; suivre les actions ; qui fait quoi.
- Structure : compartiment dédié. Ajouts : **Rituels** (bureau, AG, conseils), **Actions** suivies dans les réunions. Données d'adhérents : le strict nécessaire.

### Vie personnelle
- Signaux : famille, administratif (impôts, banque, assurance), santé personnelle, voyages, maison.
- Besoins : suivre mes démarches ; garder mes idées et lectures ; me souvenir des proches.
- Structure : Personnes · Projets (maison, voyages, administratif) · Sujets d'intérêt · Journal. Pas de Décisions ni de Synthèses par défaut. Jamais de données de santé détaillées ni de numéros (sécurité sociale, comptes).

## Combiner

Un freelance qui écrit aussi : preset **Consultant** pour les compartiments clients, preset **Créateur de contenu** pour un compartiment `Contenus`. Chaque compartiment a son propre `schema.md` : rien n'oblige à ce qu'ils soient identiques. Si aucun métier ne correspond, pars du socle commun et des besoins cochés.
