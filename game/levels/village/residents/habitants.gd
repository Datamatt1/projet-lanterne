extends RefCounted
## Pure simulation. La carte fournit son propre graphe de sentiers.
const TABLE := """
alba	Alba	Boulangère	boulangerie	place	boulangerie	Le pain est prêt quand la croûte chante en refroidissant.
basile	Basile	Maraîcher	potager	marche	potager	J’ai gardé les plus belles graines pour le printemps.
lila	Lila	Fleuriste	fleuriste	place	verger	Les fleurs pâles se voient mieux sous les lanternes.
nils	Nils	Pêcheur	ponton	marche	auberge	Si la surface est trop tranquille, cherche du côté des roseaux.
mina	Mina	Bibliothécaire	bibliotheque	bibliotheque	place	J’ai laissé la lampe de lecture allumée.
gaspard	Gaspard	Maire	mairie	place	mairie	Une place devient un village quand les gens s’y arrêtent.
colette	Colette	Couturière	couture	marche	couture	Un bon reprisage est plus solide qu’un tissu neuf.
tao	Tao	Facteur	boite_aux_lettres	place	auberge	Le dernier pli de ma tournée est pour Mina.
iris	Iris	Apothicaire	apothicaire	potager	place	Les feuilles de menthe se plient, elles ne se froissent pas.
marcel	Marcel	Menuisier	menuiserie	marche	menuiserie	Ce banc est fait avec le vieux bois du pont.
sacha	Sacha	Écolier	ecole	place	auberge	J’ai retrouvé mon cahier… sous l’autre cahier.
zoe	Zoé	Écolière	ecole_b	verger	place_b	Regarde : on peut voir le pont entre ces deux arbres.
berthe	Berthe	Aubergiste	auberge	marche	auberge	Le banc près du feu est libre, si tu veux souffler.
noe	Noé	Musicien	place	ponton	place	Le courant me donne toujours le tempo.
rose	Rose	Bergère	pre	marche	pre	Si tu vois une clochette dépasser, ce n’est pas un caillou.
jules	Jules	Horloger	horlogerie	place	horlogerie	Ma montre ne retarde pas : c’est la cloche qui se presse.
aicha	Aïcha	Céramiste	poterie	marche	poterie	Les tasses un peu de travers tiennent mieux dans la main.
oscar	Oscar	Meunier	moulin	boulangerie	moulin	Le moulin s’entend presque jusqu’à la berge.
leonie	Léonie	Institutrice	ecole_c	bibliotheque	ecole_c	On apprend beaucoup en demandant à quelqu’un de montrer son métier.
emile	Émile	Cuisinier	auberge_b	potager	auberge_b	Est-ce qu’une soupe peut être trop chaude pour la saison ?
pia	Pia	Apicultrice	ruches	marche	verger	Près des ruches, marche doucement et écoute avant de parler.
robin	Robin	Garde-forestier	verger	ponton	place	Un nouveau sentier se reconnaît aux traces qui s’y croisent.
louna	Louna	Peintre	place_b	ponton	place_b	La lumière du soir change plus vite que ma peinture.
felix	Félix	Cartographe	mairie_b	verger	bibliotheque	Sur ma carte, les chemins les plus courts sont rarement les meilleurs.
"""
const STOPS := [0, 360, 720, 1080]
const TRAVEL := 80.0

func roster() -> Dictionary:
	var records := {}
	var index := 0
	for line in TABLE.strip_edges().split("\n"):
		var cells := line.split("\t")
		records[cells[0]] = {"name": cells[1], "job": cells[2], "stops": [cells[3], cells[4], cells[5]], "line": cells[6], "offset": (index * 19) % 70, "model_index": index + 1}
		index += 1
	return records

func whereabouts(record: Dictionary, minute: float) -> Dictionary:
	# La journée commence à 6 h. Décaler les départs pour éviter une foule synchronisée.
	var t := fposmod(minute - 360.0 - float(record.offset), 1440.0)
	var leg := mini(int(t / 360.0), 3)
	var sequence: Array = record.stops.duplicate()
	sequence.append(record.stops[2])
	var before: String = sequence[posmod(leg - 1, 4)]
	var after: String = sequence[leg]
	var progress := clampf((t - STOPS[leg]) / TRAVEL, 0.0, 1.0)
	return {"from": before, "to": after, "travel": progress if before != after else 1.0}

func at_path(points: PackedVector3Array, progress: float) -> Vector3:
	# Interpolation le long du chemin et non en ligne droite à travers une maison.
	if points.is_empty():
		return Vector3.ZERO
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i - 1].distance_to(points[i])
	var remaining := length * clampf(progress, 0.0, 1.0)
	for i in range(1, points.size()):
		var distance := points[i - 1].distance_to(points[i])
		if distance > 0.0 and remaining <= distance:
			return points[i - 1].lerp(points[i], remaining / distance)
		remaining -= distance
	return points[-1]

func speak(id: String, record: Dictionary, phase: String) -> Dictionary:
	match id:
		"tao":
			match phase:
				"a_proposer":
					return {"text": "Tu passes à la bibliothèque ? Mina attend une lettre. Tu peux la lui apporter ?", "action": "accepter_pli"}
				"confie":
					return {"text": "Mina est souvent à la bibliothèque. Merci de faire le détour.", "action": ""}
				"livre":
					return {"text": "Tu as terminé la quête ! Merci. Ça me laisse le temps d’aller écouter Noé.", "action": ""}
		"mina":
			if phase == "confie":
				return {"text": "La lettre de Tao ? Attends, je marque ma page.", "action": "remettre_pli"}
			if phase == "livre":
				return {"text": "Merci pour la lettre ! De retour au foyer, regarde près de ta porte. Une petite balise t’y attend.", "action": ""}
	return {"text": record.line, "action": ""}

