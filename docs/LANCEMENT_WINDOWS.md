# Lancer et vérifier La Veillée de Papier sur Windows

Ce guide concerne le prototype de référence de **Projet Lanterne**. Il ne faut ni build exporté, ni modèle d’export, ni version .NET de Godot pour le lancer depuis les sources.

## Premier lancement

1. Cloner le dépôt privé et relever le commit à tester : `git rev-parse HEAD`.
2. Dans le gestionnaire de projets **Godot 4.8 standard**, choisir **Importer**, puis le fichier `game/project.godot` du clone. Le projet s’affiche comme **Projet Lanterne**.
3. Attendre la fin de l’import, puis appuyer sur **F5**. Le personnage doit apparaître près de l’entrée de la maquette de nuit. Les halos ambrés et le ruisseau bleu doivent être visibles. L’import crée `game/.godot/` localement ; ne pas le committer.

Alternative depuis la racine du clone, si l’exécutable Godot 4.8 est disponible sous le nom `godot` :

```powershell
godot --version
godot --headless --path game --import
godot --path game
```

Sous Windows, on peut remplacer `godot` dans ces commandes par `& $Godot`, après avoir donné à `$Godot` le chemin complet de l’exécutable **4.8 standard** (version console pour lire les journaux).

## Parcours court

| Action | Résultat attendu |
|---|---|
| Marcher avec ZQSD, WASD ou les flèches | Le personnage avance dans les directions de l’écran. |
| Aller jusqu’à la place et tenter de marcher dans une façade | La façade bloque le personnage. |
| Approcher la rive à côté du pont, puis passer par le tablier | Le ruisseau bloque hors pont ; le pont mène à l’autre rive. |
| Appuyer sur E ou R | La caméra orthographique pivote par crans de 45°. |
| Observer une fenêtre et le chemin | Les fenêtres et lanternes sont éclairées ; les lucioles bougent. |

La molette permet de zoomer, Tab masque le cartouche et Échap ferme le jeu. Les lanternes sont déjà allumées : il n’y a pas d’énigme pour passer le pont.

## Résultat A0 et reprise sur le second PC

Sur le PC de Matthieu, le commit de base `bb2f464` a été cloné sans cache et testé sous **Windows 11 x64**, Godot `4.8.stable.official.6b1d9928d`, rendu **Compatibility**. Import et lancement normal réussis. Une recette en fenêtre graphique a ensuite vérifié 12 points, dont les collisions, le pont, le pivot et le rendu nocturne. Les touches de la recette sont injectées dans Godot ; le clavier physique et la molette restent à essayer pendant B0. Aucun changement de jeu n’est inclus dans la PR A0.

Pour [B0](https://github.com/Datamatt1/projet-lanterne/issues/2), récupérer la branche de la PR liée dans [A0](https://github.com/Datamatt1/projet-lanterne/issues/1), depuis un clone dédié à la revue. Relever le SHA réellement lancé. Commenter la PR avec **version Godot, SHA, résultats ou écarts, et verdict**, puis lier ce commentaire dans B0. La revue commence avant la fusion de la PR.
