# Brancher Google Chat (option avancée)

Il n'existe pas de connecteur Google Chat prêt à l'emploi dans Claude. On utilise un petit serveur local, `workspace-mcp`, en **lecture seule**. Comptez 20 à 30 minutes. Une personne à l'aise avec une console d'administration peut le faire ; sinon, faites-vous aider.

## Prérequis
- Un compte **Google Workspace** (adresse professionnelle). L'API Google Chat ne fonctionne pas avec un compte Gmail personnel.
- `uv` installé sur le Mac (`brew install uv`).
- Claude Code (CLI) pour enregistrer le serveur.

## 1. Projet Google Cloud
Sur console.cloud.google.com, avec le compte Workspace :
1. Créez un projet (par exemple « second-brain »).
2. **API et services → Bibliothèque** : activez **Google Chat API**.
3. **Google Chat API → Configuration** : renseignez un nom d'application, une URL d'avatar et une description. C'est obligatoire, même pour une simple lecture ; sans cela, les appels échouent.
4. **Écran de consentement OAuth** : type **Interne** (réservé à votre organisation).

## 2. Identifiants OAuth
1. **Identifiants → Créer des identifiants → ID client OAuth**.
2. Type d'application : **Application de bureau**. Le type « Application Web » ne fonctionne pas.
3. Téléchargez le fichier JSON et placez-le dans `~/.config/workspace-mcp/client_secret.json`, puis restreignez ses droits :
   ```bash
   chmod 600 ~/.config/workspace-mcp/client_secret.json
   ```
Ne collez jamais le contenu de ce fichier dans une conversation.

## 3. Enregistrer le serveur
Remplacez l'adresse par votre adresse Workspace :
```bash
claude mcp add --scope user google-chat -e GOOGLE_CLIENT_SECRET_PATH=$HOME/.config/workspace-mcp/client_secret.json -e USER_GOOGLE_EMAIL=prenom.nom@entreprise.com -- uvx workspace-mcp==2.8.0 --single-user --tools chat --tool-tier extended --read-only
```
`--read-only` n'expose que les outils de lecture. `--tools chat` limite le serveur à Google Chat.

## 4. Première connexion
Ouvrez une nouvelle session Claude et demandez « liste mes espaces Google Chat ». Une page Google s'ouvre pour autoriser l'accès ; acceptez. Ensuite :
- dans `brain.md`, passez la ligne Google Chat à `oui` en indiquant le compte ;
- dans le `routing.md` du compartiment concerné, ajoutez « Google Chat : tout le compte <adresse> » (ou des espaces précis).

## Erreurs fréquentes
| Erreur | Cause | Correction |
|---|---|---|
| `403 SERVICE_DISABLED` | API Google Chat non activée | étape 1.2, puis attendre quelques minutes |
| Échec malgré l'API activée | application Chat non configurée | étape 1.3 |
| `redirect_uri_mismatch` | client OAuth de type Web | recréer en « Application de bureau » |
| Outils absents dans Claude | serveur ajouté après le démarrage de la session | ouvrir une nouvelle session |
