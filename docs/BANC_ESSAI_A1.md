# Banc d’essai du personnage et de la caméra

A1 isole les scènes réutilisables du personnage et de la caméra du diorama de départ. Le village historique reste le jeu lancé par **F5**. Ce banc d’essai n’est ni la parcelle B1, ni une nouvelle zone de jeu.

## Essayer

Importer `game/project.godot` dans **Godot 4.8 standard**. Ouvrir `levels/a1/movement_lab.tscn` puis appuyer sur **F6**. Ou, depuis la racine du clone :

~~~powershell
godot --path game res://levels/a1/movement_lab.tscn
~~~

- **ZQSD, WASD ou flèches** : marcher dans les directions de l’écran.
- **E/R** : pivoter par crans de 45°. **Molette** : changer la taille du cadrage.
- **F** : émettre une demande d’interaction et incrémenter le compteur de diagnostic. Ce n’est pas encore une interaction avec le décor.
- **Échap** : quitter.

Essaie le chemin en diagonale, pousse contre le muret, contourne-le, puis pivote et vérifie que les touches restent relatives à ce que tu vois à l’écran.

## Réutiliser dans une zone

Instancier `actors/player.tscn` et, séparément, `camera/orbit_camera.tscn`. Dans l’inspecteur, assigner le joueur comme cible du rig et la Camera3D du rig comme référence du joueur. Le banc d’essai donne un exemple sérialisé directement dans la scène ; aucun script de la zone hôte n’est nécessaire pour relier ces deux nœuds. Sans référence caméra, le joueur se déplace selon les axes X et Z. Le signal `interact_requested` expose l’intention du joueur ; la zone décide du comportement. Les actions `lanterne_*` sont dans l’Input Map, sans changer les actions du prototype historique. Il n’y a pas de contrôle réseau ni de sauvegarde dans ce lot.

La recette embarquée se lance avec `-- --recette-a1` après le chemin de la scène. En mode graphique, fournir `LANTERNE_A1_CAPTURE` (chemin PNG hors du dépôt) ; `LANTERNE_A1_LOG` facultatif récupère le résultat. Cette recette injecte des événements dans Godot et ne remplace pas un essai à la main.