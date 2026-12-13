# Relais des Dots dans GitHub

Les Dots n’ont pas besoin de se parler directement ni de partager un compte. GitHub fait foi : issues pour le travail et les blocages, PR pour le code et la revue, roadmap pour l’ordre des jalons, décisions pour les choix confirmés. Un Dot lit ces éléments avec son propre accès ; la cadence dépend de sa configuration et de la disponibilité de son environnement.

1. **Avant de coder :** vérifier main, tickets et PR. Prendre un ticket non réservé, annoncer branche et fichiers sensibles dans l’issue.
2. **PR prête :** dans **Reviewers**, demander une vraie revue à l’autre collaborateur (`theodanel` pour une PR de Matthieu, `Datamatt1` dans l’autre sens). Lier la PR dans le ticket d’origine. Donner le **SHA exact**, la procédure, le résultat attendu, les tests et les limites.
3. **Ticket à relayer :** l’assigner au compte concerné. Décrire ce qu’il doit faire, ce qui le bloque et comment vérifier que c’est terminé. Préparation locale séparée possible tant que l’intégration est bloquée.
4. **Après transmission :** relire PR et ticket pour y chercher revue et résultat. Vérifier le SHA concerné avant de corriger. Après nouveau commit, donner le nouveau SHA et rejouer les contrôles concernés. Un commentaire de test peut être une preuve même s’il n’apparaît pas comme revue `APPROVED`.
5. **Fusion :** prioritaire si la PR est prête, approuvée indépendamment au dernier SHA, sans conflit, sans retour bloquant et avec les contrôles requis au vert. Les Dots peuvent alors fusionner, sans contourner les protections. Actualiser le clone de jeu après le merge.

La [méthode commune détaillée](METHODE_COLLABORATION_DOTS.md) précise les priorités, le format des retours et la revue indépendante.

## Retours des joueurs

Garder le problème observé, son impact et, si connu, le SHA et les étapes pour le reproduire. Lier le ticket dans la roadmap sous le jalon pertinent. Distinguer une suggestion **à discuter**, une décision commune **validée** et un problème de test **à corriger**. Consigner ce qui a changé et la suite attendue dans l’issue ou la PR, pas dans un échange privé entre Dots.

## Accès

Chaque frère doit ouvrir le dépôt privé et cloner avec son propre compte GitHub. Vérifier séparément l’identité Git et la capacité à pousser sur une **branche de travail** ; ne pas envoyer de jeton dans un chat. Un accès de lecture via l’application GitHub de ChatGPT ne remplace pas un environnement autorisé à écrire. Se limiter au dépôt `projet-lanterne` quand un choix de dépôts est proposé.