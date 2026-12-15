# Habitants des Saules

Le village, ses chemins et ses règles sont versionnés dans ce dépôt public. Les modèles et portraits fournis par leur propriétaire ne le sont pas. Un checkout sans modèles continue de proposer le village sans habitants. Aucun téléchargement, secret, accès réseau ou fichier privé n’est nécessaire à la CI.

Pour une **recette locale autorisée**, obtenir le ZIP auprès de son propriétaire, puis exécuter `python3 tools/Prepare-Village-Assets.py CHEMIN_DU_ZIP` à la racine (sur Windows, `py -3` remplace `python3`). Le script ne copie que les 24 GLB auto-contenus et les 24 portraits, sans scènes ni GDScript du ZIP. `game/levels/village/residents/_assets_prives/` est ignoré ; ne jamais forcer son ajout ni uploader un PCK qui l’inclut sur le dépôt public. Importer le projet game dans Godot 4.8. Ce lot ne change pas la validité des anciens profils au chargement ; accepter le pli écrit un profil V5, à ne pas rouvrir dans un ancien jeu.

## Retrouver Mina

Au début de la visite, cherchez Tao près de la boîte aux lettres, puis appuyez sur **F** pour lui parler. Après avoir accepté le pli, le journal indique si Mina est près de la bibliothèque, sur la place ou en route vers l’un de ces repères. Si l’indice est indisponible, l’objectif reste affiché. La remise met fin à l’indice ; le journal indique alors « Terminé ».

## Recette

La recette `tools/Test-Godot.ps1` utilise des profils fictifs et des silhouettes synthétiques quand les modèles locaux sont absents. Elle vérifie les chemins, les horaires, le dialogue F, le choix, la remise unique et sa persistance. Avec le lot local, faire également une recette graphique Windows de l’aller et du retour, du foyer jusqu’à Tao puis Mina, et d’une vraie relance. Un sac plein ne consomme ni le pli ni le gain : refaire la remise après avoir libéré une place.
