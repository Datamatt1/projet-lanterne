# Consignes pour les agents

- Lire README.md, docs/VISION.md, docs/ROADMAP.md et docs/TRAVAIL_A_DEUX.md. Utiliser l’issue assignée comme périmètre et confirmer ses dépendances.
- Mettre à jour la référence distante, annoncer la prise du ticket et créer une branche courte depuis `origin/main`. Une branche et une PR par ticket. Utiliser un clone par PC ou un worktree par mission simultanée.
- Préserver la promenade nocturne jouable pendant la transition vers des scènes éditables. Une refonte du diorama, des contrôles ou du modèle de sauvegarde passe par un ticket et une revue distincts.
- Godot 4.8 standard, GDScript et Compatibility au départ. Conserver les fichiers `.uid`. Garder les scènes propres à une zone indépendantes. Se coordonner avant de toucher `project.godot`, la scène principale, un format de sauvegarde ou un contrat partagé.
- Utiliser les actions Input Map pour le nouveau code. Le diorama historique conserve ses touches jusqu’au ticket de migration. Contrôler ZQSD avant de livrer des changements de déplacement.
- Avant une PR, lancer l’import et le démarrage Godot, puis tester le parcours du ticket. Mentionner le SHA testé, l’environnement et les tests non effectués. Joindre une capture pour une modification visuelle.
- Pousser uniquement la branche de travail. Utiliser `Closes #N` pour une PR qui termine l’issue et `Refs #N` autrement. Demander une revue à l’autre collaborateur. Une personne fusionne après revue.
- Ne pas committer cache, builds, données personnelles, jetons ou ressources sans conditions d’utilisation identifiées. Signaler les conflits de scènes et les changements qui imposent une décision de design sur l’issue.
