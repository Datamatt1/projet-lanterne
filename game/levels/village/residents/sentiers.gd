extends RefCounted
## Intersection nodes follow the existing village's roads, including its two bridges.
const POINTS := {
	"place": Vector2(0, 3.8), "place_b": Vector2(-.65, 1.8), "marche": Vector2(-4.3, 3.9), "boulangerie": Vector2(-7, 1.55),
	"fleuriste": Vector2(7.5, 1.9), "boite_aux_lettres": Vector2(3.9, 3.55),
	"centre": Vector2(2, 4), "allee": Vector2(3.15, -3.1), "allee_sud": Vector2(3.15, 3.65), "allee_nord": Vector2(3.15, -8), "nord": Vector2(2.1, -8),
	"mairie": Vector2(-.8, -13.1), "mairie_b": Vector2(.42, -12.1), "ecole": Vector2(-7.3, -9.8), "ecole_b": Vector2(-7.0, -8.7), "ecole_c": Vector2(-8.2, -8.65),
	"bibliotheque": Vector2(7, -13.1), "biblio_route": Vector2(7, -8),
	"ouest": Vector2(-16, 4), "ouest_nord": Vector2(-16, -8), "ouest_sud": Vector2(-16, 8.5),
	"couture": Vector2(-18.5, 4.1), "horlogerie": Vector2(-17.7, 9.5), "apothicaire": Vector2(-12.2, 6.6),
	"poterie": Vector2(-18.2, -8), "menuiserie": Vector2(-12, -8), "ecole_route": Vector2(-7.3, -8),
	"est_centre": Vector2(10, 4), "est_nord": Vector2(10, -8), "est_sud": Vector2(10, 10),
	"pont_nord_o": Vector2(13.6, -8), "pont_nord_e": Vector2(19.65, -8), "moulin_route": Vector2(22, -8),
	"pont_sud_o": Vector2(13.6, 10), "pont_sud_e": Vector2(19.65, 10), "jardins_route": Vector2(22, 10),
	"potager": Vector2(22.5, 3.5), "pre": Vector2(30, 10), "verger": Vector2(27.5, 10),
	"moulin": Vector2(25, -9.2), "ruches": Vector2(25.3, 11),
	"auberge": Vector2(8.55, 14), "auberge_b": Vector2(7.5, 13.45), "ponton": Vector2(13.1, 10.1),
}
const LINKS := [
	["boulangerie","marche"], ["marche","place"], ["place","place_b"], ["place","centre"], ["centre","boite_aux_lettres"],
	["est_centre","fleuriste"],
	["centre","allee_sud"], ["allee_sud","allee"], ["allee","allee_nord"], ["allee_nord","nord"], ["nord","mairie"], ["mairie","mairie_b"],
	["marche","ouest"], ["ouest","couture"], ["ouest","ouest_sud"], ["ouest_sud","horlogerie"],
	["ouest_sud","apothicaire"], ["ouest","ouest_nord"], ["ouest_nord","poterie"], ["ouest_nord","menuiserie"],
	["menuiserie","ecole_route"], ["ecole_route","ecole"], ["ecole_route","ecole_b"], ["ecole_route","ecole_c"], ["ecole_route","nord"], ["nord","biblio_route"],
	["biblio_route","bibliotheque"], ["biblio_route","est_nord"], ["est_nord","est_centre"],
	["est_nord","pont_nord_o"], ["pont_nord_o","pont_nord_e"], ["pont_nord_e","moulin_route"],
	["moulin_route","moulin"], ["moulin_route","potager"], ["potager","jardins_route"],
	["est_centre","est_sud"], ["est_sud","auberge"], ["auberge","auberge_b"], ["est_sud","ponton"], ["ponton","pont_sud_o"],
	["pont_sud_o","pont_sud_e"], ["pont_sud_e","jardins_route"], ["jardins_route","ruches"],
	["ruches","verger"], ["verger","pre"],
]
var graph := AStar3D.new()
var ids := {}
var names := {}
var village: Node3D

func _init(world: Node3D) -> void:
	village = world
	for label: String in POINTS:
		var id := ids.size() + 1
		ids[label]=id
		names[id]=label
		var point: Vector2 = POINTS[label]
		graph.add_point(id, Vector3(point.x, 0, point.y))
	for pair: Array in LINKS:
		graph.connect_points(ids[pair[0]], ids[pair[1]])

func spot(label: String) -> Vector3:
	return village.to_global(graph.get_point_position(ids[label]))

func itinerary(start: String, finish: String) -> PackedVector3Array:
	var result := PackedVector3Array()
	for id: int in graph.get_id_path(ids[start],ids[finish]):
		result.append(spot(names[id]))
	return result
