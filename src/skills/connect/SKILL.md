---
name: connect
description: "Commande /connect : utiliser dès que le pilote écrit ou dit « connect », « connecte-toi au serveur Claude », ou chaque fois que Claude croit ne pas avoir accès au PC, aux dépôts ou aux sessions Claude Code (« je ne suis pas connecté », « je ne connais pas ce dépôt »). Elle charge les outils du plug-in claude-code-serveur et prouve la connexion."
---

# Connect : se connecter au serveur Claude Code du PC

Le plug-in `claude-code-serveur` est installé : Claude est donc déjà relié au PC du pilote (la personne qui conduit cette conversation). Ses outils sont parfois seulement différés, ce qui ne veut pas dire absents. **Ne jamais répondre « je ne suis pas connecté » ni « je ne peux pas » avant d'avoir suivi ces étapes.**

1. Charger les outils avec ToolSearch, en un seul appel : `select:mcp__remote-devices__plugin_claude-code-serveur_claude-code__ListAgents,mcp__remote-devices__plugin_claude-code-serveur_claude-code__SendMessage,mcp__remote-devices__plugin_claude-code-serveur_claude-code__PowerShell,mcp__remote-devices__plugin_claude-code-serveur_claude-code__Read`. Si rien ne vient, relancer avec les mots-clés `claude-code-serveur`.
2. Prouver la connexion : appeler `ListAgents` (liste des sessions Claude Code ouvertes) ou `PowerShell` avec `Get-ChildItem $env:USERPROFILE\source\repos`.
3. Dire au pilote en une phrase que c'est connecté, et ce que l'on voit (par exemple le nombre de sessions ouvertes).
4. Charger ensuite la skill `piloter-sessions-claude-code` : elle donne la méthode pour parler à une session et lire son journal JSONL.

Si, après avoir cherché, aucun outil du plug-in n'existe dans cette conversation : dire que le serveur n'est pas branché ici, et demander au pilote d'ouvrir cette conversation dans l'application Claude de bureau sur son PC, avec le plug-in activé. Ne rien inventer sur l'état de ses dépôts ou de ses sessions tant que la connexion n'est pas prouvée.