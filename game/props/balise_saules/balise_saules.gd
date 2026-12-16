extends Node3D
## Balise de facade lue depuis le pli livre, sans collision ni interaction.
const VENUE := Color("#4b6962")
const PIN := Color("#473628")
const LAITON := Color("#c59b58")
const PAPIER := Color("#ffe2a3")

func _ready() -> void:
	var bois:=matiere(PIN)
	var monture:=matiere(LAITON)
	var cuivre:=matiere(VENUE)
	var feu:=matiere(PAPIER,0.65)
	box("Appui mural",Vector3(.32,.44,.038),Vector3(0,.023,.02),bois)
	box("Bras haut",Vector3(.06,.046,.2),Vector3(0,.24,.1),monture)
	box("Suspente",Vector3(.036,.105,.034),Vector3(0,.178,.197),monture)
	box("Socle",Vector3(.235,.024,.185),Vector3(0,-.153,.192),cuivre)
	box("Couvercle",Vector3(.242,.032,.192),Vector3(0,.128,.192),cuivre)
	box("Papier ciré",Vector3(.175,.242,.125),Vector3(0,-.011,.189),feu)
	for x:float in [-.102,.102]:
		for z:float in [.115,.270]:
			box("Liseré",Vector3(.016,.265,.016),Vector3(x,-.013,z),monture)
	for h:float in [-.11,.1]:
		box("Filet",Vector3(.203,.011,.014),Vector3(0,h,.266),monture)
	# Motif de feuille découpé contre le papier, lisible à la distance de jeu.
	var motif:=matiere(Color("#6d7552"))
	var d:=.276
	for i:int in range(3):
		var y:=float(i)*.041-.056
		var taille:=.074-float(i)*.013
		var v:=box("Feuille",Vector3(taille,.027,.008),Vector3(-.005,y,d),motif)
		v.rotation.z=.69 if i%2==0 else -.69
	box("Nervure",Vector3(.011,.153,.008),Vector3(.003,-.014,d+.002),motif).rotation.z=-.10
	var lumiere:=OmniLight3D.new()
	lumiere.name="Reflet papier"
	lumiere.position=Vector3(0,-.004,.324)
	lumiere.light_color=Color("#efbd7c")
	lumiere.light_energy=.24
	lumiere.omni_range=1.3
	lumiere.shadow_enabled=false
	add_child(lumiere)

func matiere(c:Color,e:=0.0) -> StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.albedo_color=c
	m.roughness=.91
	if e>0.0:
		m.emission_enabled=true
		m.emission=c
		m.emission_energy_multiplier=e
	return m

func box(t:String,s:Vector3,p:Vector3,m:StandardMaterial3D) -> MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.name=t
	var b:=BoxMesh.new()
	b.size=s
	b.material=m
	n.mesh=b
	n.position=p
	add_child(n)
	return n
