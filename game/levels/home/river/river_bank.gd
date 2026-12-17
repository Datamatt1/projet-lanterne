extends Node3D
## Separate playable scene; deterministic paper-cut bank, no inventory of its own.
const PAPER := preload("res://levels/home/river/art/papier_rive.gdshader")
const CURRENT := preload("res://levels/home/river/art/berge_eau.gdshader")
const GRAIN := preload("res://props/atelier/wood_fibre.gdshader")
const Leaves := preload("res://levels/home/river/art/saule_papier.gd")
const WIDTH := 2.2
const WATER_Y := -0.09
const WATER_EDGE := WIDTH + 0.05
const SHORE := 0.82
const Z_MIN := -10.0
const Z_MAX := 10.0
const BRIDGE_Z := 1.65
const BRIDGE_HALF := 1.0
const VILLAGE_ENTRY := Vector3(8.35, 0.04, 1.64)

@onready var arrival: Marker3D = $Arrival
@onready var return_marker: Marker3D = $Return
@onready var bridge: Marker3D = $Bridge
@onready var fishing_view: Marker3D = $FishingView
@onready var willow_detour: Marker3D = $WillowDetour

var rng := RandomNumberGenerator.new()
var willow_inks: Array[Color] = [Color("#739360"), Color("#47684d"), Color("#94a26b"), Color("#527b54"), Color("#355e4e")]
var foliage_mat: StandardMaterial3D

func _ready() -> void:
	rng.seed = 91067
	foliage_mat = matte("#ffffff")
	foliage_mat.vertex_color_use_as_albedo = true
	foliage_mat.vertex_color_is_srgb = true
	var field := pigment("#587b4b", true)
	var bluff := pigment("#526d45", true)
	var silt := pigment("#ac9c73")
	var dark_silt := pigment("#757f63")
	var path := pigment("#a48a60")
	var timber := timber_ink("#62483d",true)
	var wood_light := timber_ink("#b68a62",false)
	var under := matte("#2b3333")
	var metal := matte("#596c70")
	var chalk := matte("#e5c193")
	var leaves := matte("#427353")
	var tips := matte("#6b9258")
	var deep_leaves := matte("#234d49")
	var reed := matte("#9b9e57")
	var glow := matte("#ffbf63", 1.55)
	var water := ShaderMaterial.new()
	water.shader = CURRENT
	surfaces(field, bluff, silt, dark_silt, water)
	# Préserver la séquence de l’ancien décor pour conserver exactement les gabarits des saules.
	for i in range(152):
		rng.randf_range(-24.4, 24.4)
		rng.randf_range(-2.01, 2.01)
		rng.randf_range(0, .003)
		rng.randf_range(.014, .057)
		rng.randf_range(.12, .77)
	for chain: Array in [
		[Vector2(-9.0, 3.05), Vector2(-6.6, 3.03), Vector2(-4.3, 2.42), Vector2(-2.9, 1.65)],
		[Vector2(4.76, 1.71), Vector2(5.30, 0.68), Vector2(5.34, -0.38), Vector2(4.5, -2.35)],
		[Vector2(3.2, 1.65), Vector2(4.8, 1.71), Vector2(6.2, 1.79), Vector2(7.5, 1.71), Vector2(VILLAGE_ENTRY.x, VILLAGE_ENTRY.z), Vector2(10.65, 1.64)],
	]:
		trail(chain, path, chalk)
	build_bridge(timber, wood_light, under, metal, glow)
	for point: Vector3 in [Vector3(8.15, 0, 5.85), Vector3(-6.5, 0, -3.4), Vector3(7.5, 0, -5.35), Vector3(-7.5, 0, 6.7), Vector3(9.9, 0, -0.75)]:
		willow(point, rng.randf_range(0.69, 0.98) if point.x != 8.15 else 1.20, timber, deep_leaves, leaves, tips)
	var reed_bed := Leaves.new()
	for i in range(92):
		var z := rng.randf_range(-9.6, 9.6)
		var side := -1.0 if i % 2 == 0 else 1.0
		if absf(z - BRIDGE_Z) < 1.4:
			continue
		var x := spine(z) + side * rng.randf_range(WIDTH - 0.03, WIDTH + 0.68)
		var tuft := Vector3(x, -0.08, z)
		for j in range(4):
			var q := tuft + Vector3(rng.randf_range(-0.15, 0.15), 0.0, rng.randf_range(-0.14, 0.14))
			var h := rng.randf_range(0.20, 0.52)
			var point := q + Vector3(rng.randf_range(-.19,.19), h, rng.randf_range(-.22,.22))
			reed_bed.leaf(q, point, .021 if j else .038, reed.albedo_color if j % 3 == 0 else tips.albedo_color, float(j))
			if i % 4 == 0 and j == 0:
				bough(q + Vector3.UP*h*.71, point + Vector3.UP*.1, .014, timber)
				bough(point + Vector3.UP*.10, point + Vector3.UP*.19, .035, matte("#8d5139"))
	var reeds_mesh := draw(reed_bed.mesh(),foliage_mat,Vector3.ZERO)
	reeds_mesh.name = "RoselierePlis"
	for i in range(46):
		var z := rng.randf_range(-8.9, 8.9)
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := spine(z) + side * rng.randf_range(3.15, 10.0)
		if absf(z - BRIDGE_Z) < 2.25:
			continue
		var size := rng.randf_range(0.075, 0.31)
		canopy(Vector3(x, size * 0.26, z), Vector3(size, size * 0.45, size * 0.78), dark_silt if i % 3 else silt)
	for z in [-5.6, -3.8]:
		canopy(Vector3(4.7, 0.32, z), Vector3(0.77, 0.61, 0.62), dark_silt)
		collider(Vector3(4.7, 0.48, z), Vector3(0.92, 0.95, 0.76))
	# Appontement de pêche : les surfaces et le cadre restent purement décoratifs.
	var pegs := matte("#796c56")
	for i in range(6):
		var z := -2.825 + float(i)*.143
		var board := block(Vector3(3.90 + .014*sin(i*1.8),.017,z),Vector3(1.48,.038,.129),wood_light if i%3 else timber)
		board.rotation.y = .008*cos(i*1.2)
		for x: float in [3.28,4.52]:
			draw(knob(.018,.012),pegs,Vector3(x,.043,z))
	for z: float in [-2.84,-2.05]:
		var foot := Vector3(3.22,-.17,z)
		bough(foot,foot+Vector3.UP*.43,.080,timber)
		bough(foot+Vector3.UP*.30,foot+Vector3.UP*.34,.090,matte("#a6845a"))
	var marker := Vector3(5.14,0.0,-2.93)
	canopy(marker+Vector3.UP*.08,Vector3(.32,.23,.26),dark_silt)
	canopy(marker+Vector3(.20,.045,.02),Vector3(.20,.17,.16),silt)
	signpost(Vector3(-7.80, 0.0, 2.32), "Parcelle", timber, wood_light, chalk)
	signpost(Vector3(4.97, 0.0, -1.88), "Pointe des Roseaux", timber, wood_light, chalk)
	lamp(Vector3(4.10, 0.0, -1.74), timber, metal, glow)
	lamp(Vector3(-6.1, 0.0, 2.43), timber, metal, glow)
	dress_margins(deep_leaves, leaves, tips, dark_silt, silt)
	botanical_details()
	
func botanical_details() -> void:
	var local := RandomNumberGenerator.new()
	local.seed = 16877
	var meadow := Leaves.new()
	for seed_point: Vector2 in [
		Vector2(-5.4,1.77),Vector2(-6.5,4.52),Vector2(-4.4,3.54),Vector2(-7.3,-1.7),
		Vector2(-7.0,6.07),Vector2(7.7,5.61),Vector2(8.7,5.25),Vector2(7.1,2.50),
		Vector2(6.65,0.53),Vector2(5.2,-3.39),Vector2(5.55,-4.75),Vector2(6.02,-2.16),
		Vector2(3.43,-3.45),Vector2(-3.92,-.64),Vector2(-4.54,-3.45),Vector2(6.11,-.94)]:
		for i in range(22):
			var t := local.randf_range(0,TAU)
			var radial := Vector3(cos(t),0,sin(t))
			var origin := Vector3(seed_point.x,.018,seed_point.y)+radial*local.randf_range(.04,.57)
			var tip := origin + Vector3.UP*local.randf_range(.07,.31)+radial*local.randf_range(.1,.32)
			var ink := willow_inks[i%willow_inks.size()]
			meadow.leaf(origin,tip,local.randf_range(.013,.036),ink,t)
			if i % 6 == 0:
				for k in range(5):
					var phase := float(k)*TAU/5.0
					meadow.leaf(tip,tip+Vector3(cos(phase)*.063,.008,sin(phase)*.063),.022,Color("#d4ac8e"))
	draw(meadow.mesh(),foliage_mat,Vector3.ZERO).name = "MassifsDeRive"
	var pads := Leaves.new()
	for i in range(19):
		var z := local.randf_range(-8.9,8.9)
		if absf(z-BRIDGE_Z)<1.9 or absf(z-fishing_view.position.z)<1.05:
			continue
		var point := water_point(z, .10 if i%2==0 else .90) + Vector3.UP*.008
		for j in range(3):
			var center := point + Vector3(local.randf_range(-.19,.19), .001*j, local.randf_range(-.28,.28))
			var radius := local.randf_range(.055,.185)
			var spin := local.randf_range(0,TAU)
			var ink := Color("#6a8960").lightened(j*.068)
			for k in range(10):
				var t := spin+k*.54
				var a := center+Vector3(cos(t),0,sin(t))*radius
				var b := center+Vector3(cos(t+.54),0,sin(t+.54))*radius
				pads.face(center+Vector3.UP*.009,a,b,ink if k%2 else ink.darkened(.16))
	draw(pads.mesh(),foliage_mat,Vector3.ZERO).name = "NenupharsDuCourant"

func dress_margins(low: Material, grass: Material, tips: Material, slate: Material, moss: Material) -> void:
	var marsh_blossom := matte_u8(Color(0.70, 0.49, 0.60, 1.0))
	var ground_cover := Leaves.new()
	for i in range(84):
		var z := rng.randf_range(-18.2, 18.2)
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(5.9, 17.8)
		if (x > 0.0 and absf(z) < 6.05) or (x < 0.0 and z > 1.4 and z < 4.4):
			continue
		var h := rng.randf_range(0.12, 0.23)
		var p := Vector3(x, h * 0.30, z)
		for j in range(13):
			var theta := float(j)*2.399 + rng.randf_range(-.37,.37)
			var radial := Vector3(cos(theta),0,sin(theta))
			var root := p + radial*rng.randf_range(.04,.31)
			var tall := rng.randf_range(.07,.31)
			ground_cover.leaf(root, root + radial * .19 + Vector3.UP*tall,.038, grass.albedo_color.lightened(.14 + j*.017),theta)
			if i % 4 == 0 and j % 3 == 0:
				var peduncle := root + Vector3.UP * (tall+.035)
				for k in range(5):
					var ph := float(k)*TAU/5.0
					ground_cover.leaf(peduncle, peduncle + Vector3(cos(ph)*.08,.014,sin(ph)*.08),.025,marsh_blossom.albedo_color)
	draw(ground_cover.mesh(),foliage_mat,Vector3.ZERO).name = "PrairieMarges"
	for side: float in [-1.0, 1.0]:
		for i in range(21):
			var z := lerpf(-20.0, 20.0, float(i) / 20) + rng.randf_range(-0.22, 0.22)
			var near := spine(z) + side * rng.randf_range(2.64, 2.91)
			if absf(z - BRIDGE_Z) < 1.42:
				continue
			var h := rng.randf_range(0.14, 0.29)
			canopy(Vector3(near, h * 0.15, z), Vector3(h * 2.3, h * 0.7, h * 1.56), slate)
			canopy(Vector3(near - side * 0.10, h * 0.24, z - 0.17), Vector3(h * 1.4, h * 0.58, h * 1.13), tips)

func matte_u8(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.96
	return m

func spine(z: float) -> float:
	return 0.48 * sin(z * 0.55) - 0.42 * cos(z * 0.26 + 0.5)

## Stable local position on the same curved strip used to draw the water.
func water_point(z: float, across: float) -> Vector3:
	return bank_point(-WATER_EDGE, WATER_EDGE, WATER_Y, WATER_Y, true, true, clampf(across, 0.0, 1.0), z)

func matte(hex: String, emitted: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if emitted > 0.0:
		m.emission_enabled = true
		m.emission = Color(hex)
		m.emission_energy_multiplier = emitted
	return m

func pigment(color: String, prairie: bool = false) -> ShaderMaterial:
	var p := ShaderMaterial.new()
	p.shader = PAPER
	p.set_shader_parameter("pigment",Color(color))
	p.set_shader_parameter("prairie",prairie)
	return p

func timber_ink(color: String, vertical: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = GRAIN
	m.set_shader_parameter("timber",Color(color))
	m.set_shader_parameter("vertical",vertical)
	m.set_shader_parameter("cut_marks",.76)
	return m

func surfaces(land: Material, fringe: Material, sand: Material, damp: Material, water: Material) -> void:
	sheet(-34.0, -WIDTH - SHORE, 0.0, 0.0, land, false, true)
	sheet(WIDTH + SHORE, 34.0, 0.0, 0.0, fringe, true, false)
	sheet(-WIDTH - SHORE, -WIDTH + 0.13, 0.0, -0.14, sand, true, true)
	sheet(WIDTH - 0.13, WIDTH + SHORE, -0.14, 0.0, damp, true, true)
	sheet(-WATER_EDGE, WATER_EDGE, WATER_Y, WATER_Y, water, true, true)
	collider(Vector3(0, -0.17, 0), Vector3(24.4, 0.34, 20.3))
	collider(Vector3(-11.8, 0.7, 0), Vector3(0.28, 1.4, 20))
	collider(Vector3(11.8, 0.7, 0), Vector3(0.28, 1.4, 20))
	for z: float in [Z_MIN, Z_MAX]:
		collider(Vector3(0, 0.7, z), Vector3(23.6, 1.4, 0.22))
	for side: float in [-1.0, 1.0]:
		for range_span: Vector2 in [Vector2(Z_MIN, BRIDGE_Z - BRIDGE_HALF), Vector2(BRIDGE_Z + BRIDGE_HALF, Z_MAX)]:
			var segments := ceili((range_span.y - range_span.x) / 0.48)
			for i in range(segments):
				var z0 := lerpf(range_span.x, range_span.y, float(i) / segments)
				var z1 := lerpf(range_span.x, range_span.y, float(i + 1) / segments)
				var a := Vector3(spine(z0) + side * (WIDTH + 0.24), 0.58, z0)
				var b := Vector3(spine(z1) + side * (WIDTH + 0.24), 0.58, z1)
				var f := collider((a + b) * 0.5, Vector3(0.23, 1.32, a.distance_to(b) + 0.08))
				f.rotation.y = atan2(b.x - a.x, b.z - a.z)

func sheet(x0: float, x1: float, y0: float, y1: float, mat: Material, curve_l: bool, curve_r: bool) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var columns := 24 if x1 - x0 > 8.0 else 7
	for i in range(128):
		var z0 := lerpf(-34.0, 34.0, float(i) / 128.0)
		var z1 := lerpf(-34.0, 34.0, float(i + 1) / 128.0)
		for j in range(columns):
			var u0 := float(j) / columns
			var u1 := float(j + 1) / columns
			var a := bank_point(x0, x1, y0, y1, curve_l, curve_r, u0, z0)
			var b := bank_point(x0, x1, y0, y1, curve_l, curve_r, u1, z0)
			var c := bank_point(x0, x1, y0, y1, curve_l, curve_r, u1, z1)
			var d := bank_point(x0, x1, y0, y1, curve_l, curve_r, u0, z1)
			for p: Vector3 in [a, b, c, a, c, d]:
				var grain := 0.89 + 0.055 * sin(p.x*1.3 + p.z*0.52) + 0.047 * cos(p.z*0.82 + p.x*0.6)
				if y0 < -0.04 and y1 < -0.04:
					grain = lerpf(0.65, 1.07, smoothstep(0.1, WIDTH + 0.08, absf(p.x - spine(p.z))))
					grain += 0.037 * cos(p.z*0.69 + p.x*1.9)
				tool.set_color(Color(grain, minf(grain * 1.03, 1.0), minf(grain * 1.06, 1.0)))
				tool.set_normal(Vector3.UP)
				tool.add_vertex(p)
	var art := draw(tool.commit(), mat, Vector3.ZERO)
	if mat is ShaderMaterial and mat.shader == CURRENT:
		art.name = "EauCourante"
		art.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func bank_point(x0: float, x1: float, y0: float, y1: float, curve_l: bool, curve_r: bool, u: float, z: float) -> Vector3:
	var curve := spine(z)
	var bleed := 0.037 * sin(z * 4.71) + 0.032 * cos(z * 6.6)
	var a := x0 + (curve + bleed if curve_l else 0.0)
	var b := x1 + (curve + bleed if curve_r else 0.0)
	return Vector3(lerpf(a,b,u), lerpf(y0,y1,u),z)

func build_bridge(dark: Material, oak: Material, shade: Material, metal: Material, glow: Material) -> void:
	var ferrure := knob(.026,.012)
	for i in range(19):
		var x := -2.92 + i * 0.327
		var z := BRIDGE_Z + rng.randf_range(-0.018, 0.018)
		var deck := block(Vector3(x, 0.007, z), Vector3(0.306, 0.058, 1.48), oak if i % 5 != 0 else dark)
		deck.rotation.y = rng.randf_range(-0.017, 0.017)
		for side: float in [-1.0, 1.0]:
			draw(ferrure,metal,Vector3(x,.042,z+side*.61))
	for side: float in [-1.0, 1.0]:
		var z := BRIDGE_Z + side * 0.89
		block(Vector3(0, -0.07, z), Vector3(6.06, 0.19, 0.20), shade)
		block(Vector3(0, 0.65, z), Vector3(6.02, 0.09, 0.10), oak)
		block(Vector3(0, 0.34, z), Vector3(6.02, 0.065, 0.08), dark)
		collider(Vector3(0, 0.45, z), Vector3(6.0, 1.1, 0.12))
		for x: float in [-2.84, -1.42, 0, 1.42, 2.84]:
			block(Vector3(x, 0.32, z), Vector3(0.13, 0.73, 0.13), dark)
			draw(knob(.109,.063),metal,Vector3(x,.72,z))
			if not is_zero_approx(x):
				var root:= Vector3(x-signf(x)*.24,-.12,z)
				bough(root,Vector3(x,.36,z),.045,dark)
	lamp(Vector3(-3.17, 0, BRIDGE_Z - 0.94), dark, metal, glow)
	lamp(Vector3(3.17, 0, BRIDGE_Z + 0.94), dark, metal, glow)

func village_gateway() -> void:
	var beams := timber_ink("#62483d", true)
	var caps := timber_ink("#af825c", false)
	var iron := matte("#596c70")
	var amber := matte("#ffbf63", 1.55)
	# Le seuil cadre le chemin sans le bloquer, et le texte reste sur le côté.
	for z: float in [0.87, 2.43]:
		var pier := Vector3(8.95, 0.0, z)
		block(pier + Vector3.UP * .66, Vector3(.16, 1.32, .16), beams)
		block(pier + Vector3.UP * 1.31, Vector3(.23, .10, .23), caps)
		block(pier + Vector3.UP * .10, Vector3(.23, .20, .23), iron)
	block(Vector3(8.95, 1.45, 1.65), Vector3(.19, .16, 1.76), caps)
	lamp(Vector3(8.55, 0.0, 2.63), beams, iron, amber)
	signpost(Vector3(7.58, 0.0, .85), "Village →", beams, matte("#b68a62"), matte("#fff0bf"), .0068)
	for j in range(5):
		block(Vector3(8.56 + float(j) * .112, .020, 1.65),
			Vector3(.095, .025, 1.02), caps if j % 2 == 0 else beams)

func trail(points: Array, mat: Material, fleck: Material) -> void:
	var samples: Array[Vector3] = []
	for i in range(points.size()-1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i+1]
		var before: Vector2 = points[maxi(i-1,0)]
		var after: Vector2 = points[mini(i+2,points.size()-1)]
		var n := maxi(2,ceili(a.distance_to(b)/.27))
		for j in range(n+1):
			var q := a.cubic_interpolate(b,before,after,float(j)/n)
			if j > 0 or i == 0:
				samples.append(Vector3(q.x,.012 + .001*i,q.y))
			# Continuité de la graine des éléments qui ont une collision.
			rng.randf_range(.46,.58)
			if j % 3 == 0:
				var p := Vector3(q.x+rng.randf_range(-.41,.41),.018,q.y+rng.randf_range(-.41,.41))
				canopy(p,Vector3(.080,.019,.058),fleck)
	var ribbon := Leaves.new()
	for i in range(samples.size()-1):
		var a := samples[i]
		var b := samples[i+1]
		var l := (samples[i+1]-samples[maxi(i-1,0)]).cross(Vector3.UP).normalized() * (.48+.055*sin(i*.88))
		var r := (samples[mini(i+2,samples.size()-1)]-a).cross(Vector3.UP).normalized() * (.48+.055*sin((i+1)*.88))
		ribbon.face(a+l,a-l,b+r,Color.WHITE)
		ribbon.face(a-l,b-r,b+r,Color.WHITE)
	draw(ribbon.mesh(),mat,Vector3.ZERO).name = "SentierContinu"

func willow(p: Vector3, size: float, bark: Material, _deep: Material, _mid: Material, _light: Material) -> void:
	var old_value := rng.state
	var root := p - Vector3.UP * .03
	var fork := p + size * Vector3(.11,1.58,.08)
	var knot := p + size * Vector3(.22,2.38,-.16)
	bough(root,fork,.245*size,bark)
	bough(fork,knot,.158*size,bark)
	for j in range(5):
		var t := float(j)*TAU/5.0
		var root_tip := p + Vector3(cos(t)*.43,.011,sin(t)*.44)*size
		bough(p + Vector3.UP*.44*size,root_tip,.088*size,bark)
	collider(p + Vector3(0.0, 0.65, 0.0), Vector3(0.44, 1.30, 0.44) * size)
	var crown := Leaves.new()
	var local := RandomNumberGenerator.new()
	local.seed = int(absf(p.x*3941.0)+absf(p.z*1259.0))
	for i in range(11):
		var t := i*2.39996
		var dir := Vector3(cos(t),0,sin(t))
		var across := Vector3(-dir.z,0,dir.x)
		var lower := fork if i % 4 == 0 else knot
		var tip := knot + (dir*local.randf_range(.73,1.3)+Vector3.UP*local.randf_range(-.12,.66))*size
		bough(lower,lower.lerp(tip,.5)+Vector3.UP*.21*size,.081*size,bark)
		bough(lower.lerp(tip,.5)+Vector3.UP*.21*size,tip,.046*size,bark)
		for j in range(11):
			var start := tip + ((dir*local.randf_range(-.45,.31)) + across*local.randf_range(-.43,.43) + Vector3.UP*local.randf_range(-.20,.20))*size
			var droop := local.randf_range(.49,1.19)*size
			var out := dir*local.randf_range(.21,.62)*size
			for k in range(9):
				var u := float(k)/9.0
				var core := start + out*u - Vector3.UP*droop*pow(u,1.28)
				var ink := willow_inks[(i+j+floori(k/3.0))%willow_inks.size()]
				for side: float in [-1.0,1.0]:
					var end := core + (across*.13*side + dir*.065 - Vector3.UP*.22)*(1.12-.55*u)*size
					crown.leaf(core,end,(.049-.015*u)*size,ink,local.randf_range(-1.0,1.0))
	var folio := draw(crown.mesh(),foliage_mat,Vector3.ZERO)
	folio.name = "SauleEnFeuilles"
	# Rétablir exactement la suite utilisée par les anciens gabarits.
	rng.state = old_value
	for i in range(9):
		rng.randf_range(.70,1.12)
		rng.randf_range(0,TAU)
		rng.randf_range(0,TAU)
		for k in range(3):
			rng.randf_range(.37,.65)
			rng.randf_range(-.24,.24)
			rng.randf_range(-.22,.22)
			rng.randf_range(.43,.77)
			rng.randf_range(0,TAU)

func lamp(p: Vector3, wood: Material, iron: Material, glow: Material) -> void:
	var copper := matte("#976848")
	var peak := p + Vector3.UP*1.12
	bough(p, p+Vector3.UP*.89, .072, wood)
	bough(p+Vector3.UP*.045,p+Vector3.UP*.126,.105,iron)
	bough(p+Vector3.UP*.81,p+Vector3.UP*.89,.109,copper)
	bough(p+Vector3.UP*.88,p+Vector3.UP*1.085,.087,glow)
	bough(p+Vector3.UP*1.07,peak+Vector3.UP*.143,.138,copper)
	for i in range(6):
		var t := TAU*float(i)/6.0
		var d := Vector3(cos(t),0,sin(t))
		var a := p + Vector3.UP*.88+d*.093
		var b := peak - Vector3.UP*.052+d*.078
		bough(a,b,.012,iron)
	var l := OmniLight3D.new()
	l.position = p + Vector3(0, 1.02, 0)
	l.light_color = Color("#ffc276")
	l.light_energy = 0.38
	l.omni_range = 2.8
	add_child(l)

func signpost(p: Vector3, words: String, dark: Material, face: Material, ink: StandardMaterial3D, lettering: float = .004) -> void:
	block(p + Vector3(0, 0.49, 0), Vector3(0.11, 0.96, 0.12), dark)
	block(p + Vector3(0, 0.89, 0.006), Vector3(1.13, 0.34, 0.13), dark)
	block(p + Vector3(0, 0.89, 0.077), Vector3(1.06, 0.28, 0.017), face)
	var label := Label3D.new()
	label.position = p + Vector3(0, 0.89, 0.096)
	label.modulate = ink.albedo_color
	label.text = words
	label.pixel_size = lettering
	label.font_size = 23
	label.outline_size = 3
	add_child(label)

func collider(p: Vector3, s: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = s
	shape.shape = box
	body.position = p
	body.add_child(shape)
	add_child(body)
	return body

func draw(mesh: Mesh, m: Material, p: Vector3) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = m
	inst.position = p
	add_child(inst)
	return inst

func knob(radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius*.88
	mesh.height = height
	mesh.radial_segments = 8
	return mesh

func block(p: Vector3, s: Vector3, m: Material) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = s
	return draw(box, m, p)

func canopy(p: Vector3, s: Vector3, m: Material) -> void:
	var mesh := Leaves.new()
	var rings: Array[PackedVector3Array] = []
	for y in [-.29,.17,.48]:
		var radius := 0.47 if y > .3 else (.92 if y > 0 else .69)
		var ring := PackedVector3Array()
		for i in range(7):
			var a := float(i)*TAU/7.0
			ring.append(Vector3(cos(a)*radius*(.86+.19*sin(i*1.36)),y+sin(i*1.6)*.08,sin(a)*radius))
		rings.append(ring)
	for row in range(2):
		for i in range(7):
			var j := (i+1)%7
			mesh.face(rings[row][i],rings[row][j],rings[row+1][i],Color.WHITE)
			mesh.face(rings[row][j],rings[row+1][j],rings[row+1][i],Color.WHITE)
	for i in range(7):
		mesh.face(rings[2][i],rings[2][(i+1)%7],Vector3(-.12,.56,.11),Color.WHITE)
	var inst := draw(mesh.mesh(),m,p)
	inst.scale=s
	inst.rotation.y=rng.randf_range(0,TAU)

func bough(a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var stem := CylinderMesh.new()
	stem.top_radius = r * 0.56
	stem.bottom_radius = r
	stem.height = a.distance_to(b)
	stem.radial_segments = 7
	var inst := draw(stem, m, (a + b) * 0.5)
	inst.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
