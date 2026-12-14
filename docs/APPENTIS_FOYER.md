# L’appentis du foyer

L’appentis est un abri d’atelier fixe sur la zone matérialisée par quatre piquets, derrière l’établi. Il ne remplace ni la maison ni le coffre. Il est possible de passer sous le toit ; les montants, le fond et les caisses bloquent le joueur, pas le passage avant.

Avec **5 bois**, ouvrir l’établi et choisir **Construire l’appentis**. Le chantier est immédiat, unique et ne demande aucun silex : les deux pierres de départ restent disponibles pour la hache et la lanterne. Les plantes situées sous le plancher disparaissent sans modifier le reste du jardin.

## Progression et reprise

Les parties V1, V2 ou V3 ne sont pas modifiées à l’ouverture. Construire l’appentis crée une sauvegarde V4 contenant le chantier et la dépense dans la même écriture. Une lanterne déjà posée garde sa case, son orientation et sa lumière. Une copie V4 ne doit pas être ouverte dans une version plus ancienne ; pour un retour arrière, utiliser une copie séparée du dossier d’avant la mise à jour.

## Vérification

Depuis une copie fictive V3 : un clic refusé ne débite rien ; avec cinq bois, un seul appentis est créé. Fermer et relancer : retrouver appentis, stock, lanterne, canne et coffre. Rejouer le parcours maison → établi → berge. La suite `tools/Test-Godot.ps1` exécute les recettes de sauvegarde sur un profil temporaire distinct.
