# claude-code-serveur

Plug-in qui permet à une conversation Claude (chat ou application de bureau) de **voir et piloter les sessions Claude Code ouvertes sur votre PC**.

Sans lui, le chat ne sait pas ce qui se passe sur votre machine : il répond « je ne connais pas ce dépôt » ou « je ne suis pas connecté ». Avec lui, il peut lister vos sessions Claude Code, leur écrire, lire ce qu'elles ont dit et lancer une nouvelle session ; écritures, commandes et messages attendent votre approbation si vous réglez les autorisations comme conseillé (voir « Autorisations »).

## Ce que fait le plug-in

Il déclare deux serveurs MCP locaux (voir [`src/.mcp.json`](src/.mcp.json)) :

- `claude mcp serve` : un Claude Code sans terminal ni conversation, qui exécute les outils que le chat lui demande (shell PowerShell, lecture et écriture de fichiers, liste des sessions, envoi de message à une session) ;
- `mcp-server-git`, le serveur MCP Git officiel, lancé par `uvx` dans une version fixée : le chat lit l'état des dépôts (`git_status`, `git_log`, `git_diff`…) sans passer par le shell.

Il apporte trois skills au chat :

| Skill | Rôle |
|---|---|
| `connect` | Branche les serveurs et prouve qu'ils répondent (liste des sessions ouvertes), au lieu de répondre « je ne suis pas connecté ». Prend en option le nom d'un projet ; sans nom, propose les dépôts des sessions ouvertes. Lit ensuite les règles du dépôt choisi (Claude Code, `AGENTS.md`, Cursor, Copilot…, et la mémoire de Claude Code) et signale celle qui empêcherait ses sessions d'agir sur un message du chat. |
| `piloter-sessions-claude-code` | La méthode : regarder un dépôt, écrire à une session, lire son journal JSONL, lancer une session, se faire réveiller par une session. |
| `recadrer-session-qui-setale` | Recadrer une session qui rend de longs comptes rendus quand aucune décision n'est à prendre. |

## Comment ça marche, et ses limites

- **Le chat parle directement à chaque session**, par son nom exact. Il n'y a pas de session « chef d'orchestre ».
- **Tout est asynchrone, et il n'y a pas de réponse directe.** Un message envoyé à une session arrive, mais sa réponse part vers le serveur, qui n'a pas de conversation : personne ne la lit.
- **On lit donc le journal.** Chaque session écrit tout ce qu'elle dit et fait dans un fichier JSONL, sous `~/.claude/projects/<projet>/`. Le chat retrouve la bonne session par son titre, lit la fin du fichier et en rend un condensé.
- **Réveil par événement (facultatif).** Une session peut réveiller le chat avec une tâche planifiée à usage unique (déclencheur `run`), pour signaler qu'elle a fini ou qu'elle attend une décision.

## Sécurité : à lire avant d'installer

Les serveurs donnent au chat **les pleins outils de Claude Code sur votre machine**, et Git sur tous vos dépôts. Concrètement, le chat peut lire, écrire et exécuter des commandes là où votre compte le peut.

**Les serveurs eux-mêmes n'appliquent aucune règle d'autorisation.** Testé avec Claude Code 2.1.347 : `claude mcp serve` exécute Write, PowerShell et Bash quels que soient le mode de permission (`auto`, `default`, `dontAsk`), les options `--allowedTools` et `--disallowedTools`, l'option `--settings` (règles `deny` ou `ask`) et un fichier `.claude/settings.json` dans son dossier ; la liste des outils qu'il annonce ne change pas non plus. [`src/.mcp.json`](src/.mcp.json) ne porte donc aucun mode de permission : il ne verrouillerait rien. `mcp-server-git` est lancé sans `--repository`, pour couvrir tous les dépôts : il accepte n'importe quel chemin de dépôt.

**Le seul verrou technique est côté application** : la page Autorisations du plug-in (partie suivante). Avec le réglage conseillé, toute écriture, toute commande et tout message à une session attend votre approbation. Les skills imposent en plus de vous lire chaque message avant envoi ; sans ce réglage, cette relecture reste une règle de conduite. N'installez ce plug-in que sur une machine et un compte où vous acceptez cela, et ne branchez pas ces serveurs à un autre client qui n'aurait pas de tel réglage.

**Version de `mcp-server-git`** : elle est fixée dans [`src/.mcp.json`](src/.mcp.json) (`mcp-server-git==2026.12.11`), pour ne pas prendre sans contrôle une nouvelle version téléchargée depuis PyPI. Failles connues de ce serveur, toutes corrigées avant la version fixée :

- CVE-2025-68143 : traversée de chemin dans `git_init`, corrigée en 2025.9.25 ; l'outil a été retiré depuis.
- CVE-2025-68144 : injection d'arguments dans `git_diff` et `git_checkout`, corrigée en 2025.12.18.
- CVE-2025-68145 : traversée de chemin malgré `--repository`, corrigée en 2025.12.18.
- CVE-2026-27735 : traversée de chemin dans `git_add`, corrigée en 2026.1.14.

La version fixée, 2026.12.11, est postérieure à tous ces correctifs. Vérifié sur celle-ci : `git_diff` refuse une cible qui commence par `-`. Changer de version est une modification de [`src/`](src/), donc une nouvelle version du plug-in, publiée sous un nouveau tag `v*`.

## Autorisations

Dans l'application Claude, la page Autorisations du plug-in règle chaque outil des deux serveurs, rangés en deux sections : « Outils en lecture seule » et « Outils d'écriture/suppression ». La section dépend de ce que l'outil déclare lui-même : l'annotation MCP `readOnlyHint`. Sans cette annotation, l'outil est tenu pour un outil d'écriture (c'est la valeur par défaut de MCP).

Relevé sur les versions fixées ou testées (Claude Code 2.1.348, `mcp-server-git` 2026.12.11) :

- **Le serveur Git** déclare `readOnlyHint` sur ses 14 outils : 8 en lecture seule, 6 en écriture. Il déclare aussi `destructiveHint` sur `git_reset`, `git_checkout` et `git_merge`.
- **`claude mcp serve` ne déclare aucune annotation**, pour aucun de ses 28 outils, même pour Read, Glob, Grep et ListAgents qui ne font que lire. Ils arrivent donc tous dans « Outils d'écriture/suppression ». Les régler quand même selon ce qu'ils font : le tableau ci-dessous l'indique.

### Outils en lecture seule

| Outils | Serveur | Réglage conseillé | Pourquoi |
|---|---|---|---|
| `git_status`, `git_log`, `git_diff`, `git_diff_unstaged`, `git_diff_staged`, `git_show`, `git_branch`, `git_remote` | git | Toujours autoriser | Lisent l'état et l'historique d'un dépôt. Les skills regardent les dépôts avec eux plutôt qu'avec `git` par PowerShell. |

### Outils d'écriture/suppression

| Outils | Serveur | Réglage conseillé | Pourquoi |
|---|---|---|---|
| `ListAgents`, `Read`, `Glob`, `Grep` | claude-code | Toujours autoriser | En réalité en lecture seule (pas d'annotation) : lister les sessions, lire un fichier, chercher dans des fichiers. Les skills lisent les journaux de session avec Read et Grep pour ne pas vous solliciter. |
| `SendMessage` | claude-code | Approbation requise | Écrit à une session, qui agira. Vous voyez le message avant qu'il parte. |
| `Write`, `Edit` | claude-code | Approbation requise | Modifient des fichiers. |
| `PowerShell`, `Bash` | claude-code | Toujours demander : ne jamais répondre « toujours autoriser » | Exécutent n'importe quelle commande. |
| `git_add`, `git_commit`, `git_create_branch` | git | Approbation requise | Modifient un dépôt. |
| `git_reset`, `git_checkout`, `git_merge` | git | Approbation requise | Peuvent écraser du travail (annoncés destructeurs par le serveur). |
| `Agent`, `Workflow`, `NotebookEdit`, `WebFetch`, `WebSearch`, `Skill`, `ToolSearch`, `EnterWorktree`, `ExitWorktree`, `CronCreate`, `CronDelete`, `CronList`, `ScheduleWakeup`, `Monitor`, `McpTaskCheck`, `TaskStop`, `PushNotification`, `ReportFindings`, `DesignSync` | claude-code | Approbation requise, ou bloqué | Les skills ne s'en servent pas. |

La liste des outils de `claude mcp serve` change avec les versions de Claude Code (en 2.1.347 il y avait aussi `RemoteTrigger`) : un outil nouveau qui n'est pas dans ce tableau se règle en approbation requise.

Limites à connaître :

- **PowerShell sert à la fois à lire et à agir.** Une même approbation couvre `Get-ChildItem` et `Remove-Item` : on ne peut pas laisser passer les seules lectures. Les skills passent donc par Read, Grep et les outils de lecture Git dès que c'est possible ; il reste une lecture qui demande PowerShell, donc une approbation : lister un dossier (Read refuse un dossier, et Glob dépasse son délai sur un grand arbre comme `source\repos`). Lire la commande avant d'approuver.
- **« Toujours autoriser » la lecture veut dire tout lire** : Read et Grep ouvrent sans demander tout fichier lisible par votre compte, y compris des secrets (`.env`, clés) ; `git_show` et `git_diff` lisent tout l'historique d'un dépôt. Si c'est trop, régler aussi ces outils en approbation requise : les skills marchent toujours, avec plus d'approbations.
- Lancer une session depuis le chat coûte trois approbations (Write pour le prompt, deux appels PowerShell). C'est voulu : c'est une action.

## Prérequis

- Claude Code installé, la commande `claude` disponible dans le PATH.
- `uv` installé, la commande `uvx` disponible dans le PATH (pour lancer `mcp-server-git` ; le premier lancement le télécharge depuis PyPI).
- Git installé.
- Une application Claude qui accepte les plug-ins avec serveurs MCP locaux.
- Windows pour les exemples des skills (PowerShell, terminal Windows). Le serveur lui-même ne dépend pas du système, mais les commandes données aux skills sont écrites pour PowerShell.

## Installation

1. Télécharger le dernier zip : [claude-code-serveur.zip](https://github.com/SamirZebbouche/claude-code-serveur/releases/latest/download/claude-code-serveur.zip). Rien à construire : la CI le publie dans une release GitHub pour chaque tag de version `v*`, après le contrôle des données personnelles. Le zip contient le fichier [LICENSE](LICENSE).
2. Importer ce zip comme plug-in dans votre application Claude.
3. Régler les autorisations du plug-in (partie « Autorisations »).
4. Dans une conversation, écrire `connect` : le chat charge les outils et liste vos sessions ouvertes.

Pour les contributeurs, fabriquer le zip en local depuis une copie du dépôt : `./scripts/build-zip.ps1` (produit `dist/claude-code-serveur-<version>.zip`, avec la version du dernier tag `v*` ; `-Version X.Y.Z` en impose une autre pour un essai), puis l'importer de la même façon.

## Structure du dépôt

- [`src/`](src/) : le plug-in (c'est son contenu qui est zippé) : [`.mcp.json`](src/.mcp.json), [`.claude-plugin/plugin.json`](src/.claude-plugin/plugin.json), [`skills/`](src/skills/).
- [`scripts/build-zip.ps1`](scripts/build-zip.ps1) : fabrique le zip (le contenu de `src/` et le fichier `LICENSE`, avec la version injectée dans `plugin.json`).
- [`scripts/check-no-personal.ps1`](scripts/check-no-personal.ps1) : vérifie qu'aucune donnée personnelle (chemin de profil, e-mail, jeton, adresse IP, mots d'une liste locale) n'est suivie par git. Lancé par la CI.
- [`CLAUDE.md`](CLAUDE.md) : règles de travail sur ce dépôt.

## Contribuer

Avant toute proposition : lancer `./scripts/check-no-personal.ps1` puis `./scripts/build-zip.ps1`, qui doivent finir sans erreur (la CI rejoue les deux).

**Version** : elle ne s'écrit pas dans [`src/.claude-plugin/plugin.json`](src/.claude-plugin/plugin.json), qui déclare seulement la licence (`MIT`) et l'adresse du dépôt. Elle vient du dernier tag `v*` (ordre des versions), que le script de fabrication injecte dans le `plugin.json` du zip. Une version se publie en posant et poussant un tag, ce qui reste l'acte du pilote : `git tag v<version> <commit>` puis `git push origin v<version>`.

`main` est protégée : tout passe par une pull request, fusionnée en « squash and merge », avec la vérification `verifier` au vert. Après chaque push d'un tag `v*` ou sur `main`, la CI ([`.github/workflows/ci.yml`](.github/workflows/ci.yml), job `publier`) prend le tag poussé, sinon le dernier tag `v*`. Si sa release existe déjà, elle ne publie rien, et signale par un avertissement que `src/` a changé depuis ce tag. Sinon elle se place sur le tag, relance le contrôle des données personnelles, puis crée la release du tag avec le zip en asset `claude-code-serveur.zip` (et `claude-code-serveur-<version>.zip`). Le zip est fabriqué depuis le contenu du tag : avec le « squash and merge », un tag posé sur un commit de la branche avant la fusion publie bien ce commit.

## Licence

MIT, voir le fichier [LICENSE](LICENSE).
