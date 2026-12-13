# Projet Lanterne

Nom de travail. Le titre définitif du jeu sera choisi plus tard.

Aventure de vie et d’exploration dans une campagne en miniature. Se construire un chez-soi, se lier aux habitants et rapporter de quoi aménager le terrain depuis des lieux où l’on n’ose pas encore s’aventurer.

![La Veillée de Papier, prototype Godot nocturne](docs/references/Veillee_Godot.png)

## Jouer à la base actuelle

Importez `game/project.godot` avec **Godot 4.8 standard** (GDScript, rendu Compatibility), puis lancez le projet avec **F5**. Version vérifiée localement : `4.8.stable.official.6b1d9928d`. Pour ouvrir depuis un terminal, avec Godot dans le PATH, lancez `godot --path game`.

- ZQSD, WASD ou flèches pour marcher.
- E/R pour pivoter de 45°, molette pour zoomer.
- Depuis l’arrivée de la parcelle, rejoignez la maison, contournez-la jusqu’à l’établi, puis suivez le sentier de l’Est.

C’est la première soirée du jeu. L’établi et la porte sont encore des repères ; le sentier n’ouvre pas encore sur une autre zone. Voir le [guide de la parcelle et sa recette](docs/PARCELLE_JOUABLE.md).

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
