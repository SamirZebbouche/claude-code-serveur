# claude-code-serveur

**Pilotez vos sessions Claude Code depuis une conversation Claude, au clavier ou à la voix.**

Vous avez plusieurs sessions Claude Code ouvertes sur votre PC, une par sujet. Au lieu de passer de terminal en terminal, vous demandez au chat : « où en est la session X ? », « dis-lui de continuer », « lance une session sur tel dépôt ». Le chat lit ce que la session a dit et vous en fait un condensé ; il vous lit chaque message et ne l'envoie qu'après votre accord ; une session peut même le réveiller quand elle a fini ou attend une décision.

Sans ce plug-in, le chat ne voit rien de votre machine : il répond « je ne connais pas ce dépôt » ou « je ne suis pas connecté ».

## Comment ça s'articule

```mermaid
flowchart LR
  chat["Conversation Claude<br/>(clavier ou voix)"]
  subgraph pc["Votre PC"]
    serve["claude mcp serve"]
    gitsrv["mcp-server-git"]
    s1["Session Claude Code A"]
    s2["Session Claude Code B"]
    log[("Journaux JSONL<br/>~/.claude/projects")]
    repos[("Dépôts")]
  end
  chat -- "outils MCP" --> serve
  chat -- "outils MCP" --> gitsrv
  serve -- "SendMessage" --> s1
  serve -- "SendMessage" --> s2
  s1 -- "écrit tout" --> log
  s2 -- "écrit tout" --> log
  serve -- "Read, Grep" --> log
  gitsrv -- "git_status, git_log, git_diff…" --> repos
  s1 -. "rappel (RemoteTrigger)" .-> chat
```

- **Le serveur sur le PC.** Le plug-in déclare deux serveurs MCP locaux ([`src/.mcp.json`](src/.mcp.json)) : `claude mcp serve`, un Claude Code sans terminal ni conversation qui exécute les outils que le chat lui demande (PowerShell, lecture et écriture de fichiers, liste des sessions, envoi de message) ; et `mcp-server-git`, le serveur MCP Git officiel, pour lire l'état des dépôts sans passer par le shell.
- **Le chat parle directement à chaque session**, par son nom exact. Il n'y a pas de session « chef d'orchestre ».
- **Tout est asynchrone, sans réponse directe.** Le message arrive à la session, mais sa réponse part vers le serveur, qui n'a pas de conversation : personne ne la lit.
- **On lit donc le journal.** Chaque session écrit tout ce qu'elle dit et fait dans un fichier JSONL, sous `~/.claude/projects/<projet>/`. Le chat retrouve la session par son titre, lit la fin du fichier et vous en rend un condensé.
- **Le rappel qui réveille le chat (facultatif).** Le chat crée un rappel à usage unique ; la session le déclenche (`RemoteTrigger`, action `run`) quand elle a fini une étape ou attend une décision. Le chat se réveille et lit son journal. Une session dont les règles interdisent toute action distante sans accord dans sa propre session refuse de le déclencher.
- **Lancer une session.** Le chat écrit le prompt dans un fichier, vous le lit, puis ouvre la session dans un onglet du terminal Windows ; la session ne suit le prompt que si son empreinte SHA-256 est celle annoncée.

Trois skills portent la méthode :

| Skill | Rôle |
|---|---|
| `connect` | Charge les outils et prouve la connexion en listant les sessions ouvertes. Prend en option le nom d'un projet ; sans nom, propose les dépôts des sessions ouvertes. Lit ensuite les règles du dépôt choisi (Claude Code, `AGENTS.md`, Cursor, Copilot…, et la mémoire de Claude Code) et signale celle qui empêcherait ses sessions d'agir sur un message du chat. |
| `piloter-sessions-claude-code` | Regarder un dépôt, écrire à une session, lire son journal, lancer une session, se faire réveiller par une session. |
| `recadrer-session-qui-setale` | Recadrer une session qui rend de longs comptes rendus quand aucune décision n'est à prendre. |

## Démarrer

Prérequis : Claude Code (commande `claude` dans le PATH), `uv` (commande `uvx` dans le PATH ; le premier lancement télécharge `mcp-server-git` depuis PyPI), Git, et une application Claude qui accepte les plug-ins avec serveurs MCP locaux. Les commandes des skills sont écrites pour Windows et PowerShell ; les serveurs, eux, ne dépendent pas du système.

1. Télécharger le dernier zip : [claude-code-serveur.zip](https://github.com/SamirZebbouche/claude-code-serveur/releases/latest/download/claude-code-serveur.zip). Rien à construire : la CI le publie à chaque tag de version.
2. L'importer comme plug-in dans votre application Claude.
3. **Régler les autorisations du plug-in** (partie « Autorisations » ci-dessous) : c'est le seul verrou.
4. Dans une conversation, écrire ou dire `connect` : le chat charge les outils et liste vos sessions ouvertes.

## Sécurité : à lire avant d'installer

Les serveurs donnent au chat **les pleins outils de Claude Code sur votre machine**, et Git sur tous vos dépôts : il peut lire, écrire et exécuter des commandes là où votre compte le peut.

- **Les serveurs n'appliquent aucune règle d'autorisation.** Testé avec Claude Code 2.1.347 : `claude mcp serve` exécute Write, PowerShell et Bash quels que soient le mode de permission (`auto`, `default`, `dontAsk`), `--allowedTools`, `--disallowedTools`, `--settings` (règles `deny` ou `ask`) et un `.claude/settings.json` dans son dossier. [`src/.mcp.json`](src/.mcp.json) ne porte donc aucun mode de permission : il ne verrouillerait rien. `mcp-server-git` est lancé sans `--repository` : il accepte n'importe quel chemin de dépôt.
- **Le seul verrou technique est la page Autorisations du plug-in**, dans l'application. Avec le réglage conseillé, toute écriture, toute commande et tout message à une session attend votre approbation. Les skills imposent en plus de vous lire chaque message avant envoi ; sans ce réglage, cette relecture n'est qu'une règle de conduite.
- N'installez ce plug-in que sur une machine et un compte où vous acceptez cela, et ne branchez pas ces serveurs à un client qui n'aurait pas de tel réglage.
- **Version de `mcp-server-git` fixée** dans [`src/.mcp.json`](src/.mcp.json) (`mcp-server-git==2026.12.11`), pour ne pas prendre sans contrôle une nouvelle version de PyPI. Elle est postérieure aux correctifs des failles connues de ce serveur : CVE-2025-68143 (traversée de chemin dans `git_init`, corrigée en 2025.9.25, outil retiré depuis), CVE-2025-68144 (injection d'arguments dans `git_diff` et `git_checkout`, corrigée en 2025.12.18), CVE-2025-68145 (traversée de chemin malgré `--repository`, corrigée en 2025.12.18), CVE-2026-27735 (traversée de chemin dans `git_add`, corrigée en 2026.1.14). Vérifié sur la version fixée : `git_diff` refuse une cible qui commence par `-`. En changer, c'est publier une nouvelle version du plug-in.

## Autorisations

La page Autorisations du plug-in range les outils en deux sections, « Outils en lecture seule » et « Outils d'écriture/suppression », selon l'annotation MCP `readOnlyHint` que chaque outil déclare ; sans annotation, l'outil compte comme outil d'écriture.

- **Le serveur Git** (2026.12.11) annote ses 14 outils : 8 en lecture seule, 6 en écriture, dont `git_reset`, `git_checkout` et `git_merge` annoncés destructeurs.
- **`claude mcp serve` n'annote aucun de ses outils** (29 en Claude Code 2.1.352), même Read, Glob, Grep et ListAgents qui ne font que lire : ils arrivent tous dans « Outils d'écriture/suppression ». Les régler quand même selon ce qu'ils font.

| Section | Outils | Serveur | Réglage conseillé | Pourquoi |
|---|---|---|---|---|
| Lecture seule | `git_status`, `git_log`, `git_diff`, `git_diff_unstaged`, `git_diff_staged`, `git_show`, `git_branch`, `git_remote` | git | Toujours autoriser | Lisent l'état et l'historique d'un dépôt ; les skills s'en servent plutôt que de `git` par PowerShell. |
| Écriture/suppression | `ListAgents`, `Read`, `Glob`, `Grep` | claude-code | Toujours autoriser | En réalité en lecture seule : lister les sessions, lire et chercher dans des fichiers. Les skills lisent les journaux avec Read et Grep pour ne pas vous solliciter. |
| Écriture/suppression | `SendMessage` | claude-code | Approbation requise | Écrit à une session, qui agira : vous voyez le message avant qu'il parte. |
| Écriture/suppression | `Write`, `Edit` | claude-code | Approbation requise | Modifient des fichiers. |
| Écriture/suppression | `PowerShell`, `Bash` | claude-code | Toujours demander, ne jamais répondre « toujours autoriser » | Exécutent n'importe quelle commande. |
| Écriture/suppression | `git_add`, `git_commit`, `git_create_branch` | git | Approbation requise | Modifient un dépôt. |
| Écriture/suppression | `git_reset`, `git_checkout`, `git_merge` | git | Approbation requise | Peuvent écraser du travail. |
| Écriture/suppression | `Agent`, `Workflow`, `NotebookEdit`, `WebFetch`, `WebSearch`, `Skill`, `ToolSearch`, `EnterWorktree`, `ExitWorktree`, `CronCreate`, `CronDelete`, `CronList`, `ScheduleWakeup`, `RemoteTrigger`, `Monitor`, `McpTaskCheck`, `TaskStop`, `PushNotification`, `ReportFindings`, `SavePlugin` | claude-code | Approbation requise, ou bloqué | Les skills ne s'en servent pas. |

La liste des outils de `claude mcp serve` change avec les versions de Claude Code : un outil absent de ce tableau se règle en approbation requise.

Limites à connaître :

- **PowerShell sert à la fois à lire et à agir** : une même approbation couvre `Get-ChildItem` et `Remove-Item`. Les skills passent donc par Read, Grep et les outils de lecture Git dès que possible ; lister un dossier demande encore PowerShell (Read refuse un dossier, Glob dépasse son délai sur un grand arbre). Lire la commande avant d'approuver.
- **« Toujours autoriser » la lecture veut dire tout lire** : Read et Grep ouvrent tout fichier lisible par votre compte, secrets compris (`.env`, clés) ; `git_show` et `git_diff` lisent tout l'historique d'un dépôt. Si c'est trop, régler aussi ces outils en approbation requise : les skills marchent toujours, avec plus d'approbations.
- Lancer une session depuis le chat coûte trois approbations (Write pour le prompt, deux appels PowerShell). C'est voulu : c'est une action.

## Structure du dépôt et contribution

- [`src/`](src/) : le plug-in, dont le contenu forme le zip : [`.mcp.json`](src/.mcp.json), [`.claude-plugin/plugin.json`](src/.claude-plugin/plugin.json), [`skills/`](src/skills/).
- [`scripts/build-zip.ps1`](scripts/build-zip.ps1) : fabrique `dist/claude-code-serveur-<version>.zip` (le contenu de `src/` et le fichier `LICENSE`), avec la version du dernier tag `v*` injectée dans `plugin.json` ; `-Version X.Y.Z` en impose une autre pour un essai.
- [`scripts/check-no-personal.ps1`](scripts/check-no-personal.ps1) : vérifie qu'aucune donnée personnelle (chemin de profil, e-mail, jeton, adresse IP, mots d'une liste locale) n'est suivie par git.
- [`CLAUDE.md`](CLAUDE.md) : règles de travail sur ce dépôt.

Avant toute proposition, lancer `./scripts/check-no-personal.ps1` puis `./scripts/build-zip.ps1` : les deux doivent finir sans erreur, et la CI les rejoue. `main` est protégée : tout passe par une pull request fusionnée en « squash and merge », avec la vérification `verifier` au vert.

La version ne s'écrit pas dans `plugin.json` : elle vient du dernier tag `v*`. Une version se publie en posant et poussant ce tag, ce qui reste l'acte du pilote ; la CI ([`.github/workflows/ci.yml`](.github/workflows/ci.yml), job `publier`) fabrique alors le zip depuis le contenu du tag, refait le contrôle des données personnelles et le publie dans la release du tag.

## Licence

MIT, voir le fichier [LICENSE](LICENSE).
