# Première hache — étape 3

Ouvrir Projet Lanterne dans Godot 4.8 (F5). Avec F, prendre deux branches et une pierre. Avancer devant l’établi, utiliser F, choisir Fabriquer puis Équiper. Échap ferme le panneau et rend le déplacement. Une prise proche a priorité sur l’établi : prendre l’objet ou s’écarter légèrement. La hache équipée reste visible sur le personnage ; la ranger dans le panneau la masque.

La recette coûte 2 bois + 1 pierre. Le stock est refusé sans débit si un ingrédient manque ; la fabrication n’est pas répétable. Le stock et la hache restent en mémoire, sans sauvegarde. Aucun abattage dans cette étape.

La recette automatique vérifie le cas négatif, le ramassage, l’état de l’établi, l’équipement et le retour des commandes. Elle injecte des événements de clavier et positionne le personnage près des cibles ; elle ne remplace pas un parcours manuel.