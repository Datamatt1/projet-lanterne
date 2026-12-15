# Projet Lanterne

Nom de travail. Le titre définitif du jeu sera choisi plus tard.

Aventure de vie et d’exploration dans une campagne en miniature. Se construire un chez-soi, se lier aux habitants et rapporter de quoi aménager le terrain depuis des lieux où l’on n’ose pas encore s’aventurer.

![La Veillée de Papier, prototype Godot nocturne](docs/references/Veillee_Godot.png)

## Jouer à la base actuelle

Importez `game/project.godot` avec **Godot 4.8 standard** (GDScript, rendu Compatibility), puis lancez le projet avec **F5**. Version vérifiée localement : `4.8.stable.official.6b1d9928d`. Pour ouvrir depuis un terminal, avec Godot dans le PATH, lancez `godot --path game`.

- **ZQSD**, **WASD** ou **flèches** pour marcher ; **E/R** pour pivoter ; **molette** pour zoomer.
- **F** pour l’action indiquée à l’écran ; **I** pour ouvrir le sac ; **Échap** pour fermer un panneau.

### La promenade des Saules

1. Sur la parcelle, approchez-vous de l’établi ou de la porte du foyer, puis appuyez sur **F** quand l’action s’affiche. L’établi sert notamment à fabriquer une hache, une canne à pêche et une lanterne.
2. Suivez le **chemin de l’Est**, puis utilisez **F** au passage vers la Berge. Traversez le pont et longez la rive jusqu’au panneau **Village des Saules**. Appuyez sur **F** pour entrer.
3. Le panneau au bout du chemin sud permet de revenir à la Berge avec **F**. Reprenez le chemin en sens inverse pour rentrer au foyer.

**Village vide ?** C’est normal dans une copie publique sans les modèles des habitants. On peut quand même visiter le village et revenir au foyer. Avec le lot de modèles local autorisé, parlez à Tao avec **F** : il passe près de la boîte aux lettres au début de la visite. Après avoir accepté son pli, le journal indique où chercher Mina. Voir [Habitants des Saules](docs/HABITANTS_DES_SAULES.md) pour le lot local et [Village des Saules](docs/VILLAGE_DES_SAULES.md) pour le trajet.

Pour les premiers essais de la parcelle, voir la [recette historique](docs/PARCELLE_JOUABLE.md).

La Veillée de Papier reste le prototype nocturne d’origine : ouvrir la scène Maquette.tscn dans Godot et lancer avec F6.


## Démarrer à deux
Le dépôt GitHub est public. Pour contribuer, connectez-vous avec un compte collaborateur, puis clonez le projet :

~~~sh
git clone https://github.com/Datamatt1/projet-lanterne.git
~~~

Gardez une branche par ticket et une pull request par changement. Pour la première passe, commencez par [les tickets A0 et B0](docs/PREMIERS_TICKETS.md), le [guide des deux Dots](docs/TRAVAIL_A_DEUX.md) et les [briefs de démarrage](docs/PROMPTS_DOTS.md). B0 commence quand la PR d'A0 est disponible sur GitHub.

## Documents du projet

| Document | Usage |
|---|---|
| [Vision du jeu](docs/VISION.md) | Boucle de jeu, monde, direction artistique, hypothèses de coop |
| [Roadmap](docs/ROADMAP.md) | Jalons jouables, dépendances et critères de validation |
| [Travail à deux](docs/TRAVAIL_A_DEUX.md) | Branches, responsabilités, revues et tests |
| [Premiers tickets](docs/PREMIERS_TICKETS.md) | Issues à créer pour lancer le premier jalon |
| [Prompts pour les Dots](docs/PROMPTS_DOTS.md) | Briefs à envoyer et format de revue |
| [Décisions](docs/DECISIONS.md) | Choix actés et questions à trancher |
| [AGENTS.md](AGENTS.md) | Consignes communes aux agents |
