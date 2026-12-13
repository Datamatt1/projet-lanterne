# Première soirée : parcelle jouable

Ouvrir `game/project.godot` avec Godot 4.8, puis **F5**. Le jeu commence à l'arrivée de la parcelle, avec la maison, l'établi, trois troncs interactifs à terme (collisions seulement à cette étape), et le sentier de l'Est. ZQSD, WASD ou flèches pour marcher ; E/R pour pivoter ; molette pour zoomer.

La porte et l'établi n'ont pas encore d'action. Le sentier est fermé au bout : il mènera à la rivière à l'étape 6. Aucun changement de zone, de récolte ou de sauvegarde ici.

## Organisation

- `levels/home/first_evening.tscn` assemble les scènes B1, joueur A1 et caméra A1. La scène de parcelle de Théo reste indépendante et son aperçu fonctionne encore avec **F6**.
- `props/east_trail_sign.tscn` est le repère du sentier. Son +X local pointe dans le sens du chemin. Seul le poteau est solide.
- `Maquette.tscn` reste la Veillée de Papier d'origine. Ouvrir cette scène et lancer **F6** pour la retrouver.
- Le décor conserve le bosquet B1 autour de trois arbres jouables qui ont une collision dédiée. Aucun arbre ne fournit encore de bois.

## Recette

Après import, lancer le jeu normalement, longer la maison, essayer de la traverser, rejoindre l'établi, puis suivre le sentier de l'Est en pivotant la caméra et en zoomant. Vérifier la lisibilité et l'absence de chute au bord. La recette intégrée vérifie ce trajet par le système d'actions de jeu, sans téléporter le personnage. Elle ne remplace pas un essai du clavier et de la molette physiques.

~~~powershell
pwsh -NoProfile -File ./tools/Test-Godot.ps1 -GodotPath 'C:/chemin/Godot_v4.8-stable_win64_console.exe'
~~~
