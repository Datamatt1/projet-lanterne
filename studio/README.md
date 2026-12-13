# Studio Control

Le dashboard lit main:studio/manifest.json et les issues, jalons, commits, revues, releases et Actions. Actualisation toutes les 60 secondes côté navigateur.

## Publication par les deux Dots

- Réserver les issues et renseigner les jalons existants selon la roadmap officielle. Ne pas inventer de pourcentage global.
- À chaque livraison visible, ajouter une entrée devlog { "title": "...", "summary": "..." } en français, avec référence issue, SHA testé et limites. Entrées récentes en premier.
- Pour une capture réelle validée, ajouter gallery { "title": "...", "description": "...", "url": "https://..." }. Indiquer version, SHA et contexte. Ne pas publier de capture privée sur un hébergement public. Les URLs doivent être accessibles au navigateur des deux propriétaires; les URLs GitHub privées ne sont pas automatiquement utilisables comme images. En attendant un proxy authentifié, joindre les captures à la PR et laisser gallery vide si nécessaire.
- Pour le lore approuvé, codex contient { "title": "...", "description": "..." }.
- webGame reste vide jusqu'à un export Godot Web testé, hébergé avec accès approprié aux deux propriétaires. Les releases GitHub peuvent contenir des builds téléchargeables. Ne pas committer les builds.
- Conserver les entrées de l'autre Dot; coordonner les modifications du manifeste et résoudre les conflits avant revue. Valider le JSON avec python -m json.tool studio/manifest.json.
- Aucun jeton, secret ou donnée personnelle dans le manifeste. Ne pas annoncer un test non effectué. Les changements suivent la revue croisée habituelle.

## Travail restant

Mettre en place un export Godot CI reproductible, un hébergement privé des captures et du jeu, puis vérifier les accès depuis les deux comptes. Les identifiants GitHub des Dots sont configurés côté Vercel, pas dans ce fichier.
