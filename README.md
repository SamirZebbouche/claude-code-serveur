# claude-code-serveur

Plug-in qui permet à une conversation Claude (chat ou application de bureau) de **voir et piloter les sessions Claude Code ouvertes sur votre PC**.

Sans lui, le chat ne sait pas ce qui se passe sur votre machine : il répond « je ne connais pas ce dépôt » ou « je ne suis pas connecté ». Avec lui, il peut lister vos sessions Claude Code, leur écrire, lire ce qu'elles ont dit et lancer une nouvelle session ; écritures, commandes et messages attendent votre approbation si vous réglez les autorisations comme conseillé (voir « Autorisations »).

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

Le serveur donne au chat **les pleins outils de Claude Code sur votre machine**. Concrètement, le chat peut lire, écrire et exécuter des commandes là où votre compte le peut.

**Le serveur lui-même n'applique aucune règle d'autorisation.** Testé avec Claude Code 2.1.347 : `claude mcp serve` exécute Write, PowerShell et Bash quels que soient le mode de permission (`auto`, `default`, `dontAsk`), les options `--allowedTools` et `--disallowedTools`, l'option `--settings` (règles `deny` ou `ask`) et un fichier `.claude/settings.json` dans son dossier ; la liste des outils qu'il annonce ne change pas non plus. Le `--permission-mode auto` de `src/.mcp.json` ne verrouille donc rien, et un autre réglage à cet endroit ne verrouillerait rien non plus.

**Le seul verrou technique est côté application** : la page Autorisations du plug-in (partie suivante). Avec le réglage conseillé, toute écriture, toute commande et tout message à une session attend votre approbation. Les skills imposent en plus de vous lire chaque message avant envoi ; sans ce réglage, cette relecture reste une règle de conduite. N'installez ce plug-in que sur une machine et un compte où vous acceptez cela, et ne branchez pas `claude mcp serve` à un autre client qui n'aurait pas de tel réglage.

## Autorisations

Dans l'application Claude, la page Autorisations du plug-in règle chaque outil du serveur. Réglage conseillé :

| Outils | Réglage | Pourquoi |
|---|---|---|
| `ListAgents`, `Read`, `Glob`, `Grep` | Toujours autoriser | Lecture seule : lister les sessions, lire un fichier, chercher dans des fichiers. Les skills lisent les journaux de session avec Read et Grep pour ne pas vous solliciter. |
| `SendMessage` | Approbation requise | Écrit à une session, qui agira. Vous voyez le message avant qu'il parte. |
| `Write`, `Edit` | Approbation requise | Modifient des fichiers. |
| `PowerShell`, `Bash` | Approbation requise, à chaque appel : ne jamais répondre « toujours autoriser » | Exécutent n'importe quelle commande. |
| Tous les autres (`Agent`, `Workflow`, `NotebookEdit`, `RemoteTrigger`, `CronCreate`, `WebFetch`…) | Approbation requise, ou bloqué | Les skills ne s'en servent pas. |

Limites à connaître :

- **PowerShell sert à la fois à lire et à agir.** Une même approbation couvre `git status` et `Remove-Item` : on ne peut pas laisser passer les seules lectures. Les skills passent donc par Read et Grep dès que c'est possible ; il reste des lectures qui demandent PowerShell, donc une approbation : `git status` ou `git log`, lister un dossier (Read refuse un dossier, et Glob dépasse son délai sur un grand arbre comme `source\repos`). Lire la commande avant d'approuver.
- **« Toujours autoriser » la lecture veut dire tout lire** : Read et Grep ouvrent sans demander tout fichier lisible par votre compte, y compris des secrets (`.env`, clés). Si c'est trop, régler aussi Read et Grep en approbation requise : les skills marchent toujours, avec plus d'approbations.
- Lancer une session depuis le chat coûte trois approbations (Write pour le prompt, deux appels PowerShell). C'est voulu : c'est une action.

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
