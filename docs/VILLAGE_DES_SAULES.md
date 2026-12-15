# Village des Saules — premiers chemins

> Ce guide couvre la carte et les accès. Avec le lot de modèles local autorisé, le premier échange est jouable : voir [Habitants des Saules](HABITANTS_DES_SAULES.md) pour le pli de Tao et l’indice qui aide à retrouver Mina.

Depuis la parcelle, suivre la route de la Berge, traverser le pont puis continuer sur la rive est jusqu'au panneau « Village des Saules ». **F** fait passer le même personnage au chemin sud du village. Le second panneau, au bout de ce chemin, permet de revenir à la Berge ; l'angle et le zoom précédents sont restaurés.

Le marché aux lanternes (boulangerie, fleuriste, étals et fontaine animée) relie la ruelle artisanale au clos du clocher (mairie, école et bibliothèque). Deux ponts relient le village au moulin, à sa serre, à ses jardins et aux ruches. Les bâtiments sont des extérieurs : ils ne se visitent pas. Les habitants et le pli sont ajoutés par le lot séparé décrit ci-dessus. Les deux ponts sont praticables ; l'eau ne l'est pas.

La place et les routes sont peintes dans le même masque continu : pas de plans empilés aux jonctions. La végétation et les reliefs débordent les limites jouables ; les berges et les deux ponts gardent leurs passages. Le clos civique a sa fontaine, hors du trajet.

Le village ne recharge pas la partie et ne modifie pas le format de sauvegarde. La scène est créée seulement lors de la première visite. Les tuiles, accessoires et pavés statiques sont regroupés par matériau ; ce n'est pas une mesure de FPS.

## Recette
- Lancer la partie depuis la parcelle, traverser la Berge, entrer au village puis ressortir. Vérifier qu'un deuxième F à l'arrivée ne ramène pas en arrière.
- Traverser les deux ponts, tenter une traversée hors pont, suivre les enseignes vers la bibliothèque et la ruelle. Vérifier les ombres, la lisibilité et la diversité des façades au cadrage joueur.
- Tester sur un profil fictif que le stock et le foyer restent accessibles après deux allers-retours.
- Pour le décor seul, ouvrir `res://levels/village/village_quartiers.tscn` ; **V** alterne alors cadre joueur et vue d'ensemble. Dans la vraie partie, la caméra et ses commandes habituelles restent celles de Lanterne.

Les scripts `check_village_quartiers.gd` et `check_village_transit.gd` sont intégrés aux contrôles Godot 4.8.

## Historique : repères du prototype avant l’intégration des habitants

La recette ci-dessous a été préparée pour [#7](https://github.com/Datamatt1/projet-lanterne/issues/7) avant l’intégration du pli. Elle reste une référence de test, pas une description des fonctions disponibles.

| Repère de la scène | Usage prévu dans le prototype |
|---|---|
| `Markers/Arrival` et `Markers/Exit` | Arrivée et retour au sud. Conserver le trajet depuis la Berge et ne placer aucun acteur devant le panneau. |
| `Markers/Square` et `Markers/Mailbox` | Points de repère pour présenter la demande sur le marché ; vérifier à hauteur du joueur qu’on distingue le personnage de l’interaction de sortie. |
| `Markers/Library` | Point de rencontre devant la bibliothèque. Premier échange dehors : pas d’intérieur à ouvrir pour ce lot. |

Lire les positions dans [la scène du village](../game/levels/village/village_quartiers.gd) et réutiliser les noms ; ne pas recopier des coordonnées dans le dialogue ni dans la sauvegarde. Garder les nouveaux habitants et l’interaction séparés du décor autant que possible.

**Contrôles préparés pour le premier parcours** :

1. Depuis un profil fictif, traverser foyer, parcelle et Berge, puis trouver la demande et son destinataire sans déplacement forcé. Refaire le trajet avec la caméra dans un autre angle.
2. Refuser une première fois et continuer à marcher, puis accepter. Quitter entièrement le jeu et reprendre avant remise : l’objectif reste actif au retour, sans donner de deuxième pli.
3. Remettre le pli, recevoir une seule récompense et refaire le dialogue. Reprendre ensuite une seconde fois : aucune nouvelle remise ni récompense. Vérifier également l’annulation du dialogue et l’absence de conflit entre les touches à la sortie du village.
4. Si le sac est plein et que la récompense doit s’y ranger, conserver la possibilité de la récupérer après avoir libéré une place. Une ancienne partie sans quête doit toujours se charger ; utiliser des copies, jamais le profil réel.
5. Contrôler une dernière promenade jusqu’au foyer : inventaire, lanterne, appentis et pêche restent intacts. Conserver les recettes existantes du village en complément du nouvel essai.
