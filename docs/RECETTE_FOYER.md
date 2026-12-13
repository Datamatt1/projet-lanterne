# Recette : intérieur du foyer (#29)

## Ce que le joueur doit pouvoir faire

Entrer par la porte du foyer des Saules et ressortir sur le seuil. La maison est
une pièce en coupe, sans écran de chargement. Le personnage, les ressources et
la hache restent en mémoire pendant les allers-retours. Cette étape n’ajoute
pas de sauvegarde sur disque.

## Recette indépendante après raccord à la parcelle

1. Noter le SHA testé et la version de Godot. Lancer le projet avec F5 depuis
   `game/project.godot`. S’approcher de la porte en marchant : l’invite d’entrée
   doit apparaître à portée, et un appui sur F hors de portée ne doit rien faire.
2. Ramasser les ressources, fabriquer et équiper la hache, puis abattre le
   saule le plus proche. Noter le total de bois et de pierre et repérer la souche.
3. Tourner et zoomer la caméra extérieure, puis entrer. Vérifier la lisibilité à
   l’arrivée, les collisions contre le lit et la table, et l’invite de sortie.
   Un appui immédiat sur F au point d’arrivée ne doit pas faire ressortir.
4. Sortir. Vérifier que l’angle et le zoom extérieurs reviennent, que la souche
   est toujours en place et que le stock et la hache n’ont pas changé.
   Répéter depuis un autre angle de caméra. À l’établi, F ne doit pas ouvrir la
   porte.
5. Pour la revue, joindre le résultat de chaque étape et préciser si les touches
   ont été saisies au clavier ou simulées.

## Contrôles de développement

Depuis la racine du dépôt, remplacer `godot` par l’exécutable console Godot 4.8
si nécessaire.

```powershell
godot --headless --path game --editor --import
godot --headless --path game --script res://levels/home/interior/check_cottage_room.gd
godot --headless --path game --script res://levels/home/interior/check_cottage_transit.gd
```

La recette charge la vraie scène de départ. Après fabrication et équipement
de la hache, elle abat le saule est, puis effectue cinq entrées et sorties.
Elle vérifie la souche, le bois, la hache, le personnage, les invites de porte,
la priorité de l’établi, l’angle et le zoom. Les déplacements sont positionnés
par le test et la touche F est injectée : le parcours au clavier reste à faire
pour la revue indépendante.
