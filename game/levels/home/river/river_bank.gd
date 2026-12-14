extends Node3D
## Separate playable scene; deterministic paper-cut bank, no inventory of its own.
const WIDTH := 2.2
const WATER_Y := -0.09
const WATER_EDGE := WIDTH + 0.05
const SHORE := 0.82
const Z_MIN := -10.0
const Z_MAX := 10.0
const BRIDGE_Z := 1.65
const BRIDGE_HALF := 1.0

@onready var arrival: Marker3D = $Arrival
@onready var return_marker: Marker3D = $Return
@onready var bridge: Marker3D = $Bridge
@onready var fishing_view: Marker3D = $FishingView
@onready var willow_detour: Marker3D = $WillowDetour

var rng := RandomNumberGenerator.new()
var foam_lines: Array[MeshInstance3D] = []
var foam_origins: Array[Vector2] = []
var river_time := 0.0

func _ready() -> void:
	rng.seed = 91067
	var field := matte("#327066")
	var bluff := matte("#26564e")
	var silt := matte("#769477")
	var dark_silt := matte("#466f69")
	var path := matte("#a49972")
	var timber := matte("#493832")
	var wood_light := matte("#98734e")
	var under := matte("#2b3333")
	var metal := matte("#596c70")
	var chalk := matte("#e5c193")
	var leaves := matte("#427353")
	var tips := matte("#6b9258")
	var deep_leaves := matte("#234d49")
	var reed := matte("#9b9e57")
	var glow := matte("#ffbf63", 1.55)
	var water := matte("#194953")
	water.roughness = 0.28
	water.emission_enabled = true
	water.emission = Color("#164e60")
	water.emission_energy_multiplier = 0.34
	surfaces(field, bluff, silt, dark_silt, water)
	var foam := matte("#4b8c89", 0.25)
	for i in range(152):
		var z := rng.randf_range(-24.4, 24.4)
		var lateral := rng.randf_range(-2.01, 2.01)
		var x := spine(z) + lateral
		var streak := block(Vector3(x, -0.083 + rng.randf_range(0, 0.003), z), Vector3(rng.randf_range(0.014, 0.057), 0.005, rng.randf_range(0.12, 0.77)), foam)
		foam_lines.append(streak)
		foam_origins.append(Vector2(lateral, z))
	for chain: Array in [
		[Vector2(-9.0, 3.05), Vector2(-6.6, 3.03), Vector2(-4.3, 2.42), Vector2(-2.9, 1.65)],
		[Vector2(3.2, 1.65), Vector2(4.9, 1.47), Vector2(5.4, 0.20), Vector2(4.5, -2.35)],
		[Vector2(3.2, 1.68), Vector2(4.92, 3.17), Vector2(6.7, 4.65), Vector2(8.0, 3.8), Vector2(8.2, 1.7), Vector2(5.0, 1.50)],
	]:
		trail(chain, path, chalk)
	build_bridge(timber, wood_light, under, metal, glow)
	for point: Vector3 in [Vector3(8.15, 0, 5.85), Vector3(-6.5, 0, -3.4), Vector3(7.5, 0, -5.35), Vector3(-7.5, 0, 6.7), Vector3(9.6, 0, 1.6)]:
		willow(point, rng.randf_range(0.69, 0.98) if point.x != 8.15 else 1.20, timber, deep_leaves, leaves, tips)
	for i in range(60):
		var z := rng.randf_range(-9.6, 9.6)
		var side := -1.0 if i % 2 == 0 else 1.0
		if absf(z - BRIDGE_Z) < 1.4:
			continue
		var x := spine(z) + side * rng.randf_range(WIDTH - 0.03, WIDTH + 0.68)
		var tuft := Vector3(x, -0.08, z)
		for j in range(4):
			var q := tuft + Vector3(rng.randf_range(-0.15, 0.15), 0.0, rng.randf_range(-0.14, 0.14))
			var h := rng.randf_range(0.20, 0.52)
			bough(q, q + Vector3(rng.randf_range(-0.10, 0.10), h, rng.randf_range(-0.10, 0.10)), 0.017, reed if j == 0 else leaves)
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
	# Future fishing spot: a short ledge and a warm lantern, not an interactive system.
	for z in [-2.75, -2.45, -2.15]:
		block(Vector3(3.97, 0.015, z), Vector3(1.40, 0.03, 0.285), wood_light)
	signpost(Vector3(-7.80, 0.0, 2.32), "Parcelle", timber, wood_light, chalk)
	signpost(Vector3(4.97, 0.0, -1.88), "Pointe des Roseaux", timber, wood_light, chalk)
	lamp(Vector3(4.10, 0.0, -1.74), timber, metal, glow)
	lamp(Vector3(-6.1, 0.0, 2.43), timber, metal, glow)
	dress_margins(deep_leaves, leaves, tips, dark_silt, silt)

func _process(delta: float) -> void:
	if not visible:
		return
	river_time = fposmod(river_time + delta, 1600.0)
	for i in range(foam_lines.size()):
		var origin := foam_origins[i]
		var z := fposmod(origin.y + river_time * (0.25 + 0.08 * absf(origin.x)) + 25.0, 50.0) - 25.0
		foam_lines[i].position.x = spine(z) + origin.x
		foam_lines[i].position.z = z
		foam_lines[i].rotation.y = atan2(spine(z + 0.10) - spine(z - 0.10), 0.20)

func dress_margins(low: Material, grass: Material, tips: Material, slate: Material, moss: Material) -> void:
	var marsh_blossom := matte_u8(Color(0.64, 0.51, 0.61, 1.0))
	for i in range(84):
		var z := rng.randf_range(-18.2, 18.2)
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(5.9, 17.8)
		if (x > 0.0 and absf(z) < 6.05) or (x < 0.0 and z > 1.4 and z < 4.4):
			continue
		var h := rng.randf_range(0.12, 0.23)
		var p := Vector3(x, h * 0.30, z)
		canopy(p, Vector3(h * 2.1, h, h * 1.55), low)
		canopy(p + Vector3(0.11, h * 0.24, -0.02), Vector3(h * 1.5, h, h * 1.25), grass)
		if i % 4 == 0:
			canopy(p + Vector3(-0.02, h * 0.80, 0.03), Vector3(h * 0.41, h * 0.34, h * 0.39), marsh_blossom)
		if i % 6 == 0 and absf(x) >= 8.5:
			canopy(p + Vector3(0.13, h * 0.35, -0.04), Vector3(h * 2.0, h * 1.06, h * 1.75), moss)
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
	var surface := mat.duplicate() as StandardMaterial3D
	surface.vertex_color_use_as_albedo = true
	draw(tool.commit(), surface, Vector3.ZERO)

func bank_point(x0: float, x1: float, y0: float, y1: float, curve_l: bool, curve_r: bool, u: float, z: float) -> Vector3:
	var curve := spine(z)
	var bleed := 0.037 * sin(z * 4.71) + 0.032 * cos(z * 6.6)
	var a := x0 + (curve + bleed if curve_l else 0.0)
	var b := x1 + (curve + bleed if curve_r else 0.0)
	return Vector3(lerpf(a,b,u), lerpf(y0,y1,u),z)

func build_bridge(dark: Material, oak: Material, shade: Material, metal: Material, glow: Material) -> void:
	for i in range(19):
		var x := -2.92 + i * 0.327
		var z := BRIDGE_Z + rng.randf_range(-0.018, 0.018)
		var deck := block(Vector3(x, 0.007, z), Vector3(0.306, 0.058, 1.48), oak if i % 5 != 0 else dark)
		deck.rotation.y = rng.randf_range(-0.017, 0.017)
	for side: float in [-1.0, 1.0]:
		var z := BRIDGE_Z + side * 0.89
		block(Vector3(0, -0.07, z), Vector3(6.06, 0.19, 0.20), shade)
		block(Vector3(0, 0.65, z), Vector3(6.02, 0.09, 0.10), oak)
		block(Vector3(0, 0.34, z), Vector3(6.02, 0.065, 0.08), dark)
		collider(Vector3(0, 0.45, z), Vector3(6.0, 1.1, 0.12))
		for x: float in [-2.84, -1.42, 0, 1.42, 2.84]:
			block(Vector3(x, 0.32, z), Vector3(0.13, 0.73, 0.13), dark)
			block(Vector3(x, 0.71, z), Vector3(0.17, 0.08, 0.17), metal)
	lamp(Vector3(-3.17, 0, BRIDGE_Z - 0.94), dark, metal, glow)
	lamp(Vector3(3.17, 0, BRIDGE_Z + 0.94), dark, metal, glow)

func trail(points: Array, mat: Material, fleck: Material) -> void:
	for i in range(points.size() - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var n := maxi(2, ceili(a.distance_to(b) / 0.27))
		for j in range(n + 1):
			var p := a.lerp(b, float(j) / n)
			var disk := CylinderMesh.new()
			disk.radial_segments = 10
			disk.top_radius = rng.randf_range(0.46, 0.58)
			disk.bottom_radius = disk.top_radius
			disk.height = 0.008
			draw(disk, mat, Vector3(p.x, 0.006 + float(i) * 0.001, p.y))
			if j % 3 == 0:
				canopy(Vector3(p.x + rng.randf_range(-0.41, 0.41), 0.020, p.y + rng.randf_range(-0.41, 0.41)), Vector3(0.052, 0.018, 0.031), fleck)

func willow(p: Vector3, size: float, bark: Material, deep: Material, mid: Material, light: Material) -> void:
	bough(p, p + size * Vector3(0.14, 2.70, 0.21), 0.18 * size, bark)
	collider(p + Vector3(0.0, 0.65, 0.0), Vector3(0.44, 1.30, 0.44) * size)
	for i in range(9):
		var theta := TAU * float(i) / 9.0
		var dir := Vector3(cos(theta), 0, sin(theta))
		var core := p + size * Vector3(0.12, 1.96 + 0.10 * float(i % 4), 0.10)
		var tip := core + dir * size * rng.randf_range(0.70, 1.12) + Vector3.UP * 0.56 * size
		bough(core, tip, 0.063 * size, bark)
		canopy(tip, Vector3(0.91, 0.49, 0.83) * size, mid if i % 3 else light)
		canopy(tip + Vector3(0.07, -0.23, 0.0) * size, Vector3(0.57, 0.66, 0.66) * size, deep)
		for k in range(3):
			var drape := tip + ((dir * rng.randf_range(0.37, 0.65)) + Vector3(rng.randf_range(-0.24, 0.24), -0.37, rng.randf_range(-0.22, 0.22))) * size
			canopy(drape, Vector3(0.18, rng.randf_range(0.43, 0.77), 0.22) * size, mid if k % 2 else deep)

func lamp(p: Vector3, wood: Material, iron: Material, glow: Material) -> void:
	block(p + Vector3(0, 0.44, 0), Vector3(0.10, 0.88, 0.10), wood)
	block(p + Vector3(0, 0.88, 0), Vector3(0.20, 0.055, 0.20), iron)
	block(p + Vector3(0, 1.01, 0), Vector3(0.12, 0.22, 0.12), glow)
	block(p + Vector3(0, 1.15, 0), Vector3(0.20, 0.070, 0.20), iron)
	var l := OmniLight3D.new()
	l.position = p + Vector3(0, 1.02, 0)
	l.light_color = Color("#ffc276")
	l.light_energy = 0.38
	l.omni_range = 2.8
	add_child(l)

func signpost(p: Vector3, words: String, dark: Material, face: Material, ink: StandardMaterial3D) -> void:
	block(p + Vector3(0, 0.49, 0), Vector3(0.11, 0.96, 0.12), dark)
	block(p + Vector3(0, 0.89, 0.006), Vector3(1.13, 0.34, 0.13), dark)
	block(p + Vector3(0, 0.89, 0.077), Vector3(1.06, 0.28, 0.017), face)
	var label := Label3D.new()
	label.position = p + Vector3(0, 0.89, 0.096)
	label.modulate = ink.albedo_color
	label.text = words
	label.pixel_size = 0.0040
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

func block(p: Vector3, s: Vector3, m: Material) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = s
	return draw(box, m, p)

func canopy(p: Vector3, s: Vector3, m: Material) -> void:
	var dome := SphereMesh.new()
	dome.radial_segments = 7
	dome.rings = 4
	var inst := draw(dome, m, p)
	inst.scale = s
	inst.rotation.y = rng.randf_range(0, TAU)

func bough(a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var stem := CylinderMesh.new()
	stem.top_radius = r * 0.56
	stem.bottom_radius = r
	stem.height = a.distance_to(b)
	stem.radial_segments = 7
	var inst := draw(stem, m, (a + b) * 0.5)
	inst.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
