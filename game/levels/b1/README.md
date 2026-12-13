# B1 | La parcelle de départ

Scène autonome : `res://levels/b1/home_plot.tscn`. Dans Godot 4.8 standard, ouvrir cette scène et lancer **F6**. Le diorama historique reste lancé par **F5**. Aucune action du joueur, transition ni interaction réelle n'est ajoutée par B1.

Le chemin de galets conduit de l'arrivée côté village à la porte ; l'embranchement mène à l'établi. Le contour clair délimite l'emplacement laissé libre pour un futur appentis. L'éclairage du foyer sert de repère sans modifier le cycle global du jeu.

## Éditer
Dans l'éditeur, ouvrir `Accessories`, sélectionner `WoodCrate0` et déplacer le nœud. Les pièces statiques, les accessoires et les repères sont des nœuds sérialisés ; ils ne sont pas instanciés par un script à l'exécution. En cas de déplacement d'un élément solide, déplacer également sa collision dans `Collisions`. Le générateur Python est facultatif : le relancer remplace le fichier scène par sa version de base et écrase les retouches apportées dans l'éditeur.

## Intégration future (A2)
Les Marker3D `Markers/ArrivalFromVillage` et `Markers/ExitToVillage` sont des repères distincts, pas des déclencheurs. `WorkshopInteraction` et `ExpansionAnchor` sont facultatifs. Le rig du joueur d'A1 reste hors de B1. Au raccordement, rendre non courante la caméra `PreviewCamera` et remplacer l'environnement d'aperçu si la scène hôte fournit le sien.

## Vérification
`godot --headless --path game --editor --import --quit`
`godot --headless --path game --script res://levels/b1/check_plot.gd`

Pour tracer une capture réelle dans le test graphique, retirer `--headless` et renseigner `LANTERNE_B1_CAPTURE` avec un chemin PNG hors du dépôt. Aucune ressource externe ni plugin nécessaire.
