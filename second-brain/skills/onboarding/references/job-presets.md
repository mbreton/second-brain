# Structure presets by job

This file is for **proposing**, not for asking. The typical user does not know how to organise a memory: it is up to you to recognise their job in their data, to offer them needs to tick, then a structure filled with their own examples.

Every preset starts from the **common base**, then adds or renames types. At the start, 5 to 8 types per compartment at most: the consolidation will suggest adding more when the need appears.

Folder and note-type names below are the ones written into the vault: keep them in French. The English in parentheses is only there to help you read them.

## Common base

Personnes (People) · Organisations (Organisations) · Projets (Projects) · Réunions (Meetings) · Décisions (Decisions) · Journal (Journal) · Synthèses (Summaries)

## From needs to note types

Needs are offered as **checkboxes** (3 to 6 options, the job's own first, preselected if the data supports them). Each ticked need justifies a folder or a section; a folder that serves no ticked need is not created.

| Need (phrased for the user) | What it gives |
|---|---|
| Remember who is who, and what we said to each other | **Personnes** (People), with a history of exchanges |
| Find what was decided, when and by whom | **Décisions** (Decisions) |
| Know what I promised, and what I was promised | `- [ ]` actions in meetings, « Engagements » section of person notes |
| Prepare my meetings and appointments | **Réunions** (Meetings); **Rituels** (Rituals) if some meetings come back every week |
| Track the progress of my projects (or cases, engagements…) | **Projets** (Projects), renamed to fit the job |
| Have the history of each client or partner | **Organisations** (Organisations), renamed to fit the job (Clients, Comptes…) |
| Keep my ideas, reading and learning | **Sujets** (Topics), **Sources** (Sources) |
| Not miss a deadline | **Échéances** (Deadlines), or dates in the tracking notes |
| Take stock every week | **Synthèses** (Summaries) |

## Jobs

For each job: the **signals** that give it away in emails, the calendar and meetings, the **needs** to offer first, and the **structure**.

### Consultant / freelancer (strategy, product, tech, design)
- Signals: several client domains in parallel, quotes and invoices, words « mission » (engagement), « livrable » (deliverable), « proposition » (proposal), « jours » (days), « TJM » (day rate); workshops and readouts in the calendar.
- Needs: history of each client; progress of engagements; what I promised; prepare my appointments.
- Structure: one compartment **per client**, plus `Activité` (business development, admin, quotes) and possibly `Perso`. Projets → **Missions** (Engagements: scope, deliverables, milestones, days sold). Additions: **Livrables** (Deliverables: version, date, feedback); risks in the engagement note. In `Activité`: **Prospects** (Prospects: stage, next follow-up), **Propositions** (Proposals).

### Entrepreneur / founder
- Signals: investors, banks, fundraising, « board », « BP » (business plan), hiring, service providers (lawyer, accountant), a recent company domain; very varied calendar.
- Needs: decisions; what I promised; track key topics (fundraising, hiring, product); prepare my appointments.
- Structure: one compartment per company. Projets → **Chantiers** (Workstreams: fundraising, hiring, launch…). Additions: **Investisseurs** (Investors: stage, amounts mentioned, next follow-up) if a fundraise is under way, **Rituels** (Rituals: board, committee). Hiring as workstreams, with no sensitive data about candidates.

### Manager / executive
- Signals: many recurring 1:1s, weekly committees, words « OKR », « roadmap », « recrutement » (hiring), « point d'équipe » (team meeting); few external domains.
- Needs: prepare my 1:1s and committees; decisions; track initiatives; what the team promised me.
- Structure: one compartment per company or entity. Projets → **Initiatives** (Initiatives). Additions: **Équipe** (Team: 1:1s, objectives, feedback; HR data: stay factual), **Rituels** (Rituals: committees, recurring meetings and their history).

### Product manager
- Signals: product tools (Jira, Linear, Figma, Notion) in notifications, « spec », « discovery », « sprint », « roadmap », user interviews.
- Needs: product decisions; client and user feedback; progress of topics; prepare my meetings.
- Structure: Projets → **Sujets produit** (Product topics: problem, options, status). Additions: **Retours utilisateurs** (User feedback: who, what, which topic), **Rituels** (Rituals: product review, sprint).

### Sales / account manager
- Signals: CRM connected or in notifications (HubSpot, Salesforce), « devis » (quote), « offre » (offer), « relance » (follow-up), « closing », many first meetings with outside people.
- Needs: history of each account; track opportunities; not miss a follow-up; prepare my appointments.
- Structure: one compartment per portfolio or per employer. Organisations → **Comptes** (Accounts: size, stakes, purchase history). Projets → **Opportunités** (Opportunities: stage, amount, next action, closing date). Personnes: role in the decision (decision-maker, influencer, user). With the HubSpot connector, deals feed the Opportunités directly (stage, amount, close date) and tasks become actions.

### Lawyer / legal counsel
- Signals: « dossier » (case), « audience » (hearing), « conclusions » (submissions), « assignation » (summons), court registries and courts, fellow lawyers.
- Needs: track each case; not miss a deadline; history of each client.
- Structure: compartments per client or per major case; **strict** isolation recommended. Projets → **Dossiers** (Cases: parties, court, stage of proceedings). Additions: **Échéances** (Deadlines: date, nature, case), **Pièces** (Exhibits: reference to Drive, never a copy of sensitive content).

### Recruiter / HR
- Signals: ATS in notifications (Welcome to the Jungle, Lever, Greenhouse), « candidat » (candidate), « entretien » (interview), « poste » (position), « onboarding ».
- Needs: track each position; track candidates; prepare my interviews.
- Structure: **strict** isolation (personal data). Projets → **Postes** (Positions); Personnes → **Candidats** (Candidates: stage, interviews, feedback) and **Managers** (Managers). Never copy sensitive data (current salary, health, family situation) unless explicitly asked.

### Health (doctor, physiotherapist, psychologist…)
- Signals: appointment software (Doctolib…), fellow practitioners, professional body, training.
- Structure: **never ingest patient data**. Offer a compartment for the life of the practice (partners, suppliers, admin, training) with **strict** isolation, and explicitly exclude patient calendars and mailboxes. If the user still wants to put patients in it, refuse and explain why in one sentence (medical confidentiality).
- Needs: practice admin; training and reading; exchanges with fellow practitioners.

### Teacher / trainer
- Signals: school or training organisation, « cours » (course), « classe » (class), « session », « programme » (curriculum), parents or trainees.
- Needs: prepare my courses; keep my resources; track exchanges (colleagues, parents, training clients).
- Structure: Projets → **Cours** (Courses) or **Formations** (Trainings: curriculum, sessions, feedback). Additions: **Ressources** (Resources: materials, references). Student data: stay factual, no individual grades or assessments unless explicitly asked.

### Researcher / content creator
- Signals: journals, conferences, publishers, platforms (YouTube, Substack), « article », « publication », « épisode » (episode).
- Needs: keep my ideas and reading; track my publications; relationships (publishers, co-authors).
- Structure: compartments `Recherche` or `Contenus`, `Admin`. Additions: **Sujets** (Topics: evergreen notes, one idea per note), **Sources** (Sources: articles, books, with the key ideas), **Publications** (Publications). Watch and research material feeds Sujets and Sources more than Projets.

### Real estate (agent, property manager, investor)
- Signals: properties, mandates, viewings, notaries, building managers, tenants.
- Needs: track each property; history with each client or tenant; not miss a deadline.
- Structure: Projets → **Biens** (Properties: address, status, next steps). Organisations → **Partenaires** (Partners: notaries, building managers, tradespeople). Additions: **Échéances** (Deadlines: leases, general meetings, inspections).

### Investor / business angel
- Signals: decks, « pitch », « BSA » (warrants), « term sheet », investment platforms, angel networks.
- Needs: track each investment; history with founders; decisions to invest or not.
- Structure: Projets → **Investissements** (Investments: status: under review, in portfolio, declined; amounts; next steps). Often a dedicated compartment, or a folder in `Perso`.

### Craftsperson, shopkeeper, self-employed
- Signals: quotes, invoices, suppliers, jobs or orders, private clients.
- Needs: history of each client; track jobs or orders; not forget a follow-up.
- Structure: Projets → **Chantiers** (Jobs) or **Commandes** (Orders). Organisations → **Fournisseurs** (Suppliers). Few types: Personnes, Chantiers, Fournisseurs, Journal are often enough.

### Non-profit, elected official, volunteer
- Signals: association, town hall, council, general meeting, members, grants.
- Needs: decisions from meetings; track actions; who does what.
- Structure: dedicated compartment. Additions: **Rituels** (Rituals: board, general meetings, councils), **Actions** (Actions) tracked in meetings. Member data: only what is strictly necessary.

### Personal life
- Signals: family, admin (taxes, bank, insurance), personal health, travel, home.
- Needs: track my paperwork; keep my ideas and reading; remember my loved ones.
- Structure: Personnes · Projets (home, travel, admin) · Sujets d'intérêt (Topics of interest) · Journal. No Décisions or Synthèses by default. Never detailed health data or numbers (social security, accounts).

## Combining

A freelancer who also writes: **Consultant** preset for the client compartments, **Content creator** preset for a `Contenus` compartment. Each compartment has its own `schema.md`: nothing requires them to be identical. If no job matches, start from the common base and the ticked needs.
