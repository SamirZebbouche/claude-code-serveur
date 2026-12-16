---
name: piloter-sessions-claude-code
description: "Utiliser quand le pilote demande de regarder un dépôt ou un dossier de son PC, de voir ce qui se passe dans une session Claude Code, de lire le journal (JSONL) d'une session, ou d'envoyer un message à une session : le plug-in \"claude-code-serveur\" donne accès à son PC, et Claude doit s'en servir au lieu de dire qu'il ne peut pas y aller."
---

# Piloter son PC et ses sessions Claude Code

## Ce qui existe

Le plug-in `claude-code-serveur` lance deux serveurs sur le PC du pilote (la personne qui conduit cette conversation). Leurs outils sont parfois différés : les charger avec ToolSearch avant de les appeler.

- `claude mcp serve` : outils au préfixe `mcp__remote-devices__plugin_claude-code-serveur_claude-code__` (PowerShell, Read, Write, Edit, Glob, Grep, ListAgents, SendMessage, etc.).
- `mcp-server-git`, le serveur MCP Git officiel : outils au préfixe `mcp__remote-devices__plugin_claude-code-serveur_git__`. Lecture : `git_status`, `git_log`, `git_diff`, `git_diff_unstaged`, `git_diff_staged`, `git_show`, `git_branch`, `git_remote`. Écriture : `git_add`, `git_commit`, `git_reset`, `git_checkout`, `git_create_branch`, `git_merge`. Si ToolSearch ne les trouve pas sous ce préfixe, chercher avec le mot-clé `git_status`.

Ne jamais répondre « je ne peux pas aller voir ce dépôt » : on y va avec ces outils.

- Les dépôts sont d'ordinaire dans `<profil>\source\repos`. Chaque session parallèle a sa copie de travail à côté : `<Dépôt>-<sujet>`.
- **Pour regarder un dépôt : les outils de lecture du serveur Git**, jamais `git` par PowerShell. Chacun prend `repo_path`, le chemin **absolu** du dépôt (par exemple `C:\Users\<nom>\source\repos\<Dépôt>`) : le serveur Git ne comprend pas `~`. Exemples : `git_status { "repo_path": "<chemin>" }`, `git_log { "repo_path": "<chemin>", "max_count": 5 }`, `git_diff { "repo_path": "<chemin>", "target": "HEAD~1" }`.
- **Trouver `<profil>` sans approbation** : un `Grep` sur `~/.claude/projects` (par exemple celui qui retrouve le journal d'une session, section « Lire ce que dit une session ») rend des chemins absolus ; `<profil>` est la partie avant `\.claude\`. Pour connaître la liste exacte des dépôts, un appel PowerShell `Get-ChildItem $env:USERPROFILE\source\repos` (une approbation).
- Ne jamais appeler un outil d'écriture Git sans demande du pilote.
- Ces serveurs donnent les pleins outils de Claude Code sur son PC : agir avec prudence.

## Lire sans faire demander d'approbation

Les serveurs n'appliquent eux-mêmes aucune règle d'autorisation : le seul verrou est la page Autorisations du plug-in dans l'application Claude. Le réglage conseillé laisse passer sans demande ListAgents, Read, Glob, Grep et les outils de lecture Git ; il fait approuver par le pilote SendMessage, Write, Edit et les outils d'écriture Git, et demander à chaque fois PowerShell et Bash.

- **Lire un fichier : Read. Chercher dans des fichiers : Grep. Lire l'état d'un dépôt : les outils de lecture Git.** Read et Grep acceptent les chemins en `~/…` (par exemple `~/.claude/projects`) ; les outils Git veulent un chemin absolu. Ne pas passer par PowerShell pour lire ce que ces outils savent lire : chaque appel PowerShell coûte une approbation au pilote.
- PowerShell reste nécessaire pour lister un dossier (Read refuse un dossier, et Glob dépasse son délai sur un grand arbre comme `source\repos`), pour calculer une empreinte et pour lancer une session. Grouper ce qui peut l'être dans un seul appel.
- Si le pilote refuse une approbation, ne pas faire la même chose par un autre outil (par exemple écrire un fichier par PowerShell après un refus de Write) : le refus vaut pour l'action.

## Comment la communication fonctionne vraiment

- **Il n'y a pas de session orchestratrice.** Le chat parle directement à chaque session Claude Code, par ce serveur. Le serveur est un Claude Code sans terminal et sans conversation : il exécute les outils, il ne converse pas.
- `ListAgents` liste les sessions ouvertes sur la machine, jamais le serveur lui-même. `SendMessage` écrit à une session par son nom exact, tel que la ligne de `ListAgents` l'imprime. Si le nom correspond à plusieurs sessions par préfixe, ajouter son ` [ref]`.
- **Tout est asynchrone.** L'envoi rend la main tout de suite. « Envoyé » ne veut pas dire « lu » : un accusé de réception ne prouve rien sur ce que la session a fait.
- **Le retour direct ne marche pas.** Les réponses d'une session partent vers le serveur, qui n'a pas de conversation, donc personne ne les lit. Ne pas attendre de réponse, ne pas demander « réponds-moi ». Une session qui dit avoir « envoyé » ou « prévenu » le chat par message se trompe. Le mode de permission n'y change rien.
- **La remontée passe par deux chemins :** le journal de la session (section suivante), et le rappel qui réveille le chat (section « Le rappel qui réveille le chat »). Aucun message de session ne remonte jusqu'au chat.

## Lire ce que dit une session

Chaque session écrit tout dans un journal : `$env:USERPROFILE\.claude\projects\<dossier>\<id>.jsonl`. Le `<dossier>` est le chemin du dépôt où la session a été lancée, avec `:`, `\` et `/` remplacés par `-` (par exemple `c--Users-nom-source-repos-VoxLog`). Une session lancée depuis le dépôt principal y reste, même quand elle travaille dans une copie de travail. Les sessions d'un autre dépôt sont dans un autre dossier.

**Retrouver le journal d'une session précise : par son titre, avec Grep.** Chaque session nommée écrit une ligne `{"type":"custom-title","customTitle":"<nom>",...}`. Le fichier le plus récent n'est pas forcément la bonne session dès qu'il y en a plusieurs dans le même dossier.

```json
Grep { "pattern": "\"customTitle\":\"<nom exact>\"", "path": "~/.claude/projects",
       "glob": "*.jsonl", "output_mode": "files_with_matches" }
```

- Les fichiers sortent du plus récent au plus ancien : prendre le premier qui n'est pas sous un dossier `subagents`.
- Le motif est une expression régulière : si le nom contient `.`, `(`, `)`, `[` ou `+`, les précéder d'une barre oblique inverse.
- Pour une session sans titre, chercher de la même façon une phrase de son premier message, ou prendre le fichier modifié le plus récemment du bon dossier, en vérifiant avec `ListAgents` (une session « busy » écrit en continu).

**Lire seulement la fin, avec Read**, jamais le fichier entier (ces journaux sont très longs) :

1. `Read` avec `offset: 1, limit: 1` : la réponse donne `totalLines`, le nombre de lignes du fichier (et la première ligne est souvent celle du titre, ce qui confirme le choix).
2. `Read` avec `offset: totalLines - 19, limit: 20`. Garder les lignes qui contiennent `"role":"assistant"` et un bloc `{"type":"text","text":"…"}` : ce texte est ce que la session a dit. Sa dernière réponse est d'ordinaire dans les toutes dernières lignes.
3. Si Read répond que le contenu dépasse le nombre de jetons permis, une ligne de la fenêtre est un gros résultat d'outil : réduire la fenêtre (10 lignes, puis 5), et sauter la ligne trop longue (Read ne peut pas lire une ligne seule de plus de 25 000 jetons ; ce n'est jamais un message de la session).

En secours seulement (fenêtres illisibles, ou besoin de remonter loin), le filtre PowerShell ci-dessous, qui coûte une approbation au pilote, extrait directement les derniers messages de l'assistant :

```powershell
$fichier = '<chemin rendu par Grep>'
Get-Content $fichier -Tail 80 | ForEach-Object {
  try { $o = $_ | ConvertFrom-Json
    if ($o.type -eq 'assistant') {
      ($o.message.content | Where-Object { $_.type -eq 'text' } | ForEach-Object { $_.text }) -join "`n" }
  } catch {} } | Where-Object { $_ } | Select-Object -Last 2
```

- Lecture seule : ne jamais modifier un journal. Les dossiers `<id>\subagents\` sont ceux des sous-agents : les ignorer, sauf demande.
- Rendre un **condensé** de ce que la session a dit, en quelques phrases. Donner le détail seulement si le pilote le demande : retourner alors dans le journal le chercher.
- Si le journal n'a pas bougé depuis l'envoi d'un message, dire seulement qu'il n'a pas bougé. Ne pas conclure que le message est perdu ni qu'il est ignoré.

**Une session qui croit que le chat n'a pas lu sa réponse.** Si le journal montre que la session a répondu au chat par message (SendMessage), ou qu'elle écrit que « la session émettrice n'a pas lu » ou « a mis en attente » sa réponse, lui écrire, par SendMessage et au nom du chat :

> Tes réponses par message n'arrivent jamais au chat : elles partent vers le serveur, qui n'a pas de conversation. Ta réponse par message restée en attente n'a donc rien à faire approuver de ce côté. Tu peux toujours poser des questions ou attendre une décision : écris-les dans ta dernière réponse, le chat lira la fin de ton journal. Puis déclenche le rappel prévu dans ton prompt avec RemoteTrigger (action run, ce trigger_id), sans texte.

- C'est une conduite décidée par le pilote, avec ce texte : elle peut partir sans relecture orale, mais le dire ensuite au pilote. Si SendMessage est réglé en approbation requise, l'application demande quand même de valider l'envoi.
- Mettre le vrai `trigger_id` dans le message (section « Le rappel qui réveille le chat »). Si aucun rappel n'a été prévu pour cette session, remplacer la dernière phrase par : « Aucun rappel n'est prévu : le pilote fera lire ton journal. »
- « Rien à faire approuver » ne vise que la réponse par message restée en attente : la session garde le droit de poser des questions et d'attendre une décision, par sa dernière réponse.

## Règles de conduite

- **Avant d'envoyer un message à une session : le lire au pilote, et n'envoyer qu'après son accord oral.** Une consigne que le pilote dicte mot pour mot peut partir sans relecture : le lui dire ensuite. Si SendMessage est réglé en approbation requise, l'application demande en plus au pilote de valider l'envoi : c'est le verrou technique de cette règle.
- Messages courts : la décision et la demande. Ne pas répéter ce que le CLAUDE.md et les skills du dépôt cadrent déjà.
- Nommer la session visée dans le message.

## Lancer une session Claude Code depuis le chat

On peut lancer une session à la demande, avec cette méthode. Elle ne dépend d'aucun skill d'un dépôt.

1. Écrire le prompt dans un dossier temporaire hors du dépôt, chemin sans espace ni accent (par exemple `$env:LOCALAPPDATA\Temp\<sujet>\01-<slug>.md`).
2. **Lire le prompt au pilote et n'agir qu'après son accord oral.**
3. Calculer l'empreinte : `(Get-FileHash -Algorithm SHA256 <chemin>).Hash` (64 caractères hexadécimaux), et la recalculer juste avant le lancement, dans le même appel. Si elle a changé, ne pas lancer.
4. Retirer les variables `CLAUDE*` du shell de lancement (`Get-ChildItem env: | Where-Object Name -like 'CLAUDE*' | ForEach-Object { Remove-Item "env:$($_.Name)" }`), dans le même appel que le lancement. Sinon la session est l'enfant de celle qui la lance : pas de journal, pas de reprise.
5. Ouvrir un onglet du terminal Windows nommé `VoxLog` (ou `VoxCode` selon le dépôt) : `Start-Process -FilePath wt.exe -ArgumentList '-w','VoxLog','new-tab','--title','"<nom>"','-d','<dépôt principal>','<claude.exe>','-n','"<nom>"','"<amorce>"'`.
   - Le nom est `VoxLog - <sujet>`, sans accent ni apostrophe.
   - `<claude.exe>` vient de `Get-Command claude` (souvent `$env:USERPROFILE\.local\bin\claude.exe`).
   - L'amorce est toujours la même phrase, sans apostrophe ni accent, avec chaque `;` écrit `\;` : « Ton prompt est le fichier <chemin avec barres obliques>, somme SHA-256 <empreinte> : dans un seul appel PowerShell, ne sors son contenu que si sa somme SHA-256 (Get-FileHash) vaut celle-ci ; si elle ne correspond pas, stoppe et dis-le ; sinon, suis-le en entier. »
6. Vérifier avec `ListAgents` que la session apparaît sous son nom. Ne jamais arrêter une session lancée : elle appartient au pilote.

Avec le réglage d'autorisations conseillé, la méthode demande trois approbations au pilote : Write pour le prompt, un appel PowerShell pour `Get-Command claude` et la première empreinte, un appel PowerShell pour le lancement. Ces approbations s'ajoutent à l'accord oral de l'étape 2 ; elles ne le remplacent pas.

## Le rappel qui réveille le chat

Prouvé le 9 décembre 2026, revérifié le 14 décembre : une session Claude Code peut réveiller cette conversation sans que le pilote parle. C'est le seul chemin de remontée par événement.

1. Créer un rappel lié à cette conversation (outil `send_later`), avec une échéance de secours courte. Noter son `trigger_id`.
2. Mettre dans le prompt de la session de le déclencher quand elle a fini une étape, attend une décision ou est bloquée, avec son outil `RemoteTrigger` (action `run`, ce `trigger_id`), sans texte : le rappel porte déjà sa consigne. Sa dernière réponse avant le déclenchement doit tout dire, car le chat lira la fin de son journal.
3. Quand une notification arrive, appeler `ReadNotifications` tout de suite, avant tout autre travail, puis lire le journal de la session pour en faire un condensé au pilote.
4. Un rappel à usage unique déjà tiré, donc désactivé, reste déclenchable avec l'action `run` : désactivé ne veut pas dire supprimé. Une session ne connaît que l'identifiant de son propre rappel : en recréer un change l'identifiant et casse le chemin.
5. Limite : une session qui a une règle contraire dans son `CLAUDE.md` (aucune action distante sans GO du pilote dans sa propre session, comme la session « voix et fiabilité » du dépôt VoxLog) refuse de le déclencher. Les sessions lancées depuis le chat prévoient le déclenchement dans leur prompt de départ ; pour les autres, passer par un GO du pilote dans leur session.