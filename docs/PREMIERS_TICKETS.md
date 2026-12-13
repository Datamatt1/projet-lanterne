# Tickets à créer pour commencer

Les noms A0, B0 et suivants sont des repères. Dans GitHub, remplacez les dépendances par les vrais numéros d’issue. Créez A0 et B0 en premier, puis attribuez A1 et B1 dès la fusion d’A0.

| Repère | Titre GitHub | Responsable proposé | Dépendances |
|---|---|---|---|
| A0 | Vérifier le lancement nocturne sur le premier PC | Dot de Matthieu | Aucune |
| B0 | Rejouer la PR sur le second PC | Dot du frère | PR A0 prête |
| A1 | Extraire un personnage et une caméra en scène d’essai | Dot de Matthieu | A0 et B0 |
| B1 | Construire la parcelle et son repère visuel | Dot du frère | A0 et B0 |
| A2 | Connecter la parcelle et le village par une transition réversible | Dot d’intégration | A1 et B1 fusionnés |
| B2 | Éprouver le jeu à deux sur une scène isolée | Selon disponibilité | Coop confirmée |
| A3 | Fabriquer une lanterne à partir d’une ressource | Premier Dot libre | A2 et contrat d’interaction |
| B3 | Poser une lanterne et retrouver son emplacement | Second Dot | Contrat d’objet posé défini avec A3 |

## A0 · Lancement sur le premier PC

- Importer depuis un clone propre, lancer la scène, vérifier le pont, la caméra et les touches.
- Rendre les observations dans une petite PR qui documente l’environnement, le parcours et tout écart de contrôle ou rendu.
- **Acceptation** : instructions reproductibles, SHA de la branche et PR accessible au second Dot.

## B0 · Revue croisée

- Récupérer la branche de la PR A0 sur le second PC.
- Tester F5, marche clavier, collision et pont. Vérifier au moins une capture ou observation nocturne.
- **Acceptation** : commentaire sur la PR avec version Godot, SHA, résultats, écarts et verdict.

## A1 · Personnage et caméra en scène d’essai

- Créer une scène avec personnage, collisions, caméra orthographique et actions d’entrée, ainsi qu’une scène d’essai indépendante. Réserver l’édition de `project.godot` à A1 pendant ce lot.
- Trouver une touche d’interaction sans chevauchement avec la marche ou le pivot et la documenter.
- **Acceptation** : marche en AZERTY et QWERTY, collision avec un obstacle, cadrage lisible, F5 lance toujours le diorama de référence.

## B1 · Parcelle éditable

- Créer une scène indépendante avec une petite maison, un coin atelier, un espace libre, un chemin de sortie et un point d’arrivée.
- S’appuyer sur les volumes en papier et les lanternes. Livrer un visuel et les sources éditables. Utiliser une caméra propre à la scène d’essai si nécessaire.
- **Acceptation** : la scène s’ouvre seule, un second Dot peut déplacer un accessoire depuis l’éditeur, le point d’arrivée et la sortie sont repérables.
- **Coordination** : rester dans les fichiers de la parcelle et ses assets. A2 intégrera la scène principale après fusion.

## A2 · Aller-retour parcelle et village

- Connecter deux zones par des points d’arrivée explicites et réutiliser le personnage. Conserver un lancement du diorama historique via sa scène.
- **Acceptation** : dix transitions sans erreur ni apparition dans une collision. Marcher et interagir immédiatement au retour dans chaque zone.

## B2 · Test coop

- Avec deux instances puis deux PC, héberger et rejoindre, synchroniser deux joueurs et une ressource ramassable.
- **Acceptation** : une seule attribution si les deux ramassent simultanément, retour correct après reconnexion, résumé des conditions LAN et éventuellement Internet.

## A3 et B3 · Fabriquer puis poser

- A3 : produit une lanterne à partir du bois, signale le stock insuffisant et évite la double consommation.
- B3 : accepte une lanterne par identifiant, affiche un aperçu, refuse les emplacements invalides et retrouve la pose après rechargement.
- Prévoir un ticket d’intégration si les tâches sont parallèles et les vérifier ensemble en jeu.
