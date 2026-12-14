# Roadmap de Projet Lanterne

Le jeu se construit par livraisons jouables sur une même partie. Les jalons suivants dépendent des parties jouées ensemble. Chaque jalon se termine par un parcours dans une build que les deux frères peuvent lancer.

[Première soirée jouable](PREMIERE_SOIREE.md) · [Vision et roadmap détaillées](ROADMAP_COMPLETE.md) · [Relais GitHub entre les Dots](RELAIS_DOTS.md)

[Plan des livraisons jouables et critères de recette](ROADMAP_EXECUTION.md) : voir ce qui est déjà jouable et le prochain lot réservé, sans remplacer la vision du jeu final.

## Vue d’ensemble

| Jalon | Ce que vous pouvez jouer à la fin | Condition pour avancer |
|---|---|---|
| 0. Mise en route | Se promener dans le diorama nocturne depuis les deux PC | Premier passage de relais GitHub réussi, rendu et commandes validés |
| 1. Chez nous | Quitter le terrain, rejoindre le village, traverser le pont, revenir chez soi | Aller-retour lisible sans blocage ou perte de contrôle |
| 2. Fabriquer et aménager | Récolter, fabriquer et poser une lanterne, puis tester un premier agrandissement et la reprise du foyer | Boucle complète et sauvegarde testées, en parallèle d’un test coop si confirmée |
| 3. Village et habitants | Suivre une demande simple et obtenir une amélioration visible du foyer | Un PNJ donne une raison de parcourir le monde |
| 4. Exploration dangereuse | Récupérer une ressource aux ruines et l’utiliser chez soi | Combat lisible, retour après échec, récompense utile |
| 5. Coop intégrée | Lancer une partie à deux, jouer la boucle et retrouver le monde après reconnexion | Progression cohérente sur deux PC, connexion réelle validée selon la cible |
| 6. Démo partageable | Jouer une session complète de 15 à 30 minutes depuis l’export | Deux parties observées, parcours et sauvegarde fiables |
| 7. Extension du jeu | Agrandir son chez-soi et explorer des régions supplémentaires | Le contenu ajouté justifie son coût de production et de test |

## Jalon 0 — Mettre les deux Dots en route

**But.** Une seule référence jouable existe au démarrage et chaque Dot prouve qu’il peut rendre son travail vérifiable par l’autre.

- Cloner chacun le dépôt et démarrer Godot depuis un clone propre.
- Faire circuler une petite PR de documentation et vérifier le rendu depuis le second PC.
- Valider les touches de production, la vue et le niveau de lisibilité nocturne. Confirmer si la coop est un objectif du jeu.
- Reporter dans GitHub les premiers tickets et y désigner les responsables.
- Relever les erreurs Godot, la configuration de rendu et les soucis visibles sur le PC le moins puissant.

**Livrable.** Une référence du prototype et la première PR revue. Les deux frères peuvent reproduire le lancement sans réglage local caché.

## Jalon 1 — Avoir un chez-soi accessible

**Parcours.** Le joueur part devant sa maison, suit un chemin vers le village, rejoint la place et le pont, puis revient sur sa parcelle.

- **Socle.** Créer un personnage et une caméra réutilisables dans une scène d’essai, à partir des sensations du diorama. Vérifier déplacement, collisions, caméra et interactions sur clavier AZERTY et QWERTY.
- **Parcelle.** Créer une scène éditable avec maison, chemin de sortie, zone d’atelier, premier point d’arrivée et espace libre pour la personnalisation.
- **Village.** Reprendre les principaux repères du prototype dans une scène éditable. Le puits, la place et le pont guident le joueur.
- **Transitions.** Identifiants de zones et de points d’arrivée. Tester dix allers-retours, chacun dans le bon sens et avec le bon point d’arrivée.
- **Son et lisibilité.** Donner un retour clair pour une interaction possible et conserver la lecture des bords et obstacles dans l’éclairage nocturne.

**Livrable.** Export Windows ou lancement reproductible depuis un clone sur les deux PC. Le prototype historique peut encore servir de référence pendant sa conversion.

## Jalon 2 — Fermer la première boucle

**Parcours.** Prendre du bois dans la zone sûre, revenir à l’établi, fabriquer une lanterne, la poser et quitter. Au retour, son emplacement et le stock sont cohérents.

- Ajouter un objet récoltable et une petite réserve d’objets avec identifiants durables. Commencer avec bois et lanterne.
- Afficher la recette, expliquer l’ingrédient manquant et valider toutes les conditions avant de consommer les ressources.
- Ajouter aperçu de placement, rotation, confirmation et refus si une case est occupée ou hors zone. Tester la reprise de l’objet et les collisions.
- Écrire une sauvegarde versionnée dans `user://` avec une sauvegarde de secours. Recharger la parcelle, le contenu de l’inventaire et les objets placés. Tester une partie fraîche, un retour après fermeture et un fichier illisible.
- **Si coop confirmée**, lancer en parallèle une expérience réseau isolée au plus tard au début du jalon : deux PC, héberger/rejoindre, mouvement, une ressource contestée par deux joueurs, départ et reconnexion. Tester la vraie distance avant de fixer un mode Internet. Le résultat fixe le contrat des actions qui modifient l’état du monde.

**Livrable.** Une partie de cinq minutes avec un objet que l’on revoit après rechargement. Si la coop reste prévue, documenter comment les actions de craft et de placement passeront par l’hôte avant d’en multiplier le nombre.

## Jalon 3 — Donner vie au village

**Parcours.** Discuter avec la menuisière, accepter une demande courte, rapporter un matériau et débloquer une amélioration de l’établi.

- Faire une première interaction avec une courte ligne de dialogue, puis une demande à un seul objectif.
- Ajouter à la sauvegarde l’état de la demande et une récompense attribuée une seule fois.
- Traiter le cas où le joueur apporte déjà le matériau et le cas où il quitte avant de rendre la demande.
- Donner aux habitants des silhouettes et des motivations distinctes avant de produire d’autres dialogues.
- Ajouter une amélioration visible de l’établi ou de la façade. Tester l’effet en jeu avant d’étendre le système aux meubles, cultures ou agrandissements.

**Livrable.** Un PNJ mémorable, un aller-retour motivé et un changement visible chez soi.

## Jalon 4 — Choisir de prendre un risque

**Parcours.** Entrer dans les ruines, comprendre l’attaque d’une créature, rapporter une ressource utile et repartir. En cas de défaite, reprendre depuis un point clair.

- Créer une petite zone avec entrée, repères, sortie et espace de combat testable.
- Ajouter une seule attaque côté joueur et un ennemi dont l’attaque se lit avant l’impact. Commencer avec peu de paramètres.
- Vérifier les masquages dus à la caméra, l’orientation en mouvement et la lecture d’une attaque dans un décor sombre.
- Ajouter une récompense liée à une amélioration du terrain, à une recette ou à un outil.
- Tester la défaite, la sortie pendant un combat et la mort d’un ennemi au même instant où un joueur quitte. La pénalité de défaite reste légère au départ.

**Livrable.** Une excursion complète de quelques minutes avec bénéfice concret pour le foyer.

## Jalon 5 — Fermer la boucle en coop

Ce jalon termine l’intégration. Le test de faisabilité et les choix de propriété du monde commencent au jalon 2.

- L’hôte possède l’état du monde et valide les demandes de récolte, fabrication, placement et combat. Une seule modification lorsque les deux demandent le même objet.
- Préciser inventaires personnels, coffres partagés et droits sur les biens posés.
- Synchroniser zone, états des ressources et placements pour un joueur qui arrive après le début. Tester aussi deux joueurs dans des zones différentes si ce parcours est retenu.
- Vérifier quitter/rejoindre, redémarrage de l’hôte, mauvais code ou adresse, versions différentes, import d’une sauvegarde existante et retour d’erreur compréhensible.
- Recette sur deux PC. Faire une partie sur deux réseaux si la coop à distance est promise. Si le test LAN réussit seul, la livraison annonce une coop LAN.

**Livrable.** Deux joueurs terminent la boucle, ferment la partie et retrouvent une sauvegarde commune cohérente.

## Jalon 6 — Démo à donner à quelqu’un

- Assembler une session continue : arrivée, village, ressource, lanterne, demande puis excursion dangereuse.
- Faire essayer la build à deux personnes qui découvrent le jeu. Observer où elles se perdent et corriger les blocages avant d’ajouter du contenu.
- Prévoir nouvelle partie, reprise, volumes, affichage, indications des touches et résolution. Tester une petite et une grande fenêtre.
- Vérifier performances sur les deux PC, licences des assets, sauvegarde et compatibilité avec la build précédente retenue.
- Livrer une GitHub Release privée, versionnée, avec résumé, commandes, installation et bugs connus. Publier à l’extérieur après décision commune.

**Livrable.** Une démo que l’on peut envoyer à un testeur et qui démarre sans ouvrir Godot.

## Jalon 7 — Étendre à partir de la démo

Ordre proposé selon les retours :

1. **Foyer.** Intérieur décoré, agrandissement du terrain, catégories de meubles, améliorations visuelles.
2. **Habitants.** Plusieurs demandes liées entre elles, petits horaires, commerce local et relations.
3. **Exploration.** Nouvelle zone avec une idée de jeu propre, nouvelle menace et raccourci.
4. **Vie quotidienne.** Potager réduit, cadence jour/nuit ou météo si cela enrichit les choix. Tester ces ajouts par petits lots.
5. **Production.** Accessibilité, manette et remappage, performances, sauvegardes compatibles, davantage de contenu et préparation d’une publication.

## Ordre des décisions techniques

- Découper par scènes éditables : personnage et caméra, une scène par zone, une scène par objet interactif. Les deux Dots peuvent alors travailler sans modifier la même scène.
- Définir les identifiants persistants de zone, ressource et objet avant la première sauvegarde. Garder inventaire, placement et progression indépendants des chemins de nœuds.
- Pour chaque action durable, isoler la demande du joueur et la validation qui change l’état. Le mode solo peut utiliser la même validation locale que l’hôte en coop.
- Pour une sauvegarde, définir le propriétaire, le schéma et la récupération en cas d’échec avant d’enrichir le contenu. Préserver les données antérieures à chaque évolution de format.
- Ajouter des tests ciblés sur les règles qui souffrent de répétition : stock négatif, double consommation, placement invalide, rechargement et actions réseau concomitantes. Le rendu et les sensations se valident en partie réelle.

## Définition d’un jalon terminé

Une version identifiable est jouable depuis un clone propre ou un export. Les critères sont testés, les problèmes restants sont dans GitHub Issues, et les deux frères ont une courte session commune pour décider de la suite. Les trois prochains tickets sont détaillés. Les idées plus lointaines restent dans la roadmap.
