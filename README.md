# claude-code-serveur

Plug-in qui permet à une conversation Claude (chat ou application de bureau) de **voir et piloter les sessions Claude Code ouvertes sur votre PC**.

Sans lui, le chat ne sait pas ce qui se passe sur votre machine : il répond « je ne connais pas ce dépôt » ou « je ne suis pas connecté ». Avec lui, il peut lister vos sessions Claude Code, leur écrire, lire ce qu'elles ont dit et lancer une nouvelle session, le tout après votre accord.

## Ce que fait le plug-in

Il déclare un serveur MCP local (`claude mcp serve`, voir `src/.mcp.json`). Ce serveur est un Claude Code sans terminal ni conversation : il exécute les outils que le chat lui demande (shell PowerShell, lecture et écriture de fichiers, liste des sessions, envoi de message à une session).

Il apporte trois skills au chat :

| Skill | Rôle |
|---|---|
| `connect` | Branche le serveur et prouve qu'il répond (liste des sessions ouvertes), au lieu de répondre « je ne suis pas connecté ». |
| `piloter-sessions-claude-code` | La méthode : regarder un dépôt, écrire à une session, lire son journal JSONL, lancer une session, se faire réveiller par une session. |
| `recadrer-session-qui-setale` | Recadrer une session qui rend de longs comptes rendus quand aucune décision n'est à prendre. |

## Comment ça marche, et ses limites

- **Le chat parle directement à chaque session**, par son nom exact. Il n'y a pas de session « chef d'orchestre ».
- **Tout est asynchrone, et il n'y a pas de réponse directe.** Un message envoyé à une session arrive, mais sa réponse part vers le serveur, qui n'a pas de conversation : personne ne la lit.
- **On lit donc le journal.** Chaque session écrit tout ce qu'elle dit et fait dans un fichier JSONL, sous `~/.claude/projects/<projet>/`. Le chat retrouve la bonne session par son titre, lit la fin du fichier et en rend un condensé.
- **Réveil par événement (facultatif).** Une session peut réveiller le chat avec une tâche planifiée à usage unique (déclencheur `run`), pour signaler qu'elle a fini ou qu'elle attend une décision.

## Sécurité : à lire avant d'installer

Le serveur donne au chat **les pleins outils de Claude Code sur votre machine** (il tourne en `--permission-mode auto`). Concrètement, le chat peut lire, écrire et exécuter des commandes là où Claude Code le peut. Les skills imposent de lire chaque message à la personne qui pilote et de n'envoyer qu'après son accord, mais c'est une règle de conduite, pas un verrou technique. N'installez ce plug-in que sur une machine et un compte où vous acceptez cela. Le mode de permission se règle dans `src/.mcp.json`.

## Prérequis

- Claude Code installé, la commande `claude` disponible dans le PATH.
- Une application Claude qui accepte les plug-ins avec serveurs MCP locaux.
- Windows pour les exemples des skills (PowerShell, terminal Windows). Le serveur lui-même ne dépend pas du système, mais les commandes données aux skills sont écrites pour PowerShell.

## Installation

1. Fabriquer le zip : `./scripts/build-zip.ps1` (produit `dist/claude-code-serveur-<version>.zip`).
2. Importer ce zip comme plug-in dans votre application Claude.
3. Dans une conversation, écrire `connect` : le chat charge les outils et liste vos sessions ouvertes.

## Structure du dépôt

- `src/` : le plug-in (c'est son contenu qui est zippé) : `.mcp.json`, `.claude-plugin/plugin.json`, `skills/`.
- `scripts/build-zip.ps1` : fabrique le zip.
- `scripts/check-no-personal.ps1` : vérifie qu'aucune donnée personnelle (chemin de profil, e-mail, jeton, adresse IP, mots d'une liste locale) n'est suivie par git. Lancé par la CI.
- `CLAUDE.md` : règles de travail sur ce dépôt.

## Contribuer

Avant toute proposition : lancer `./scripts/check-no-personal.ps1` puis `./scripts/build-zip.ps1`, qui doivent finir sans erreur (la CI rejoue les deux). Toute modification de `src/` change la version dans `src/.claude-plugin/plugin.json`.

## Licence

MIT, voir le fichier `LICENSE`.
