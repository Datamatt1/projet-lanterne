# Village des Saules — premiers chemins

Depuis la parcelle, suivre la route de la Berge, traverser le pont puis continuer sur la rive est jusqu'au panneau « Village des Saules ». **F** fait passer le même personnage au chemin sud du village. Le second panneau, au bout de ce chemin, permet de revenir à la Berge ; l'angle et le zoom précédents sont restaurés.

Le marché aux lanternes (boulangerie, fleuriste, étals et fontaine animée) relie la ruelle artisanale au clos du clocher (mairie, école et bibliothèque). Deux ponts relient le village au moulin, à sa serre, à ses jardins et aux ruches. Les bâtiments sont des extérieurs ; pas de visite intérieure, PNJ, dialogue ou quête dans ce lot. Les deux ponts sont praticables ; l'eau ne l'est pas.

La place et les routes sont peintes dans le même masque continu : pas de plans empilés aux jonctions. La végétation et les reliefs débordent les limites jouables ; les berges et les deux ponts gardent leurs passages. Le clos civique a sa fontaine, hors du trajet.

Le village ne recharge pas la partie et ne modifie pas le format de sauvegarde. La scène est créée seulement lors de la première visite. Les tuiles, accessoires et pavés statiques sont regroupés par matériau ; ce n'est pas une mesure de FPS.

## Recette
- Lancer la partie depuis la parcelle, traverser la Berge, entrer au village puis ressortir. Vérifier qu'un deuxième F à l'arrivée ne ramène pas en arrière.
- Traverser les deux ponts, tenter une traversée hors pont, suivre les enseignes vers la bibliothèque et la ruelle. Vérifier les ombres, la lisibilité et la diversité des façades au cadrage joueur.
- Tester sur un profil fictif que le stock et le foyer restent accessibles après deux allers-retours.
- Pour le décor seul, ouvrir `res://levels/village/village_quartiers.tscn` ; **V** alterne alors cadre joueur et vue d'ensemble. Dans la vraie partie, la caméra et ses commandes habituelles restent celles de Lanterne.

Les scripts `check_village_quartiers.gd` et `check_village_transit.gd` sont intégrés aux contrôles Godot 4.8.
