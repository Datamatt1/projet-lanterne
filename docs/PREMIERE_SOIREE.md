# Première soirée : du terrain nu à un foyer

Projet Lanterne est un jeu de vie et d’exploration dans une campagne en miniature. On fait évoluer sa maison, on fabrique des objets utiles et on ramène de chaque zone quelque chose qui change le foyer. La référence à Stardew Valley concerne le rythme et l’attachement au lieu, pas la copie de ses personnages ou de ses mécaniques.

## Première version jouable, 10 à 15 minutes visées

Départ devant une petite maison avec un établi. En ville, la menuisière indique un bois accessible. Récolter du bois et de la pierre, revenir à l’établi, fabriquer une lanterne et la poser à l’entrée. Un premier appentis change la silhouette de la maison et libère un emplacement utile. Quitter et reprendre doit restituer l’état de la maison, de la réserve et de la lanterne. La première sortie dangereuse arrive après ce parcours : elle doit rapporter un avantage au foyer. Quantités, prix et choix d’aménagement restent des hypothèses à tester.

| Étape | Côté Matthieu | Côté Théo | Test concret |
|---|---|---|---|
| A0/B0 | Guide et recette de référence | Rejouer sur le second PC | Même prototype nocturne sur les deux PC ; fusion possible selon la revue croisée. |
| A1/B1 | Personnage et caméra séparés, directions écran, F pour l’interaction | Parcelle éditable avec maison, établi, sortie et arrivée | Marcher et pivoter dans A1 ; ouvrir B1 et déplacer un accessoire depuis l’éditeur. |
| A2 | Transitions par points nommés | Faciliter l’intégration de la parcelle et rejouer le trajet | Parcelle → place → parcelle dix fois sans collision ni perte de contrôle. |
| Foyer | Inventaire et craft, validation avant consommation | Poser la lanterne et rendre visible un premier agrandissement | Récolter, fabriquer, poser et agrandir une fois. À stock insuffisant : aucun retrait. |
| Persistance | Format versionné pour inventaire, placements et niveau de maison | Rejouer sauvegarde et reprise | Fermer puis retrouver objets et appentis ; gérer une sauvegarde illisible. |
| Village vivant | Un PNJ et une demande courte | Aménager les repères du village et jouer la revue | La menuisière indique le bois, puis débloque une amélioration utile. |
| Sortie risquée | Une menace lisible et un retour sûr au foyer | Zone de ruines resserrée, entrée et sortie repérables | Choisir le risque, ramener une ressource rare ou reprendre sans perdre son foyer. |

Les rôles à partir d’A2 sont des propositions : créer les tickets quand les dépendances sont prêtes. Aucun service externe pour la boucle solo. Essai coop isolé avant de figer les règles de progression partagée ; pas de promesse de mode en ligne sans essai sur deux PC.

## Retour visuel et ouverture du monde

Le banc fonctionnel ne fixe pas le rendu. Le [retour P1 #7](https://github.com/Datamatt1/projet-lanterne/issues/7) demande d’atteindre la finesse du diorama nocturne de référence et de relier des lieux plus amples : foyer, place, bois et berge. Tester les détours et la lisibilité à la caméra de jeu avant d’étendre le nombre de régions.

## Définition d’une étape prête

Un responsable, des dépendances visibles, des fichiers réservés et un parcours court. Une PR testée sur un **SHA** donné. Pour une évolution jouable, un export testé de main sur le PC de référence, bien distinct d’un prototype local. Ne pas étendre objets, cartes et habitants avant que le retour au foyer et la sauvegarde soient fiables.