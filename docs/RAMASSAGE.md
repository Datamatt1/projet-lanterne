# Étape 2 : ressources au sol

Depuis le démarrage normal, approchez-vous d'une branche ou d'un silex. Quand l'invite **F** apparaît, appuyez une fois : l'objet disparaît, le stock augmente d'une unité et une confirmation s'affiche. L'appui hors de portée ne fait rien ; un objet ramassé ne peut pas donner une seconde unité. La nouvelle partie démarre à zéro.

Le stock est en mémoire pour cette étape. Il n'y a pas de sauvegarde, de fabrication ni d'inventaire général. Le fichier `game/levels/home/forage.tscn` possède cinq cibles distinctes ; conservez chaque `pickup_id` si vous modifiez sa position ou son modèle. Le rayon est défini dans `forage_session.gd` ; si les zones de deux objets se recouvrent, l'objet disponible le plus proche est ciblé.

Recette manuelle : faire F hors de portée, prendre les deux branches près de l'arrivée et de la maison, puis prendre le silex près de l'établi. Vérifier **2 bois, 1 pierre**, réessayer au même endroit et constater qu'il reste une branche et un silex. Ouvrir une nouvelle partie et vérifier le retour à zéro.

`tools/Test-Godot.ps1` joue les recettes de déplacement et de ramassage. Celle du ramassage place le joueur aux repères voulus et envoie un événement Godot de touche F ; elle ne teste pas le clavier physique.
