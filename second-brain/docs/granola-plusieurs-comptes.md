# Granola : compte d'équipe et plusieurs comptes

## Compte d'équipe
Un compte Granola d'entreprise donne souvent accès à **toutes les réunions de l'espace d'équipe**, pas seulement aux vôtres. L'onboarding vous demande quoi en faire :
- **mes réunions seulement** ;
- **mes réunions + le reste en bref** (recommandé) : note complète pour vos réunions ; pour les autres, seulement les décisions et actions, reportées dans les projets et les fiches personnes ;
- **tout l'espace en détail** (volumineux).

Le choix est écrit dans `.brain/brain.md`, ligne Granola. Si le compte correspond à un seul employeur, une règle « espace Granola X → compartiment » est ajoutée dans son `routing.md`.

## Deuxième compte (par exemple perso et pro)
Le connecteur Granola de Claude ne gère qu'un compte. Pour en ajouter un second, on déclare un serveur supplémentaire, connecté à l'autre compte :

```bash
claude mcp add --scope user --transport http granola-perso https://mcp.granola.ai/mcp
```

Ouvrez ensuite une nouvelle session Claude, demandez « qui est connecté sur granola-perso ? », et connectez-vous avec **l'autre** compte dans la page qui s'ouvre. Puis :
- `brain.md` : ajoutez une ligne « Granola (2e compte) » avec l'adresse du compte et la politique choisie ;
- `state.json` : ajoutez une source `granola_2` (`{"curseur": null, "deja_traites": []}`).

À chaque run, l'ingestion vérifie l'identité de chaque compte avant de le lire : si les deux serveurs renvoient le même compte, elle arrête la source et le signale. Une réunion vue par les deux comptes n'est importée qu'une fois.

Un compte Granola gratuit ne donne que 30 jours d'historique et pas de transcription.
