# Le Village des Saules

Aventure de vie et d’exploration dans une campagne en miniature. Se construire un chez-soi, se lier aux habitants et rapporter de quoi aménager le terrain depuis des lieux où l’on n’ose pas encore s’aventurer.

![La Veillée de Papier, prototype Godot nocturne](docs/references/Veillee_Godot.png)

## Jouer à la base actuelle

Importez `game/project.godot` avec **Godot 4.8 standard** (GDScript, rendu Compatibility), puis lancez le projet avec **F5**. Version vérifiée localement : `4.8.stable.official.6b1d9928d`. Pour ouvrir depuis un terminal, avec Godot dans le PATH, lancez `godot --path game`.

- ZQSD, WASD ou flèches pour marcher.
- E/R pour pivoter de 45°, molette pour zoomer, Tab pour masquer le cartouche.
- Depuis l’entrée, marchez jusqu’au puits, contournez une maison et traversez le pont.

Le dépôt démarre avec la promenade 3D nocturne « La Veillée de Papier » du comparatif réalisé par Dot. Les systèmes du jeu complet sont planifiés dans les jalons ci-dessous.

## Démarrer à deux

1. Créez un dépôt GitHub privé vide sur votre compte ou dans votre organisation. Depuis ce dossier déjà initialisé, lancez `git remote add origin https://github.com/VOTRE-COMPTE/village-des-saules.git`, puis `git push -u origin main`. Si vous partez du ZIP, faites d’abord `git init -b main`, `git add .` et `git commit -m "Initialiser Le Village des Saules"`.
2. Invitez l’autre frère comme collaborateur. Chaque frère clone le dépôt sur son PC et connecte son Dot à son propre environnement de travail.
3. L’un de vous amorce les [premiers tickets](docs/PREMIERS_TICKETS.md) dans GitHub Issues. Fermez les tickets au fil des fusions et suivez leur progression dans Issues ou un tableau GitHub Projects.
4. Adaptez les deux [briefs de démarrage](docs/PROMPTS_DOTS.md) avec l’URL et les numéros d’issues, puis envoyez-les chacun à votre Dot.
5. Commencez par le passage de relais décrit dans le [guide des deux Dots](docs/TRAVAIL_A_DEUX.md). Une fois validé, lancez les premiers travaux en parallèle.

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
