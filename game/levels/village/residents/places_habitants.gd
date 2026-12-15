extends RefCounted
## Places aux arrêts ; coordonnées relatives aux noeuds des sentiers.
const OFFSETS := {
	"apothicaire": {"iris": Vector2(0.0000, 0.0000)},
	"auberge": {"berthe": Vector2(-0.6056, -0.3894), "nils": Vector2(0.0000, 0.0000), "sacha": Vector2(-0.6400, 0.3298), "tao": Vector2(0.6858, 0.2194)},
	"auberge_b": {"emile": Vector2(-0.2194, 0.6858)},
	"bibliotheque": {"felix": Vector2(0.1529, 0.7036), "leonie": Vector2(0.6858, 0.2194), "mina": Vector2(0.0000, 0.0000)},
	"boite_aux_lettres": {"tao": Vector2(0.0000, 0.0000)},
	"boulangerie": {"alba": Vector2(0.0000, 0.0000), "oscar": Vector2(0.6858, 0.2194)},
	"couture": {"colette": Vector2(0.0000, 0.0000)},
	"ecole": {"sacha": Vector2(0.0000, 0.0000)},
	"ecole_b": {"zoe": Vector2(0.0000, 0.0000)},
	"ecole_c": {"leonie": Vector2(0.0000, 0.0000)},
	"fleuriste": {"lila": Vector2(0.0000, 0.0000)},
	"horlogerie": {"jules": Vector2(0.0000, 0.0000)},
	"mairie": {"gaspard": Vector2(0.0000, 0.0000)},
	"mairie_b": {"felix": Vector2(0.0000, 0.0000)},
	"marche": {"aicha": Vector2(0.5329, -0.4842), "basile": Vector2(0.0000, 0.0000), "berthe": Vector2(-0.6858, -0.2194), "colette": Vector2(0.1529, 0.7036), "marcel": Vector2(-0.5329, 0.4842), "nils": Vector2(0.6858, 0.2194), "pia": Vector2(1.2067, 0.9242), "rose": Vector2(-0.1529, -0.7036)},
	"menuiserie": {"marcel": Vector2(0.0000, 0.0000)},
	"moulin": {"oscar": Vector2(0.0000, 0.0000)},
	"place": {"alba": Vector2(0.0000, 0.0000), "gaspard": Vector2(-0.5329, 0.4842), "iris": Vector2(-0.1529, -0.7036), "jules": Vector2(0.5829, 1.4038), "lila": Vector2(0.6858, 0.2194), "mina": Vector2(0.1529, 0.7036), "noe": Vector2(1.2067, 0.9242), "robin": Vector2(-0.1970, 1.5072), "sacha": Vector2(0.5329, -0.4842), "tao": Vector2(-0.6858, -0.2194)},
	"place_b": {"louna": Vector2(0.6858, 0.2194), "zoe": Vector2(0.0000, 0.0000)},
	"ponton": {"louna": Vector2(-0.5329, 0.4842), "nils": Vector2(0.0000, 0.0000), "noe": Vector2(0.6858, 0.2194), "robin": Vector2(0.1529, 0.7036)},
	"potager": {"basile": Vector2(0.0000, 0.0000), "emile": Vector2(0.1529, 0.7036), "iris": Vector2(0.6858, 0.2194)},
	"poterie": {"aicha": Vector2(0.0000, 0.0000)},
	"pre": {"rose": Vector2(0.0000, 0.0000)},
	"ruches": {"pia": Vector2(0.0000, 0.0000)},
	"verger": {"felix": Vector2(-0.6858, -0.2194), "lila": Vector2(0.0000, 0.0000), "pia": Vector2(0.1529, 0.7036), "robin": Vector2(-0.5329, 0.4842), "zoe": Vector2(0.6858, 0.2194)},
}

static func offset(stop: String, resident: String) -> Vector2:
	return OFFSETS.get(stop, {}).get(resident, Vector2.ZERO)
