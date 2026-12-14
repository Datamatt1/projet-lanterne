# Récupérer la sauvegarde du foyer
Une seule session doit jouer sur le même profil. Si un autre lancement a enregistré des changements, cette fenêtre arrête de sauvegarder plutôt que d’écraser la partie. Fermez cette fenêtre et relancez le jeu pour reprendre l’état enregistré.

Si le jeu revient à la copie de secours, les dernières actions peuvent manquer. Le prochain enregistrement valide reconstruit le principal sans recopier une version illisible sur le secours. Si les deux copies sont illisibles ou que le format est inconnu, elles sont laissées intactes.

## Après un arrêt brutal
Si le message « Sauvegarde occupée ou interrompue » persiste après fermeture de **toutes** les fenêtres et processus de Projet Lanterne :
1. Fermez aussi le nouvel essai du jeu. Avant de modifier quoi que ce soit, copiez le dossier de sauvegarde en dehors du dossier de partie. En configuration Windows standard il se trouve dans `%APPDATA%\Godot\app_userdata\Projet Lanterne\foyer-production-v1`. Une version de recette utilise le dossier fictif indiqué dans son rapport.
2. Renommez seulement le dossier vide `profil.ecriture-verrou` en `profil.ecriture-verrou.interrompu`. Ce dossier est un verrou d’écriture, pas une sauvegarde. N’ouvrez pas le jeu en parallèle pendant cette opération.
3. Ne renommez pas `profil.json`, `profil.precedent.json` ni les temporaires. Relancez une seule fenêtre. Elle reprendra le dernier fichier validé, ou expliquera pourquoi aucun fichier ne peut être repris.

Un fichier temporaire n’est jamais promu automatiquement. Cette procédure ne répare pas une copie illisible ; elle permet de relancer les écritures seulement si le jeu retrouve un état valide.
