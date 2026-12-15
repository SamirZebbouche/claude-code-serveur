# claude-code-serveur

Plug-in qui branche Claude Code comme serveur MCP local (`claude mcp serve`) pour piloter ses sessions depuis le chat.

- `src/` : le plug-in (c'est son contenu qui est zippe).
- `scripts/build-zip.ps1` : fabrique `dist/claude-code-serveur-<version>.zip`.
- `scripts/check-no-personal.ps1` : controle deterministe (lance aussi par la CI) qu'aucune donnee personnelle n'est suivie par git.

Skills : `connect`, `piloter-sessions-claude-code`, `recadrer-session-qui-setale`.
