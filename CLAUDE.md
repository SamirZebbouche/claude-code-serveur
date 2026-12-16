# claude-code-serveur

Dépôt public du plug-in qui branche Claude Code comme serveur MCP local (`claude mcp serve`) pour piloter des sessions Claude Code depuis le chat.

## Structure

- `src/` : le plug-in lui-même. Son contenu est la racine du zip : `.mcp.json`, `.claude-plugin/plugin.json`, `skills/`.
- `scripts/build-zip.ps1` : fabrique `dist/claude-code-serveur-<version>.zip` depuis `src/` et le fichier `LICENSE`, avec la version du dernier tag `v*` (`dist/` n'est pas suivi par git).
- `scripts/check-no-personal.ps1` : contrôle déterministe, lancé par la CI, qu'aucune donnée personnelle n'est suivie par git.

## Règles

- Le dépôt est public : aucun chemin de profil, nom, adresse e-mail, jeton ou adresse IP réels. Dans les skills, utiliser `$env:USERPROFILE` ou un marqueur `<…>`. Pas de prénom ni de « propriétaire » : dire « le pilote » (la personne qui conduit la conversation ou la session).
- Une version se publie en poussant un tag `v*` : `src/.claude-plugin/plugin.json` ne porte pas de version, le zip prend celle du dernier tag. Poser et pousser le tag reste l'acte du pilote.
- Liste de mots interdits (noms propres) : le contrôle la lit en local dans un fichier `DENYLIST.txt` placé à côté du dépôt, ou donné par la variable d'environnement `DENYLIST` ; un mot par ligne, mot entier, sans tenir compte de la casse. Ce fichier n'est jamais dans le dépôt. La CI ne l'a pas : elle ne rejoue que les motifs génériques, donc le contrôle des noms se fait sur le poste avant de pousser.
- Avant de pousser : lancer `scripts/check-no-personal.ps1` puis `scripts/build-zip.ps1` ; les deux doivent finir sans erreur. La CI rejoue les deux.
- Langue : français pour les skills, les scripts et la documentation.
- Un changement de skill se vérifie sur le comportement décrit (la méthode doit marcher telle qu'écrite), pas seulement sur le format.