---
name: recadrer-session-qui-setale
description: Utiliser quand le pilote colle le compte rendu d'une session Claude Code qui s'étale en détails ou le sollicite pour un simple compte rendu, sans décision structurante à prendre.
---

# Recadrer une session qui s'étale

Le pilote ne veut travailler que sur les décisions structurantes. Les sessions enchaînent les commits sans s'arrêter à chacun, et leur niveau d'autonomie est déjà réglé dans le projet : elles ne demandent pas de GO précis à chaque action.

Quand une session rend un compte rendu long ou demande au pilote de simplement en prendre acte :

1. Dire au pilote en une ligne qu'il n'y a pas de décision à prendre.
2. Lui donner un message court à envoyer à la session, avec cette phrase : « Merci pour ces détails, avance tant qu'il n'y a pas de décision structurante. »
3. Ne demander au pilote que ce qui bloque vraiment : une décision de structure (ADR, interface, nouveau module, nouvelle couche, frontière entre contextes), à décider par lui.
