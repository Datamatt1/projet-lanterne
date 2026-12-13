# Projet Lanterne — Vision du jeu et roadmap complète

**Document de conception et de production · 13 décembre 2026**
**Projet GitHub** · [Datamatt1/projet-lanterne](https://github.com/Datamatt1/projet-lanterne)
**Statut** · Projet Lanterne est le nom de travail. Les noms de lieux, les quantités et les mécaniques avancées ci-dessous sont des propositions de conception à mettre à l’épreuve.
**Pour les Dots** · Lire d’abord la vision, le jalon actif et la file de travail. Utiliser les issues pour l’exécution et les PR pour les revues. Le document contient la direction du jeu, le découpage et les règles qui évitent que deux développements parallèles se contredisent.

## 1. Le jeu que l’on veut faire

**Projet Lanterne est un jeu de vie et d’aventure en diorama 3D. Le joueur s’installe dans une petite maison, fait grandir son foyer et explore les environs pour rapporter des matériaux, des histoires et des savoir-faire.** Il doit pouvoir hésiter entre une soirée tranquille à aménager son terrain et une expédition plus risquée qui changera ce qu’il pourra faire au retour.

La référence à Stardew Valley porte sur l’attachement au lieu, la vie locale et l’alternance entre plusieurs activités. L’identité de Projet Lanterne repose sur la miniature en relief, la lumière dans la nuit et un lien mécanique entre **ce que l’on construit chez soi** et **les lieux où l’on peut s’aventurer**. Les lieux, personnages, objets et histoires seront originaux.

### Les quatre piliers

| Pilier | Ce que le joueur doit ressentir | Critère pour une nouvelle fonction |
|---|---|---|
| Un vrai chez-soi | « Cette maison a changé grâce à moi. » | Produit un changement visible ou ouvre un usage concret au foyer. |
| Des sorties qui valent le détour | « Je veux voir ce qu’il y a derrière ce pont. » | Offre un repère, une découverte ou un trajet intéressant. |
| Un village où l’on revient | « Je sais à qui parler et j’ai envie de le revoir. » | Relie un habitant à un lieu, à une activité ou à un changement du monde. |
| Un danger que l’on peut choisir | « Je pourrais rentrer maintenant, ou tenter un détour. » | Le risque est annoncé, le chemin du retour reste identifiable et la récompense sert une intention. |

### Une partie dans le jeu final

En début de soirée, le joueur vérifie ce qu’il lui reste pour améliorer l’atelier. Il longe le pont, croise une habitante qui signale une ancienne carrière, puis choisit de ramasser du bois en chemin ou d’arriver aux ruines plus tôt. Il observe une créature, esquive sa charge, décroche un fragment minéral et rentre avec les ingrédients d’une lampe plus puissante. Il la place devant sa maison et termine sur une parcelle visiblement différente. À sa prochaine sortie, cette lampe peut éclairer un embranchement auparavant difficile à lire. En coop, son partenaire peut travailler à l’atelier pendant qu’il explore, puis venir l’aider dans la zone risquée.

### Trois durées de jeu

- **Cinq minutes** — choisir un besoin, sortir près de chez soi et effectuer une amélioration visible.
- **Vingt à trente minutes** — remplir une demande, découvrir un trajet, prendre un risque et rentrer avec une ressource utile.
- **Plusieurs sessions** — passer d’une petite maison à un foyer aménagé, débloquer de nouvelles zones, se constituer un réseau d’habitants et se fixer ses propres objectifs.

### Ce qui est fixé et ce qui reste à tester

| Sujet | Orientation |
|---|---|
| Moteur et cible de départ | Godot 4.8 standard, GDScript, rendu Compatibility, export Windows. Protéger la lisibilité et la fluidité sur les deux PC. |
| Présentation | Dioramas 3D, perspective orthographique oblique, volumes lisibles, matières papier et bois, scène nocturne de référence. |
| Noyau du jeu | Maison et parcelle évolutives, craft utile, petite ville, exploration et combat dans des zones annoncées. |
| Coop | Proposition de conception pour deux joueurs, avec test précoce. Confirmer le périmètre, l’hébergement et le jeu à distance avec les deux frères. |
| Culture et rythme | Commencer par un petit jardin et des périodes de lumière seulement si cela renforce la boucle. Saisons, énergie, calendrier et calendrier social restent à arbitrer. |
| Contenu et nom | Noms donnés dans le document pour faciliter les discussions. Le titre final et la taille de la version commerciale seront décidés après la démo. |

## 2. Le monde à produire

Le monde se lit comme une suite de petites cartes denses et reconnaissables. Chaque zone a un point d’arrivée, un repère vu de loin, un trajet principal et un détour qui mérite d’être exploré. Les transitions relient des points nommés. Le joueur se repère grâce aux chemins, aux lumières et aux silhouettes avant d’avoir besoin d’une carte.

| Zone | Arrivée et repère | Activités | Déblocage et retour |
|---|---|---|---|
| **Le Foyer** | Maison, clôture, lanterne d’entrée | Ranger, fabriquer, placer, améliorer, choisir la sortie suivante | Accessible dès le début. Arrivée dégagée et interactions lisibles. |
| **Bourg du Pont** | Place, puits, pont et enseigne de l’atelier | Parler, échanger, accepter une demande, trouver une piste | Accessible au début. Le chemin du foyer est identifiable depuis la place. |
| **Bois des Lanternes** | Sentier balisé, arbre penché et clairière | Récolte sûre, embranchement facultatif, raccourci | Le sentier est indiqué au bourg. Les limites sûres sont visibles. |
| **Ruines de la Rive** | Arche brisée, borne lumineuse et passage de pierre | Première rencontre, minerai rare, secret, itinéraire de repli | Accessible après une préparation simple. La récompense a un usage immédiat à l’atelier. |
| **Carrière des Mousses** | Promontoire et paroi de roche claire | Récolte spécialisée, parcours en boucles, outil à améliorer | Après la démo, à condition d’introduire une décision distincte de celle des ruines. |
| **Marais aux Feux Doux** | Passerelles et nappes de brume basse | Observation, orientation par les lanternes, récolte propre à la zone | Après la démo, à condition que l’ambiance reste lisible sur les deux PC. |

### Mise en scène, lumière et son

- En zone sûre, laisser le joueur respirer. Utiliser des fenêtres chaudes, du bois, du tissu et un éclairage doux. En zone de danger, annoncer la rupture par silhouettes, sons et espace, avec des signaux lisibles indépendamment de la couleur.
- Distinguer les familles de lieux au premier regard : tuiles et pierre claire au bourg, arbre et chemins souples au bois, murs fracturés et relief aux ruines.
- La caméra orthographique oblique donne la lecture d’une miniature. Garder la marche relative à l’écran en rotation, tester les toits et arbres qui masquent le joueur, et traiter l’occlusion de façon prévisible. Le zoom conserve un personnage identifiable.
- Fabriquer un kit modulaire pour les maisons, barrières, lanternes et ponts. Utiliser les outils Blender pour les éléments marquants et des formes simples pour vérifier le gameplay.
- Donner la priorité au bruit du pas, du bois, de l’eau, du début d’attaque et de la réussite d’une action. Musiques d’ambiance courtes, volumes séparés et mix qui laisse entendre les signaux utiles.
- Pour chaque nouvelle zone, livrer une capture au zoom normal, une capture de nuit et un parcours observé sans instructions. Vérifier la lisibilité des obstacles et de l’interface à la résolution de test.

## 3. Les systèmes du jeu

### 3.1 Personnage, caméra et interactions

Les déplacements répondent au repère écran sur ZQSD, WASD, flèches et, plus tard, manette. Les diagonales gardent la même vitesse. Une interaction prend la cible visible la plus pertinente dans la portée. Si deux cibles se recouvrent, l’interface indique celle qui sera activée. Ramasser, parler, fabriquer et édifier ont chacun un retour clair. Le placement et le combat ont des états qui se quittent proprement. Vérifier les touches présentes dans le jeu et dans la branche active. La recette locale A1 utilise **F pour interagir**. Maintenir le même comportement dans le prochain test tant qu’un changement n’a pas été décidé et documenté.

### 3.2 Parcelle, maison et personnalisation

La maison commence modeste. Un premier appentis modifie sa silhouette et libère une zone d’atelier. La progression proposée relie quatre usages :

| Palier | Changement visible | Usage |
|---|---|---|
| 0. Maison d’arrivée | Petite maison, établi simple, coffre | Déposer et fabriquer les premiers objets. |
| 1. Appentis | Toit latéral, lanternes d’entrée | Installer un atelier extérieur ou un rangement supplémentaire. |
| 2. Pièce de vie | Intérieur accessible, meubles et fenêtres supplémentaires | Ranger, décorer et définir un point de retour. |
| 3. Terrain agrandi | Nouvelle bordure, chemin ou jardin | Choisir un espace de culture, un atelier spécialisé ou un coin décoratif. |

Le placement montre un aperçu, les raisons d’un refus et une rotation. Les objets occupés, le seuil de sortie, les points d’arrivée et les corridors de circulation restent praticables. Déplacer un meuble traite ensemble son ancienne et sa nouvelle position. Un conteneur plein reste intact lors d’un déplacement ou avertit avant toute opération qui modifierait son contenu. Tester les annulations et les déplacements puis le rechargement. Départ proposé sur une grille simple, avec alignement à la vue du joueur. Explorer un placement plus libre quand le déplacement sur la parcelle est fiable.

### 3.3 Récolte, inventaire et craft

Les premières ressources se reconnaissent de loin par leur silhouette. Le bois et la pierre sont proches du foyer. La fibre enrichit les recettes suivantes. Les matériaux de danger ouvrent des améliorations particulières. Introduire toute nouvelle ressource avec la première recette qui la rend compréhensible.

| Exemple de recette | Entrées d’essai | Utilité |
|---|---|---|
| Lanterne d’entrée | Bois et pierre | Première modification visible du terrain. |
| Coffre | Bois | Garder les matériaux de plusieurs sorties. |
| Appentis | Bois, pierre et éventuellement un savoir-faire | Ajouter un emplacement d’atelier. |
| Lampe de sortie | Fibre et fragment des ruines | Faciliter la lecture d’un embranchement sombre. |
| Réparation d’outil | Matériau commun et exigence d’atelier | Rétablir l’accès à une ressource ou à un trajet précis. |

Quantités d’essai pour la première soirée : **2 bois + 1 pierre** pour la lanterne et **4 bois + 3 pierres** pour l’appentis, à ajuster en observant les trajets. Prévoir assez de ressource accessible pour réussir sans attendre la repousse. La recette annonce les ingrédients, le stock pertinent et la raison quand l’action est indisponible. Valider préconditions et capacité de sortie avant de consommer. Si l’action est refusée ou interrompue, ni la quantité ni le résultat ne doivent changer. Les sorties secondaires deviennent plus intéressantes quand elles offrent un autre bénéfice ou un raccourci.

### 3.4 Village, habitants et demandes

Trois rôles constituent la première équipe de personnages. **Mara**, artisane, aide à installer l’atelier et fait découvrir l’appentis. **Noé**, passeur, connaît les franchissements et les raccourcis. **Alma**, herboriste, apprend au joueur à reconnaître certaines ressources ou des signes de danger. Ce sont des noms et métiers de travail.

Écrire deux à quatre échanges spécifiques par habitant avant de produire un système complet de relations. Une demande a un déclencheur lisible, une résolution simple et une récompense à usage clair. Le journal rappelle où aller. Prendre en charge l’arrivée avec les objets déjà en stock, un inventaire plein, la reprise entre acceptation et retour, et le versement unique de la récompense. Pour les horaires, garder des créneaux reconnaissables et une solution quand un PNJ essentiel est absent. Introduire les relations approfondies après avoir vérifié que les testeurs retiennent déjà au moins un prénom, un rôle ou une scène.

### 3.5 Exploration, combat et récompenses

Structure de la première zone dangereuse : seuil visible → espace sûr d’observation → première rencontre → ressource ou raccourci → sortie claire. Une créature d’essai attend le joueur, annonce une charge et expose un court temps de récupération. Le joueur peut reculer, esquiver ou frapper. Les portes, arbres et changements de caméra restent lisibles. La récompense finale alimente un usage du foyer.

Le combat commence avec une attaque et une option défensive. Régler la portée, le signal sonore et le temps de réaction avant d’ajouter des armes. L’échec ramène vers un point sûr avec une conséquence légère à tester. Protéger la maison, les objets placés et les éléments indispensables à la progression. Tester le retrait en cours de combat, les cibles au bord de l’écran, les collisions près de l’entrée et la reprise d’une sauvegarde après une sortie. En coop, préciser la récompense, l’état d’un joueur à terre et le déroulement lorsque l’autre change de zone.

### 3.6 Économie, temps et progression

Le bois sert à construire et à fabriquer. Le fragment rare sert à ouvrir une amélioration identifiée. Une monnaie peut être ajoutée quand un achat propose un vrai choix. Une petite boutique avec quelques biens suffit à la démo. Conserver un moyen de reprendre la boucle après avoir dépensé ou déplacé un objet clé. Éviter la progression qui exige de répéter plusieurs fois un détour identique. Pour le jardin, commencer par une plante qui rend un service concret et tester l’entretien avant d’étendre le système aux saisons.

### 3.7 Sauvegarde et reprise

Une partie stocke l’identité du foyer, la position ou le point de retour, l’inventaire, les conteneurs, les améliorations, les objets placés et l’état des demandes. Utiliser des identifiants persistants pour zones, points, recettes, objets et quêtes. Préparer une écriture temporaire validée puis remplacée, une version de schéma et une sauvegarde précédente récupérable. Traiter les migrations à chaque changement de format. Tester cinq cas : première partie, reprise normale, sauvegarde précédente, fichier illisible et interruption pendant l’écriture. Une copie de test et un profil dédié protègent la partie du joueur lors des vérifications et des imports.

### 3.8 Coop à deux

Proposition : une parcelle partagée, des inventaires personnels, des coffres communs et un hôte détenteur de la sauvegarde. Chaque action qui change le monde passe par une validation, locale en solo et côté hôte à deux. Tester un même objet demandé simultanément, deux joueurs utilisant un coffre, une dépense commune ainsi qu’une arrivée tardive après placement d’un objet. Définir les droits sur les biens partagés et la conduite à tenir si des joueurs changent de zone séparément. Version initiale du test sur le même réseau, puis essai depuis les deux domiciles si le jeu à distance est retenu. L’intégration reflète le mode de connexion effectivement vérifié.

### 3.9 Interface et accessibilité

Une piste d’objectif et une indication d’interaction suffisent au début. L’inventaire, l’atelier, le journal et les options ont des conventions de retour identiques. Prévoir un texte lisible, un contraste de nuit suffisant, le réglage des volumes, des signaux d’attaque qui ne reposent pas uniquement sur la couleur et, avant la bêta, des options pour réduire les effets intenses et modifier les touches. Tester des claviers AZERTY et QWERTY, une fenêtre réduite et un écran complet.

## 4. Les trois parcours de référence

| Parcours | Entrée | Fin observable |
|---|---|---|
| **Première soirée · 10 à 15 min** | Sortir de la maison, trouver la place, obtenir une indication, rejoindre le bois. | Fabriquer et poser une lanterne, installer l’appentis d’essai, quitter puis retrouver le foyer et le stock. |
| **Démo · 20 à 30 min** | Reprendre la première soirée, rencontrer un habitant et préparer les ruines. | Revenir d’une courte expédition, utiliser la récompense et identifier la prochaine amélioration. |
| **Coop · 20 min** | Un joueur héberge, l’autre rejoint. Ils se répartissent une sortie et l’aménagement. | Aucun doublon après une action concurrente. Le monde est cohérent après reconnexion et redémarrage de l’hôte. |

## 5. Roadmap de production

Les tailles de contenu donnent des plafonds de départ et les versions sont des noms de jalons. Avancer sur preuve de jeu. Les branches anciennes et les exports locaux servent à vérifier ou à reprendre du travail, selon leur état de fusion.

| Jalon | Résultat jouable | Contenu cible | Dépendances |
|---|---|---|---|
| J0 · Référence et relais | Les deux PC ouvrent la même version. Une PR est testée au SHA indiqué. | Diorama, guide Windows, revue croisée. | Dépôt, droits, Godot et première PR. |
| J1 · Un endroit où rentrer | Parcelle → village → pont → parcelle. | Personnage réutilisable, parcelle, place, liaisons. | A1 et B1 puis intégration A2. |
| J2 · Première soirée | Bois → lanterne → appentis → sauvegarde → reprise. | Deux ressources, un établi, un meuble, un agrandissement, une demande simple. | J1, règles de stock et de placement. |
| J2R · Essai coop en parallèle | Héberger, rejoindre, récolter à deux, reconnecter. | Une scène isolée, état détenu par l’hôte, deux PC. | Coop retenue, déplacement et action minimale. |
| J3 · Un village vivant | Suivre une demande, obtenir un savoir-faire et s’en servir. | Trois habitants au maximum, atelier, journal léger, trois demandes au total. | J2 et sauvegarde des demandes. |
| J4 · Première sortie dangereuse | Observer, combattre ou se replier, rentrer avec une ressource utile. | Une petite zone, une créature, une récompense, une amélioration. | J2, J3 pour introduire le lieu. |
| J5 · Coop de bout en bout | Finir ensemble le cycle foyer → sortie → foyer et reprendre. | Partage des ressources, reconnexion, export deux joueurs selon la cible. | J2R, J3 et J4. |
| J6 · Démo jouable | Parcours compréhensible de 20 à 30 min sur un export indépendant. | Quatre zones dont foyer, village, bois et ruines. | J4, et J5 si la démo annonce la coop. |
| J7 · Alpha de contenu | Plusieurs soirées, plusieurs trajectoires de progression. | Deux extensions de foyer, une nouvelle région à la fois, jardin pilote et économie légère. | J6 et synthèse des essais. |
| J8 · Bêta et livraison | Nouvelle partie, reprise, progression complète, export et compatibilité vérifiés. | Stabilisation, options, accessibilité, outillage de livraison, polish. | J7 et coupe du contenu restante validée. |

### J0 et J1 · Transformer le prototype en jeu éditable

- Vérifier le véritable état de main, des issues A0/B0, A1/B1, de leurs revues et des branches locales. La [PR A0](https://github.com/Datamatt1/projet-lanterne/pull/3) était ouverte lors de la consultation. Le dossier local de travail contient une recette de première soirée et un banc A1. Faire correspondre chacun à son commit avant de fusionner du travail ou de le refaire.
- Exporter une référence ou fournir un lancement reproductible. Les deux PC vérifient déplacement, pivot, pont, éclairage, résolution et commandes.
- **Lot A1** · Extraire ou intégrer un personnage et une caméra réutilisables. Tester la marche relative à l’écran, la stabilité de la vitesse et la sélection d’interaction.
- **Lot B1** · Ouvrir une parcelle indépendante, déplacer un accessoire depuis Godot, placer maison, établi, sortie et arrivée, vérifier collisions et lisibilité de nuit.
- **Lot A2** · Brancher les points d’arrivée. Relier la place, le pont et la parcelle sans dupliquer l’état joueur.
- **Critère de sortie** · Dix aller-retours. Les arrivées sont correctes, le joueur reste contrôlable et la caméra n’empêche pas d’identifier la sortie. Un second Dot peut éditer un objet sans régénérer le diorama entier.

### J2 · Fermer la première boucle de progression

- Établir le petit contrat qui relie ressource, recette, surbrillance d’interaction, inventaire et objet posé. Créer une scène isolée d’établi pour raccourcir les tests.
- Récolter les premiers ingrédients et afficher les stocks. Fabriquer une lanterne quand il y a de la place et refuser proprement sinon. Réserver la ressource pendant la validation si une action peut se croiser avec une autre.
- Poser et déplacer la lanterne. Afficher le refus en cas d’occupation ou d’obstruction. Construire un appentis en modifiant la silhouette du bâtiment.
- Réaliser sauvegarde, reprise et secours minimal avant la première exportation complète. L’art final vient après le parcours. Faire jouer la première soirée à l’autre frère sans lui expliquer le chemin.
- **Critère de sortie** · 10 à 15 minutes visées. Le joueur dispose de ce qu’il faut pour allumer son terrain. La lanterne, le stock et l’appentis se retrouvent après fermeture. Une recette ratée ne consomme rien.

### J2R · Tester les risques réseau avant de grossir

- Préparer une petite scène isolée. Deux joueurs voient leur mouvement et peuvent tenter de prendre le même objet. Vérifier arrivée tardive, reconnexion, résultat du refus et séparation des versions.
- Formaliser le partage des stocks et des objets. Consigner ce qui doit continuer lorsque l’hôte ferme la partie et ce qui pourra être repris à la prochaine connexion.
- **Critère de sortie** · Un compte rendu sur deux PC précise ce qui fonctionne localement et à distance, qui héberge et quels services sont éventuellement utilisés. L’équipe valide la cible avant J5.

### J3 · Donner une raison de retourner en ville

- Introduire Mara sur un trajet naturel. Donner une demande à un seul objectif, l’indication utile et un pouvoir d’agir immédiatement au retour.
- Déployer le journal quand il sert à retrouver une destination ou une piste. Brancher ensuite les deux autres habitants, leurs emplacements et quelques interactions contextuelles.
- Une petite boutique ou un échange n’arrive que si le joueur dispose de ressources superflues et d’au moins deux usages attractifs.
- **Critère de sortie** · Un joueur réussit la demande sans guidage vocal. La récompense peut être utilisée immédiatement. Relancer avant ou après remise ne recrée pas la récompense et la demande continue correctement.

### J4 · Première aventure avec tension et retour

- Prototyper le combat dans un espace réduit avec une créature. Valider signal, portée, tentative d’approche, repli et reprise après échec.
- Construire les ruines autour de cette première rencontre. Ajouter une prise de risque facultative, un repère de sortie et un matériau qui a un usage chez soi.
- **Critère de sortie** · Un testeur détecte la menace avant l’impact et comprend son éventuelle défaite. Une réussite donne une récompense utilisée au foyer dans la même session. Le retour reste possible même après avoir perdu le combat.

### J5 · Rendre le parcours à deux robuste

- Brancher récolte, coffre, craft, placement, progression et combat sur les règles de monde partagé. Décider si les joueurs peuvent explorer des zones différentes ou si le groupe voyage ensemble pour cette version.
- Gérer l’accès réel à la partie, l’arrivée tardive et le redémarrage de l’hôte. Vérifier les quêtes partagées et personnelles selon les décisions prises.
- **Critère de sortie** · À deux, terminer le parcours de référence, quitter, reprendre. Un ramassage, une recette, une récompense et un placement commandés en même temps produisent chacun un résultat cohérent. Prouver la portée de la coop sur la configuration annoncée.

### J6 · Former la démo

- Rassembler les quatre cartes en un parcours de 20 à 30 minutes. Ajouter menu, reprise, volumes, affichage, aide contextuelle et état des sorties. Réduire les allers-retours dont la valeur n’apparaît pas pendant les essais.
- Observer au moins deux parties sans coaching. Demander aux testeurs ce qui a changé au foyer, où ils voulaient aller et comment ils ont reconnu la menace.
- **Critère de sortie** · Export Windows depuis un commit identifiable, lancé hors éditeur sur les deux PC, sans blocage de progression. Chemin vers l’exécutable, touches et problèmes connus sont joints à la livraison.

### J7 · Élargir la durée de vie

- **Foyer** · Intérieur aménageable et vraie surface supplémentaire. Ajouter meubles et variantes en lots qui modifient une silhouette ou une activité.
- **Régions** · Construire la carrière ou le marais selon la demande des testeurs. Une nouvelle région doit apporter sa propre façon d’explorer et une amélioration utile.
- **Habitants** · Créer des suites de demandes et quelques rendez-vous. Introduire les horaires plus riches seulement après les avoir rendus compréhensibles.
- **Jardin** · Tester un petit cycle de culture reproductible et utile. Évaluer les saisons, la météo, la fatigue et l’économie à partir de cette expérience.
- **Critère de sortie** · Plusieurs séances consécutives peuvent avancer avec des objectifs variés, des retours au foyer visibles et une sauvegarde stable.

### J8 · Bêta, performance et publication

- Fixer les options et la taille du contenu. Valider les licences des ressources, les crédits, l’accueil en jeu, les performances sur le PC le moins puissant et les transitions entre versions.
- Organiser deux niveaux de tests : recette courte pour chaque build et session complète avant une livraison publique. Rejouer les cas de perte réseau, sauvegarde altérée, changement des touches et redimensionnement.
- **Critère de sortie** · Deux installations propres permettent nouvelle partie et reprise. Les frontières du contenu et les problèmes connus sont explicites, la build est versionnée, et les frères donnent leur accord pour la diffusion.

## 6. File de travail pour vos deux Dots

### D’abord, comparer au dépôt

Sur le dépôt distant consulté, la roadmap de main était encore la version courte. Dans le dossier local de travail, la première soirée et le protocole de relais étaient déjà documentés. Les branches actives peuvent évoluer. À la prise de mission, relire **main, issues, PR ouvertes et revues récentes**. Identifier ce qui est livré, en revue ou uniquement dans un prototype. Actualiser le jalon actif après cette lecture.

| Ordre | Travail | Proposition de responsable | Dépendance ou test |
|---|---|---|---|
| 1 | Revue de la base jouable et mise à jour des résultats existants | Dot du frère, avec Datamatt1 en réponse | A0/B0 et SHA exact. Jouer du départ au pont. |
| 2A | Personnage, mouvement et caméra intégrables | Dot de Matthieu | Examiner A1 en cours. Tester ZQSD et WASD, pivot et interaction. |
| 2B | Parcelle avec maison, atelier et deux repères | Dot de Théo | Examiner B1 en cours. Scène indépendante, capture et déplacement d’accessoires. |
| 3 | Transition principale et retour vers le foyer | Responsable de l’intégration | Après 2A/2B. Dix transitions et aucun emplacement bloqué. |
| 4A | Données d’objet, ramassage, inventaire et première recette | Un Dot selon disponibilité | Contrat d’objet partagé. Stock insuffisant et inventaire plein testés. |
| 4B | Placement de lanterne et décor de l’appentis | L’autre Dot | Utiliser un objet d’essai jusqu’au raccord. Valider occupation et retour au foyer. |
| 5 | Persistance, branchement de l’action et première soirée | Responsable de l’intégration et revue croisée | Relier 4A/4B, tester sauvegarde et reprise sur un clone propre. |
| À côté de 4–5 | Expérience coop isolée | Dot disponible | Après décision sur la coop. Garder les scènes de production indépendantes de l’essai. |

Chaque ligne devient un ou plusieurs tickets selon ce qui existe sur GitHub. Garder deux chantiers exécutables en parallèle et quelques tickets prêts. Détail minimal d’un ticket : parcours, dépendances, propriétaire, fichiers partagés, résultat attendu, vérification. Pour les jalons éloignés, conserver des objectifs avant de créer tous les tickets.

### Règles des relais

1. **Avant de coder.** Lire `AGENTS.md`, `docs/ROADMAP.md`, la présente feuille de route et, si disponibles dans la branche, `docs/PREMIERE_SOIREE.md` et `docs/RELAIS_DOTS.md`. Actualiser les références. Prendre un ticket attribué et annoncer branche et fichiers en conflit possible. Personnage, monde, data et interface peuvent se développer en parallèle si les contrats sont écrits et stables.
2. **Quand une PR est prête.** Lier l’issue, renseigner **Reviewers** avec `theodanel` pour une PR de Matthieu et `Datamatt1` dans l’autre sens. Noter le **SHA**, l’environnement, le parcours, les résultats obtenus et limites. Ajouter une capture lors d’un changement visuel ou un court enregistrement en cas de problème de déplacement.
3. **Quand la revue arrive.** Lire le résultat sur GitHub, vérifier le SHA, traiter les points bloquants et republier le SHA testé si la branche a bougé. Un Dot peut fusionner ce SHA après approbation indépendante et réussite des contrôles requis. Le Dot reprend ensuite un ticket prêt et indépendant en attendant un retour.
4. **Après intégration.** Mettre à jour la copie de test sur le PC de référence en préservant les éventuelles modifications locales. Lancer l’export dans un nouveau dossier de version, jouer le parcours court et rapporter le chemin de l’exécutable et le SHA. Conserver une build précédente facilement accessible.
5. **Quand Matthieu ou Théo propose une idée.** Enregistrer l’expérience observée, le résultat espéré et le lien vers la build. Un bug bloquant passe au jalon courant. Une évolution qui change la direction est à valider par les frères. Une hypothèse se teste avec la plus petite scène ou variante possible.

Si une revue attend une fusion ou si aucun ticket prêt ne reste, les Dots peuvent préparer une recette, clarifier une dépendance, vérifier une build ou proposer un ticket lié au prochain jalon. Les accès GitHub, la disponibilité des PC et les capacités de programmation des tâches déterminent la cadence de reprise. Le contrat de revue reste le même quand le relais s’effectue plus tard.

## 7. Organisation technique et qualité

| Sujet | Orientation de travail | Test ou signal |
|---|---|---|
| Scènes | Parcelle, village, bois et ruines séparés. Personnage, stations et props réutilisables. Un propriétaire temporaire pour les fichiers communs. | La scène s’ouvre seule et un second Dot la modifie sans toucher au monde principal. |
| Données | Séparer la définition des objets, recettes et zones des données d’une partie. | Renommer un libellé conserve les objets déjà sauvegardés. |
| Interfaces | Actions de jeu centralisées et UI séparée. Utiliser les actions Input Map après migration explicite. | Même résultat à l’atelier via l’interface et le mode de validation de test. |
| Performance | Vérifier le PC de référence et le plus lent. Mesurer les scènes lourdes avant d’augmenter lumières, ombres ou géométrie. | Aucune saccade qui gêne le contrôle dans les parcours cible. Documenter les performances observées avant de promettre une cible. |
| Ressources | Garder les sources utiles, leurs auteurs et licences. Ignorer `.godot`, exports, caches, secrets et sauvegardes. | Clone propre fonctionnel. Ressources nécessaires au projet recensées. |
| Tests | Automatiser les règles répétables : recettes, sauvegarde, occupation et mutations concurrentes. Garder en jeu les contrôles d’ambiance, de caméra et de sensations. | PR testée sur son SHA. Réseau validé sur deux machines selon le jalon. |
| Releases | Dossier ou archive nommés avec numéro et SHA. Notes courtes, commandes, chemin, limites et compatibilité. | L’autre frère peut rejouer la version sans Godot ni ambiguïté sur l’exécutable. |

### Ce qui doit être rejoué avant une build

- Lancer la partie depuis une installation propre, ouvrir les menus, attendre quelques secondes et marcher.
- Effectuer le trajet foyer → village → foyer. Tester l’interaction, une recette possible et une recette impossible, un placement valide et un placement refusé.
- Quitter, relancer et contrôler stock, construction et objet posé. Rejouer une sortie dangereuse lorsque le jalon la contient.
- Pour une build coop : connecter, récolter la même ressource de manière concurrente, sauvegarder, se déconnecter et reprendre.
- Contrôler au moins une capture de nuit. En cas de retour, fournir le SHA, l’action, le résultat attendu et observé.

## 8. Questions à trancher après avoir joué

| Décision | Moment | Preuve attendue |
|---|---|---|
| Coop prioritaire, distance et hébergement | Avant J2R | Les frères fixent la configuration qu’ils veulent réellement utiliser. |
| Règles de caméra et touche d’interaction | J1 | Le parcours se joue avec aisance en AZERTY et QWERTY, et la caméra ne masque pas les actions importantes. |
| Coût de la première lanterne et de l’appentis | J2 | Plusieurs essais confirment que les trajets sont assez courts et les achats lisibles. |
| Heure, sommeil et cultures | Après J3 ou en J7 | Un essai mesure si le temps crée des choix intéressants ou détourne du foyer et de l’exploration. |
| Perte en cas d’échec et dynamique du danger | J4 | Les deux frères peuvent expliquer ce qui les a fait échouer et veulent retenter une sortie. |
| Périmètre de la démo et conditions de diffusion | J6 | Essais externes, qualité de la sauvegarde, performances et coût des corrections. |
| Titre définitif et version de lancement | Après validation de la démo | Identité du jeu tangible, contenu atteignable et conditions de publication confirmées. |

## 9. Consigne courte à donner au Dot avec ce document

> Ajoute ce document comme référence de design dans le dépôt de Projet Lanterne via une PR. Garde la roadmap actuelle comme tableau des jalons actifs et ajoute un lien vers cette version détaillée. Commence par lire main, les tickets et les PR pour identifier le premier blocage réel du parcours « Première soirée ». Propose quelques tickets exécutables dans l’ordre et coordonne avec le Dot de Théo via les Issues et Reviewers. Développe un lot jouable à la fois, donne le SHA et le chemin de l’exécutable quand une build est prête, et conserve les décisions de design dans GitHub. Les frères valident les changements de direction ; les Dots peuvent fusionner les PR admissibles après revue indépendante.

### Documents de départ du projet

- `docs/ROADMAP.md` et `docs/VISION.md` sur [le dépôt Projet Lanterne](https://github.com/Datamatt1/projet-lanterne).
- `docs/PREMIERE_SOIREE.md` et `docs/RELAIS_DOTS.md` dans les fichiers de travail locaux au moment de la rédaction. Comparer à main avant publication.
- Le prototype « La Veillée de Papier » fournit les repères visuels. Les valeurs d’équilibrage et les extensions proposées ici sont à valider en jeu.
