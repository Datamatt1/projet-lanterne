# Contrôle automatique Godot 4.8

Le script `tools/Test-Godot.ps1` est exécutable avec PowerShell 7 sur un clone propre. Il vérifie la version exacte, importe le projet, lance la scène principale, joue la recette clavier/collisions du diorama et, si la scène A1 est présente, joue sa recette. Si la parcelle B1 est présente, charge cette scène et vérifie aussi ses nœuds, repères et collisions. Une erreur moteur bloquante est un échec, même si le moteur renvoie 0. Une recette qui ne termine pas le nombre minimal de contrôles échoue aussi. Les journaux sont gardés hors du dépôt.

~~~powershell
pwsh -NoProfile -File ./tools/Test-Godot.ps1 -GodotPath 'C:/chemin/Godot_v4.8-stable_win64_console.exe'
~~~

Cela ne remplace ni les tests de rendu, ni le clavier physique, ni la revue croisée au SHA courant. La sauvegarde du Hameau est un prototype distinct et n’est pas incluse.

## Sur GitHub
Le job utilise un seul runner Linux standard, limité à quatre minutes. Il vérifie l’empreinte officielle de l’archive, ne demande que l’accès en lecture au contenu, n’enregistre pas les secrets Git et n’envoie ni cache ni artefact. Le workflow s’applique aux PR vers main et aux mises à jour de main qui touchent le jeu ou le contrôle.

**Avant de l’activer**, vérifier le quota et les limites de dépenses du compte propriétaire. La variable de dépôt `LANTERNE_CI_ENABLED=true` active la recette hébergée. Par défaut le job est ignoré ; **ignoré n’est pas vert** et ne donne aucun feu vert de fusion. Ne pas modifier les protections de branche dans ce lot.

## Preuves locales de ce lot
- Stable 0c18a06 : import, lancement et 11 contrôles du diorama.
- A1 c6486aa : import, lancement, 11 contrôles du diorama et 13 du banc.
- B1 4d9d0a9 : import, lancement, 11 contrôles du diorama et 10 de la parcelle.
- Cas négatif isolé : une scène de départ inexistante renvoie un échec.
- Godot 4.8 standard, test Windows avec le même script que le job. Le job hébergé n’est pas considéré vert tant qu’il n’a pas vraiment tourné.
