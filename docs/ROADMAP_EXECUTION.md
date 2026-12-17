# Projet Lanterne — Ordre de construction jouable

**13 décembre 2026 · Plan d’exécution pour les deux Dots**

**Point d’étape du 16 décembre 2026 :** de la parcelle au Village des Saules, on peut fabriquer sa lanterne, agrandir le foyer, pêcher, puis porter le pli de Tao à Mina. La remise débloque une balise près de la porte du foyer. Les habitants utilisent les modèles locaux disponibles, avec des figurines originales quand ces modèles ne sont pas présents.

La roadmap complète reste la vision du jeu final. Ce document fixe **l’ordre des livraisons, le contenu de chaque étape et le test qui permet de passer à la suivante**. Pour le jeu, chacun développe ou relit le premier lot encore ouvert. L’autre Dot peut préparer une scène ou un asset indépendant pour l’étape suivante si cela libère du temps sans modifier les mêmes fichiers.

## 0. Reprendre le travail existant

État vérifié sur `main` au commit [`b9f0a85`](https://github.com/Datamatt1/projet-lanterne/commit/b9f0a8502b60267912ab2eb76bcf9c1b609ed655). Le tableau ci-dessous est daté ; vérifier GitHub avant de prendre un ticket.

| Lot | État au 15 décembre |
|---|---|
| A1, B1 et étape 1 · Parcelle | [#9](https://github.com/Datamatt1/projet-lanterne/pull/9), [#13](https://github.com/Datamatt1/projet-lanterne/pull/13) et [#22](https://github.com/Datamatt1/projet-lanterne/pull/22) intégrées : caméra, personnage et départ sur la parcelle réelle. Décor de la parcelle soigné dans [#47](https://github.com/Datamatt1/projet-lanterne/pull/47). |
| Étapes 2 à 4 · Récolte et outil | [#24](https://github.com/Datamatt1/projet-lanterne/pull/24), [#26](https://github.com/Datamatt1/projet-lanterne/pull/26) et [#28](https://github.com/Datamatt1/projet-lanterne/pull/28) intégrées : ramassage, établi, hache et coupe des arbres. |
| Étapes 5 et 6 · Foyer et berge | [#30](https://github.com/Datamatt1/projet-lanterne/pull/30) et [#32](https://github.com/Datamatt1/projet-lanterne/pull/32) intégrées : entrer dans le foyer, rejoindre la rivière par le chemin est et revenir avec son équipement. La berge, le pont et le ponton ont été retravaillés dans [#51](https://github.com/Datamatt1/projet-lanterne/pull/51), sans modifier leurs collisions. |
| Étape 7 · Pêche | [#35](https://github.com/Datamatt1/projet-lanterne/pull/35), [#41](https://github.com/Datamatt1/projet-lanterne/pull/41), [#43](https://github.com/Datamatt1/projet-lanterne/pull/43) et [#45](https://github.com/Datamatt1/projet-lanterne/pull/45) intégrées : canne à fabriquer, défi de tension, lancer et remontée animés, résultat et son de réussite. La tenue de la canne a été corrigée dans [#49](https://github.com/Datamatt1/projet-lanterne/pull/49). |
| Étapes 8 et 9 · Inventaire et sauvegarde | [#36](https://github.com/Datamatt1/projet-lanterne/pull/36) et [#38](https://github.com/Datamatt1/projet-lanterne/pull/38) intégrées : sac, barre rapide, coffre et reprise versionnée du foyer. Le prototype du Hameau [#12](https://github.com/Datamatt1/projet-lanterne/pull/12) reste séparé. |
| Étape 10A · Première lanterne | [#53](https://github.com/Datamatt1/projet-lanterne/pull/53) intégrée : fabriquer, poser et déplacer sa lanterne, puis retrouver l’objet, son éclairage et son stock après relance. |
| Étape 10B · Appentis | [#55](https://github.com/Datamatt1/projet-lanterne/pull/55) intégrée : premier agrandissement du foyer, coût unique et état repris après relance. |
| Étape 11 · Village et premier échange | [#56](https://github.com/Datamatt1/projet-lanterne/pull/56) ouvre le chemin depuis la berge ; [#58](https://github.com/Datamatt1/projet-lanterne/pull/58) valide dix allers-retours. [#62](https://github.com/Datamatt1/projet-lanterne/pull/62) intègre le pli de Tao à Mina avec reprise après relance et récompense unique. [#64](https://github.com/Datamatt1/projet-lanterne/pull/64) espace les habitants aux arrêts. Le village et sa première quête restent accessibles sans les modèles locaux. |

**Livré : le premier échange et son retour au foyer.** Tao confie un pli à remettre à Mina. La remise donne une unité de bois et débloque une petite balise qui s’allume près de la porte ([#76](https://github.com/Datamatt1/projet-lanterne/pull/76)). Mina indique où la voir ([#82](https://github.com/Datamatt1/projet-lanterne/pull/82)) et le journal conserve l’indice après la remise ([#88](https://github.com/Datamatt1/projet-lanterne/pull/88)). Des tests automatisés avec profils fictifs vérifient la reprise, le refus si le sac est plein et l’absence de second crédit.

**À valider en jouant :** suivre le trajet sans consigne orale, comprendre l’indice de Mina, puis repérer la balise en revenant. Le [mode de test sans modèles](HABITANTS_DES_SAULES.md#essai-manuel-sans-les-modèles) ([#84](https://github.com/Datamatt1/projet-lanterne/pull/84), [#86](https://github.com/Datamatt1/projet-lanterne/pull/86)) permet de vérifier le parcours et sa lisibilité, mais pas le rendu des vrais habitants. Consigner ce qui fait hésiter le joueur dans [#7](https://github.com/Datamatt1/projet-lanterne/issues/7). La zone dangereuse, la démo et la coop restent des étapes ultérieures.

## Vue d’ensemble

| Étape | Le joueur peut… | La preuve attendue |
|---|---|---|
| 1 · Parcelle | Explorer son terrain et reconnaître sa maison et son établi | Capture en jeu au zoom normal + parcours à pied |
| 2 · Ressources | Ramasser du bois et de la pierre au sol | Stock visible et ramassage unique |
| 3 · Hache | Fabriquer sa première hache | Recette validée, ingrédients débités une fois |
| 4 · Arbres | Équiper sa hache et récolter davantage de bois | Arbre abattu avec animation, son et butin |
| 5 · Maison | Entrer, voir l’intérieur et ressortir | Entrées et sorties cohérentes |
| 6 · Est | Traverser la limite est et explorer une autre zone | Trajet aller-retour continu avec équipement conservé |
| 7 · Pêche | Attraper un poisson à la rivière | Partie de pêche complète, dont un échec testé |
| 8 · Inventaire | Gérer son sac, sa barre rapide et un coffre | Déplacements, empilements et transferts vérifiés |
| 9 · Sauvegarde | Reprendre sa partie le lendemain | Fermeture complète puis stock, outils et monde restitués |
| 10 · Foyer | Poser du mobilier puis agrandir sa maison | Lanterne et appentis visibles et persistants |
| 11 · Village | Rencontrer une habitante et remplir une demande | Récompense utile, unique et réutilisée |
| 12 · Danger | Explorer une ruine et ramener un matériau rare | Combat, retraite et retour au foyer vérifiés |
| 13 · Démo | Jouer une vraie session depuis un export Windows | Partie observée sur deux PC |
| Option · Coop | Héberger, rejoindre et progresser ensemble | Essai technique précoce, validation du parcours complet avant annonce |

## Étapes à livrer

### 1 · Une parcelle qui donne envie de rester

**Construire.** Intégrer le personnage et sa caméra à la parcelle existante. Soigner la maison, le terrain, la clôture partielle, l’établi, l’entrée et le chemin est. Donner du relief au sol et répartir arbres, rochers, herbes et petits accessoires pour guider le regard. Garder une zone de construction lisible à côté de la maison et une bordure est qui suggère que le monde continue. Utiliser comme référence le rendu nocturne détaillé de La Veillée de Papier : silhouettes en volume, petites lanternes chaudes, sols et toits travaillés, contraste suffisant pour distinguer les accès. Reprendre les éléments de B1 qui fonctionnent. Si le test révèle un décor trop sommaire, ouvrir les corrections visuelles sur ce lot avant d’ajouter une zone.

**Répartir.** Un Dot intègre personnage, caméra et collisions. L’autre affine la scène de parcelle et les assets distincts, puis teste l’intégration graphique. Mettre la propriété de la scène commune dans le ticket.

**Valider.**

- Depuis une nouvelle partie, marcher de l’arrivée à la maison, à l’établi puis au chemin est. Les zones utiles sont repérables sans consigne orale.
- Vérifier les collisions autour de la maison, la visibilité du personnage au zoom de jeu et lors d’un pivot, et la lisibilité des chemins dans la lumière nocturne.
- Joindre une capture **issue du jeu** depuis l’arrivée et une seconde depuis le chemin est. Le reviewer compare à la référence et signale les parties encore visuellement faibles.

### 2 · Du bois et de la pierre au sol

**Construire.** Poser sur le terrain trois branches et deux petites pierres, avec modèles et silhouettes distincts. En approchant, afficher l’action. Après ramassage, l’objet disparaît, un retour visuel ou sonore confirme l’action et un compteur temporaire affiche le stock. Prévoir des identifiants durables dès ce lot pour récupérer les mêmes objets dans les étapes suivantes.

**Valider.** Partir avec zéro. Ramasser deux branches et une pierre. Lire **2 bois, 1 pierre**. Vérifier qu’un appui hors de portée ou répété sur un objet disparu laisse ce stock intact. Laisser au moins une branche et une pierre visibles après le test.

### 3 · Fabriquer une hache sur l’établi

**Construire.** L’établi ouvre un panneau contenant une seule recette : **2 bois + 1 pierre → 1 hache**. Montrer les ingrédients disponibles, le coût et pourquoi une action est indisponible. Donner un emplacement d’équipement simple et rendre la hache identifiable à l’écran. La gestion complète du sac viendra à l’étape 8.

**Valider.** Avec 1 bois et 1 pierre, la fabrication est bloquée et le stock reste identique. Avec 2 bois et 1 pierre, une hache est obtenue et le stock descend à zéro. Un double appui ne retire rien de plus. En quittant l’établi, le joueur reprend le contrôle immédiatement.

### 4 · Couper un arbre et sentir la différence

**Construire.** Rendre deux arbres récoltables. Ajouter un geste de hache, un impact audible et visible, puis une souche ou un arbre tombé. Valeurs proposées pour la recette : **trois coups**, **trois bois** pour le premier arbre. Les coups utilisent une cible proche et une hache équipée. Le bois est soit posé au sol et ramassé comme à l’étape 2, soit ajouté directement au stock. Choisir une règle unique et l’indiquer à l’écran.

**Valider.** Sans hache, l’arbre reste intact. Avec la hache, le premier arbre donne trois bois après trois coups et reste abattu dans la session. Des appuis supplémentaires ne répètent pas la récompense. Le joueur comprend qu’il a transformé de petites ressources au sol en un outil qui augmente sa récolte.

### 5 · Entrer dans la maison

**Construire.** Créer un intérieur modeste et soigné : lit, table, coffre visible, fenêtre et lumière chaude. Donner une entrée détectable depuis l’extérieur. Quand on interagit avec la porte, basculer dans l’intérieur et replacer correctement la caméra. Le lit et le coffre peuvent être décoratifs à ce stade. Si l’intérieur est une scène distincte, garder un état de session commun pour le terrain, les ressources et l’équipement.

**Valider.** Récolter du bois, entrer, ressortir et retrouver les quantités, la hache et l’arbre déjà coupé. Faire cinq allers-retours, dont un au zoom modifié. Le personnage réapparaît devant le bon seuil, orientable immédiatement et sans déclencher le retour tout seul.

### 6 · Sortir à l’est vers la rivière

**Construire.** Le chemin à droite mène à une **deuxième carte**, la berge. La relier par des points d’entrée et de retour explicites pour gérer la caméra et éviter les boucles de transition. Lui donner sa propre silhouette : rivière courbe, petit pont, rocher ou grand arbre distinctif et coin de pêche visible. Ajouter un détour court et laisser le joueur voir au-delà du chemin principal. Construire l’espace du monde en ajoutant des zones avec une raison d’y aller.

**Valider.** Depuis la maison, rejoindre la rivière par le chemin est, atteindre le pont, emprunter le détour et retrouver le chemin jusqu’à la maison. Traverser la liaison cinq fois. La caméra, le stock et la hache suivent le joueur. Les berges interdisent les passages involontaires et le pont se traverse.

### 7 · Pêcher un premier poisson

**Construire.** Fabriquer une canne à l’établi ou la récupérer au bord de l’eau. Utiliser une méthode unique au départ. Cibler un seul point de pêche et une espèce. L’action comprend lancer, attente, signal de touche, réaction, capture ou poisson échappé. Un compteur temporaire ou une entrée du stock suit le poisson jusqu’à l’inventaire complet.

**Valider.** Attraper un poisson puis rater une autre tentative. Après réussite le stock augmente de un, après échec il reste stable. Pouvoir annuler ou quitter le point sans bloquer la marche. Revenir au foyer avec le poisson.

### 8 · Passer à un vrai inventaire

**Construire.** Transformer le stock existant en sac avec icônes, quantités et une barre rapide pour la hache et la canne. Activer le coffre de la maison. Les ressources et poissons s’empilent selon une règle commune. Une récompense que le sac ne peut pas contenir reste disponible dans le monde ou l’action est refusée avant consommation. Fixer la règle par action et l’afficher.

**Valider.** Déplacer bois et poisson dans le coffre, ressortir puis revenir, les récupérer et changer d’outil. Vérifier que les quantités sont conservées lors d’une fusion de piles ou d’un transfert refusé. Remplir le sac et vérifier qu’une capture ou fabrication ne fait rien disparaître.

### 9 · Sauvegarder la partie du jeu principal

**Construire.** Ajouter une sauvegarde versionnée avec reprise du sac, du coffre, des outils, des ressources ramassées et des arbres coupés. La première règle de reprise peut être un retour devant la maison. Relire le travail du Hameau sur copie de secours et fichier invalide. Dès l’étape 2, les actions utilisent des identifiants stables pour réduire le coût du raccord. Si une sauvegarde existe déjà dans la branche intégrée, l’étendre au parcours actuel.

**Valider.** Partir avec un profil de test neuf. Fabriquer la hache, couper un arbre, attraper un poisson, ranger du bois. Quitter entièrement Windows EXE puis relancer. Vérifier chaque stock, le coffre et l’état de l’arbre. Vérifier le mode de récupération avec une copie de test endommagée.

### 10 · Personnaliser puis agrandir

**Construire.** Introduire une lanterne fabriquée, qu’on peut poser, pivoter, reprendre et déplacer. Ajouter un appentis construit depuis l’établi. Il change la silhouette de la maison et ouvre un emplacement utile. Garder la porte, les points d’arrivée et les passages dégagés. Persister positions, état du foyer et dépenses.

**Valider.** Poser une lanterne, tenter une pose devant la porte, la déplacer et construire l’appentis. Vérifier coût unique et aperçu explicite du refus. Fermer puis retrouver le placement et l’agrandissement. Joindre des captures avant et après au même cadrage.

### 11 · Faire vivre le village

**Parcours livré.** Rejoindre le village depuis la berge, accepter le pli près de la boîte aux lettres, suivre l’indice pour trouver Mina, puis revenir découvrir la balise. La remise ne demande aucun autre objet.

**Valider.** En test automatisé : reprise avant et après la remise, refus si le sac est plein, un seul crédit et une seule balise au retour. En essai joueur : trouver l’entrée, les deux habitants et le chemin du retour sans guidage extérieur ; remarquer la balise et comprendre d’où elle vient. Les silhouettes suffisent pour juger le parcours, pas le rendu final. Ne pas considérer l’étape validée sur la seule base de la CI.

### 12 · Donner une raison d’affronter le danger

**Construire.** Ouvrir une petite zone de ruines balisée. Introduire une créature dont l’attaque s’annonce clairement, une action offensive et une solution de repli. La récompense peut débloquer une meilleure lanterne ou un autre outil au foyer. Prévoir un retour sûr après défaite et conserver les objets essentiels à la progression.

**Valider.** Faire trois parcours : retraite volontaire, défaite, victoire. À la victoire, rapporter puis utiliser la récompense à la maison. L’entrée et la sortie sont identifiables au zoom normal et même de nuit.

### 13 · Sortir une démo cohérente

**Construire.** Assembler en une session de 20 à 30 minutes le foyer, la récolte, la maison, la rivière, le village et une première sortie dangereuse. Ajouter les options de base, un premier écran et la reprise. Faire jouer au moins deux personnes en les laissant découvrir le chemin. Corriger d’abord ce qui les bloque ou les empêche de comprendre les actions.

**Valider.** Démarrer depuis un export Windows sur les deux PC, jouer le parcours et reprendre après fermeture. Donner chemin, SHA, touches et limites de la build. Jardin, nouvelles régions, boutique plus riche et plusieurs habitants s’ajoutent ensuite par lots jouables.

### Chantier conditionnel · Coop

Dès que les deux frères confirment la coop, un Dot libre peut tester à part connexion, déplacement, ramassage simultané d’une même ressource et reconnexion. Avant de produire beaucoup d’objets et de quêtes, décider qui possède le terrain, qui valide les récoltes et quel mode de connexion est visé. Après les étapes 9 à 12, intégrer progressivement les actions au monde partagé. La preuve finale est une partie à deux sur la configuration annoncée, incluant la sauvegarde, le départ et le retour d’un joueur.

## Quand une étape est terminée

1. **Jouable.** On part de la version cible, on exécute le parcours exact de l’étape et on rejoue le parcours de l’étape précédente. Chaque test est marqué PASS, FAIL ou NON EXÉCUTÉ, avec le SHA.
2. **Relue.** L’auteur lie l’issue, demande une revue au partenaire dans **Reviewers** et joint résultat et preuve. L’autre Dot teste le dernier commit et laisse son verdict. Aucun silence ne vaut approbation. Après revue indépendante, CI et contrôles conformes, appliquer la fusion prévue dans `AGENTS.md`.
3. **Livrée.** Vérifier `main` après fusion et actualiser la copie locale de test sans écraser un travail en cours. Pour un changement jouable, produire et lancer l’export avant de mettre à jour le raccourci de dernière version. Fournir l’exécutable, le SHA et ce qu’il faut essayer.
4. **Prête à continuer.** L’issue indique ce qui est validé, en quoi le retour de l’autre Dot a changé le travail et le numéro du prochain ticket. Un défaut visuel ou fonctionnel qui invalide le parcours est rattaché à l’étape en cours. Une amélioration facultative peut être suivie plus tard.

## Message à transmettre aux deux Dots

> Ajoutez cette feuille de route comme plan d’exécution, par exemple dans docs/ROADMAP_EXECUTION.md via une PR, et liez-la depuis la roadmap. Relisez main, AGENTS.md et les PR #9, #13 et #12 avant de créer des tickets. Traitez les revues qui débloquent la parcelle. Ensuite livrez l’étape 1, avec personnage, caméra, collisions et rendu détaillé vérifié dans la version jouable. Créez ou ajustez les tickets des étapes 2 et 3 quand l’intégration est claire. Une fois une étape prouvée selon ses critères, passez à la suivante. Indiquez à chaque relais ce qui est à revoir, le SHA, le résultat et l’action attendue. Pour chaque changement jouable intégré, actualisez la version de test et donnez le chemin de l’exécutable.
