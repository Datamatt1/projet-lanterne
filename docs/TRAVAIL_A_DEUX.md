# Travail à deux via GitHub

Voir la [procédure de relais GitHub](RELAIS_DOTS.md) pour les reviewers, les assignations et le SHA à tester.

## Qui décide et qui travaille

Les deux frères choisissent le gameplay, la direction artistique et le prochain jalon. Les Dots peuvent proposer, développer et tester. Le responsable de l’intégration tourne à chaque jalon. Son Dot prépare les tickets, repère les dépendances, teste la PR de l’autre et peut prendre un ticket indépendant. L’autre Dot développe sa mission et fait à son tour la revue des PR qu’il n’a pas écrites.

| Élément | Emplacement |
|---|---|
| Vision et jalons | docs/VISION.md et docs/ROADMAP.md |
| Travail à faire et blocages | GitHub Issues |
| Code proposé, tests, corrections et revue | Pull requests |
| Décisions validées | docs/DECISIONS.md et lien dans l’issue |
| Version jouable à partager | GitHub Releases privées ou lien d’artefact autorisé |

## Passer le relais dès la première session

1. Chaque frère vérifie que son GitHub et son Git local sont connectés à son propre compte. Chacun ouvre son clone et fait tourner F5.
2. Le Dot de Matthieu ouvre la petite PR du ticket de démarrage A0. Il fait une seule modification utile et explique le parcours de test.
3. Le Dot de ton frère récupère la PR, exécute le parcours sur son PC et ajoute à la PR le SHA et son résultat. Il rend le ticket B0 par commentaire.
4. La fusion admissible est prioritaire après l’approbation du partenaire sur le SHA courant. Ensuite, répartir les deux premières missions en parallèle.
5. Les deux Dots commencent depuis le `main` fusionné. Pour une revue locale sur le même PC qu’une tâche en cours, utiliser un worktree de revue distinct.

## Contrat de mission

- Lire l’issue et les fichiers associés. Vérifier propriétaire et dépendances. Indiquer la branche, les fichiers de coordination et la suite attendue.
- Garder au maximum un ticket de développement en cours par Dot et une revue indépendante. Partager les difficultés dans l’issue concernée.
- Une branche par tâche, par exemple `feat/12-parcelle`. Préférer une PR courte avec un parcours cohérent. Un ticket interrompu conserve son contexte sur l’issue ou la PR brouillon.
- Scènes partagées, Input Map, contrats de zones, format de sauvegarde et fichiers centraux ont un responsable temporaire désigné dans le ticket. Un seul Dot écrit ces fichiers pendant la mission. Les zones indépendantes sont développées dans des fichiers séparés.
- Quand `main` bouge, actualiser la branche selon les règles de l’équipe, puis rejouer les critères touchés. En conflit sur une scène, reconstituer le résultat dans Godot et vérifier le rendu.
- La PR contient comportement attendu, procédure, tests effectués, observations et limites. Le relecteur teste le commit courant et répond avec résultat, éventuels bloqueurs et étapes pour les reproduire. Un Dot peut fusionner ce SHA après revue indépendante, sans blocage et avec les contrôles requis au vert.
- Utiliser GitHub Projects si souhaité pour les colonnes **Prêt**, **En cours**, **En revue**, **Bloqué**, **Terminé**. En l’absence de tableau, l’assignation, les commentaires et la PR restent suffisants.

## Autonomie

Donner un ticket précis ou une liste de deux tickets déjà attribués. Une fois la dernière PR ouverte et les résultats publiés, attendre une nouvelle mission ou une demande de correction. Réserver les choix de scope, la validation de la roadmap et la publication à une décision des frères. Pour une tâche planifiée de revue, commencer par une vérification de PR et un résumé. Le démarrage et le relais initiaux sont manuels. Les deux Dots travaillent à partir des informations écrites sur GitHub.

## Recette de validation

Depuis la racine du dépôt, remplacer `godot` par le chemin vers l’exécutable console au besoin.

```powershell
godot --headless --path game --editor --import
godot --headless --path game --quit-after 120
```

Compléter par F5 pour le déplacement et le rendu. Tester une vraie partie sur les deux PC pour les changements réseau. Ajouter une vérification automatique GitHub Actions dès que le lancement local est reproductible et que les frères ont choisi leur mode d’exécution CI. Les builds et caches sont exclus du dépôt.
