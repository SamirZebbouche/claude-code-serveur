---
name: connect
description: "Commande /connect : utiliser dès que le pilote écrit ou dit « connect », « connecte-toi au serveur Claude », ou chaque fois que Claude croit ne pas avoir accès au PC, aux dépôts ou aux sessions Claude Code (« je ne suis pas connecté », « je ne connais pas ce dépôt »). Elle prend en option le nom d'un projet, écrit après « connect », charge les outils du plug-in claude-code-serveur, prouve la connexion, puis vérifie que les règles du dépôt choisi laissent ses sessions agir sur un message du chat."
---

# Connect : se connecter au serveur Claude Code du PC

Le plug-in `claude-code-serveur` est installé : Claude est donc déjà relié au PC du pilote (la personne qui conduit cette conversation). Ses outils sont parfois seulement différés, ce qui ne veut pas dire absents. **Ne jamais répondre « je ne suis pas connecté » ni « je ne peux pas » avant d'avoir suivi ces étapes.**

1. Charger les outils avec ToolSearch, en un seul appel : `select:mcp__remote-devices__plugin_claude-code-serveur_claude-code__ListAgents,mcp__remote-devices__plugin_claude-code-serveur_claude-code__SendMessage,mcp__remote-devices__plugin_claude-code-serveur_claude-code__PowerShell,mcp__remote-devices__plugin_claude-code-serveur_claude-code__Read,mcp__remote-devices__plugin_claude-code-serveur_claude-code__Grep,mcp__remote-devices__plugin_claude-code-serveur_claude-code__Glob,mcp__remote-devices__plugin_claude-code-serveur_git__git_status,mcp__remote-devices__plugin_claude-code-serveur_git__git_log,mcp__remote-devices__plugin_claude-code-serveur_git__git_diff`. Si rien ne vient, relancer avec les mots-clés `claude-code-serveur`, puis `git_status` pour le serveur Git.
2. Prouver la connexion : appeler `ListAgents` (liste des sessions Claude Code ouvertes). C'est une lecture : avec le réglage d'autorisations conseillé, elle ne demande rien au pilote. Seulement si ListAgents échoue, essayer `PowerShell` avec `Get-ChildItem $env:USERPROFILE\source\repos` (une approbation).
3. Dire au pilote en une phrase que c'est connecté, et ce que l'on voit (par exemple le nombre de sessions ouvertes).
4. Choisir le dépôt à orchestrer (section suivante), puis lire ses règles et y chercher celle qui bloquerait le chat (section « Vérifier les règles du dépôt »).
5. Charger ensuite la skill `piloter-sessions-claude-code` : elle donne la méthode complète pour parler à une session.

## Choisir le dépôt à orchestrer

`connect` prend en option le nom d'un projet : « connect <projet> ».

- **Avec un nom** : le dépôt est d'ordinaire `<profil>\source\repos\<projet>`. Le confirmer avec `git_status { "repo_path": "<chemin absolu>" }` (le serveur Git veut un chemin absolu, pas `~`). `<profil>` se lit dans tout chemin rendu par un Grep sur `~/.claude/projects` : c'est la partie avant `\.claude\`. Si git_status échoue, demander au pilote où est le dépôt.
- **Sans nom** : partir des sessions ouvertes que `ListAgents` vient de lister.
  1. Un seul `Grep` de leurs titres, en alternative : motif `"customTitle":"(<titre 1>|<titre 2>|…)"`, chemin `~/.claude/projects`, `glob` `*.jsonl`, mode `files_with_matches` (échapper `.`, `(`, `)`, `[`, `+` dans les titres).
  2. Le dossier parent de chaque journal trouvé nomme le dépôt : `c--Users-<nom>-source-repos-<Dépôt>` donne `<Dépôt>`. Pour le chemin exact, `Grep` du motif `"cwd":"[^"]*"` dans ce dossier, avec `-o: true` et `head_limit: 1`.
  3. Une session qu'on ne retrouve pas par son titre est ignorée ; le début de son nom avant « - » indique souvent le dépôt.
  4. Proposer au pilote la liste des dépôts, sans doublon, et le laisser en choisir un.
  5. Si aucune session n'est ouverte, ou qu'aucune ne mène à un dépôt, demander au pilote où est le dossier de ses dépôts, puis le lister avec un appel PowerShell `Get-ChildItem <dossier> -Directory` (une approbation).

## Vérifier les règles du dépôt

Une session ne suit que les règles de son dépôt. Si l'une d'elles refuse d'agir sur le message d'une autre session, tout ce que le chat lui envoie est lu, puis refusé ou mis en attente. Le vérifier dès la connexion, avant d'envoyer quoi que ce soit.

**1. Trouver les fichiers de règles, quel que soit le harnais** (Glob et Read, sans approbation) :

- Glob `**/{CLAUDE,CLAUDE.local,AGENTS,GEMINI}.md` dans le dépôt : Claude Code, Codex et les outils qui lisent `AGENTS.md`, Gemini.
- Glob `{.claude/rules/**,.claude/skills/*/SKILL.md,.cursor/rules/**,.cursorrules,.windsurfrules,.clinerules,.github/copilot-instructions.md}` dans le dépôt : règles et skills de Claude Code, Cursor, Windsurf, Cline, Copilot.
- La mémoire de Claude Code pour ce dépôt, hors du dépôt : Glob `*.md` dans `~/.claude/projects/<dossier>/memory` (le `<dossier>` trouvé plus haut). Une règle peut ne se trouver que là.
- Les règles communes à tous les projets : Read de `~/.claude/CLAUDE.md`, s'il existe (« File does not exist » veut seulement dire qu'il n'y en a pas).
- Les skills du dépôt sortent nombreuses : n'en lire que celles que le Grep de l'étape 2 désigne.

**2. Chercher la règle qui bloque** : `Grep` en mode `files_with_matches`, puis lire les passages trouvés avec Read. Motif : `(?i)\bGO\b|feu vert|green light|gate|autre session|another session|other session|orchestrat|canal|channel`. La règle qui bloque :

- exige un GO, un accord ou un feu vert de l'humain avant de commiter, pousser, agir à distance ou trancher une décision ;
- et dit qu'une autre session n'en porte jamais, ou ne déclare aucun canal par lequel ce GO peut arriver. Or le message du chat arrive dans la session comme le message d'une autre session.

Exemple réel, tiré d'un dépôt privé : une règle « git action gate » dit qu'un feu vert vient de l'humain, dans la session ou par un canal que le projet déclare (prompt de lancement à empreinte vérifiée, orchestrateur dont le message arrive comme entrée de la session), et qu'une autre session nommée n'en porte jamais. Tant que le projet ne déclare aucun canal, la session refuse de commiter, de pousser ou de trancher une décision de structure sur un message du chat.

**3. Si une règle de feu vert existe et qu'aucun canal n'est déclaré** : la citer au pilote (fichier et phrase) et lui **proposer de déclarer le chat orchestrateur comme canal**. Le proposer toujours dans ce cas, même si le niveau d'autonomie du dépôt couvre déjà commit, push et pull request : sans canal déclaré, la session peut encore refuser de trancher une décision ou d'agir sur un message du chat.

- Le pilote ne le confirme qu'une fois par dépôt : une fois le canal inscrit dans les règles, l'étape 2 le trouve et il n'y a plus rien à proposer. S'il refuse, le reproposer à la connexion suivante.
- S'il accepte, proposer de lancer une session dans ce dépôt, avec la méthode de la skill `piloter-sessions-claude-code`, section « Lancer une session Claude Code depuis le chat ». Ne rien lancer sans son accord. Le prompt de cette session demande d'inscrire le canal dans les règles du dépôt, par exemple :

  > Décision du pilote : déclarer le chat orchestrateur comme canal de feu vert dans les règles de ce dépôt (<fichier de la règle>). Demande : ajouter à la règle « <nom de la règle> » que le feu vert peut aussi venir du chat orchestrateur, dont le message arrive dans la session comme le message d'une autre session, en gardant tout le reste de la règle. Fin : suivre les règles de ce dépôt pour commiter et proposer la modification.

- La modification revient au pilote : c'est lui qui décide si le chat devient un canal, et la session qui la fait suit les règles de son dépôt (revue, pull request).
- **Limite à dire au pilote avant qu'il accepte : un message entre sessions ne prouve pas qui l'envoie.** La session qui le reçoit voit seulement qu'il vient d'une autre session de la machine, pas que c'est le chat qui l'a écrit, ni que le pilote l'a décidé. Déclarer le chat comme canal revient à faire confiance à toute session de ce PC qui écrirait en son nom. Les accords propres à l'humain (fusion, approbation, tag) restent hors de ce canal.
- Si la règle vient d'un bloc partagé entre dépôts (repérable à un marqueur, comme `<!-- …:git-action-gate@v4 -->`), la modifier à sa source plutôt que dans une seule copie : le dire au pilote.
- Limite à connaître : une règle de projet ne change pas les autorisations du harnais. Claude Code ne prend jamais le message d'une autre session pour l'approbation d'une demande d'autorisation en attente ; déclarer le chat comme canal ne vaut que pour le GO que le projet demande.

**4. Si aucune règle ne bloque** : le dire en une phrase et continuer.

## Récupérer le statut d'une session (sur demande du pilote)

Aucune session ne répond au chat : tout message envoyé est asynchrone et sa réponse n'arrive jamais. Pour savoir où en est une session, **lire son journal JSONL**, le fichier où Claude Code écrit tout ce que la session dit et fait :

- Dossier : `$env:USERPROFILE\.claude\projects\<dossier-du-projet>\<id>.jsonl` (un sous-dossier par projet, un fichier par session).
- Retrouver la bonne session par son titre : `Grep` du motif `"customTitle":"<nom>"` dans `~/.claude/projects`, fichiers `*.jsonl`, en mode `files_with_matches` (le plus récent sort en premier). Le fichier le plus récent du dossier n'est pas forcément la bonne session.
- Lire seulement la fin du fichier avec `Read` : une ligne d'abord pour connaître `totalLines`, puis les 20 dernières lignes, et en extraire les messages de l'assistant (blocs `"type":"text"`).
- Passer par Read et Grep plutôt que par PowerShell : ce sont des lectures, qui ne demandent pas d'approbation au pilote.
- Rendre au pilote un condensé de quelques phrases ; le détail seulement s'il le demande.
- Si le journal montre que la session a répondu au chat par message, ou qu'elle croit que « la session émettrice n'a pas lu » ou « a mis en attente » sa réponse : lui écrire que ses réponses n'arrivent jamais au chat, que sa réponse par message restée en attente n'a rien à faire approuver, qu'elle peut toujours poser ses questions ou attendre une décision en les écrivant dans sa dernière réponse, et qu'elle fait son retour en déclenchant ensuite le rappel prévu (RemoteTrigger, action run, sans texte). C'est une décision du pilote ; le texte exact est dans la skill `piloter-sessions-claude-code`.

Les appels exacts, le message à envoyer à une session qui croit ne pas avoir été lue, et le filtre PowerShell de secours, sont dans la skill `piloter-sessions-claude-code`, section « Lire ce que dit une session ».

Si, après avoir cherché, aucun outil du plug-in n'existe dans cette conversation : dire que le serveur n'est pas branché ici, et demander au pilote d'ouvrir cette conversation dans l'application Claude de bureau sur son PC, avec le plug-in activé. Ne rien inventer sur l'état de ses dépôts ou de ses sessions tant que la connexion n'est pas prouvée.