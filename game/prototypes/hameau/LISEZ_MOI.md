# Le Hameau des Lanternes

Prototype P1 (#7), séparé de F5 et de la parcelle B1. Compose sur la scène et la palette nocturne de référence, puis étend les berges et les chemins jusqu’au foyer, au bois, au second pont et au verger. Terrain continu d’environ 38 × 27 unités contre 24 × 17 pour le diorama de départ. Le ruisseau bloque hors pont ; les deux traversées n’ont pas de chargement.

ZQSD, WASD ou flèches pour marcher ; E/R et molette pour orienter le cadrage ; F près des ressources, de l’établi, de la porte et de l’appentis. Lancer `res://prototypes/hameau/hameau.tscn` depuis Godot. Le bois et la pierre se trouvent sur le circuit nord-ouest. L’établi est sur le chemin du foyer. Les coûts sont des valeurs d’essai, pas une décision d’équilibrage.

Limites : volumes de référence encore procéduraux, agrandissement sur un point fixe, pas de PNJ, de danger ni de coop. L’intégration du joueur A1 et de la parcelle B1 sera traitée dans les tickets dédiés. Rien n’est remplacé sur main.

## Sauvegarde pilote
Les récoltes, la fabrication, la pose et l’agrandissement déclenchent une sauvegarde automatique. Le stock, les ressources prises, la lanterne et l’appentis reviennent depuis une nouvelle exécution. Le personnage revient au foyer. L’emplacement est user://Hameau_Prototype/foyer_v1.json, isolé du jeu stable. Une copie de secours valide peut restituer l’état de l’action précédente ; si aucune copie n’est valable, les fichiers sont préservés et la sauvegarde automatique désactivée pour la session. Ceci n’est pas encore le contrat de sauvegarde du jeu final.
