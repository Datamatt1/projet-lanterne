extends Node3D
## Foyer autonome en papier. Aucun état de jeu ni caméra imposée.
var arrival: Marker3D
var exit_marker: Marker3D
var bed: Node3D
var table: Node3D
var chest: Node3D
var window: Node3D
var light: OmniLight3D
var _inks: Dictionary[Color, StandardMaterial3D] = {}

func _ready() -> void:
	_box(self, Vector3(0, -0.22, 0), Vector3(7.46, 0.39, 5.94), Color("#5e493e"), true)
	var plank := [Color("#a77d5d"), Color("#b48b69"), Color("#9f7355"), Color("#bb906f")]
	for i in range(13):
		var x := -3.49 + i * 0.58
		var seam := -0.56 + float(i % 4) * 0.34
		var length := seam + 2.86
		_box(self, Vector3(x, -0.015, -2.86 + length / 2), Vector3(0.568, 0.033, length - 0.015), plank[i % 4])
		_box(self, Vector3(x, -0.015, seam + (2.86 - seam) / 2), Vector3(0.568, 0.033, 2.86 - seam - 0.015), plank[(i + 1) % 4])
	var plaster := Color("#c5a58f")
	var trim := Color("#785746")
	var wall_y := 1.22
	_box(self, Vector3(0, wall_y, -2.96), Vector3(7.53, 2.44, 0.18), plaster, true)
	_box(self, Vector3(-3.78, wall_y, -0.12), Vector3(0.16, 2.44, 5.82), Color("#aa8c79"), true)
	_box(self, Vector3(3.76, 0.37, 0), Vector3(0.14, 0.74, 5.94), trim, true)
	_box(self, Vector3(-2.31, 0.29, 2.96), Vector3(2.94, 0.58, 0.15), trim, true)
	_box(self, Vector3(2.31, 0.29, 2.96), Vector3(2.94, 0.58, 0.15), trim, true)
	# La face ouverte est une coupe artistique, pas une sortie de la carte.
	_box(self, Vector3(0, 0.42, 3.03), Vector3(1.63, 0.84, 0.11), Color("#1b252c", 0), true).hide()
	for x in [-3.61, -2.04, 0.04, 2.15, 3.6]:
		_box(self, Vector3(x, 1.19, -2.83), Vector3(0.13, 2.34, 0.10), trim)
	for y in [0.11, 0.85, 2.34]:
		_box(self, Vector3(0, y, -2.824), Vector3(7.46, 0.13, 0.11), trim)
	for i in range(11):
		_box(self, Vector3(-3.4 + i * 0.67, 0.45, -2.80), Vector3(0.61, 0.58, 0.037), plank[(i + 1) % 4])
	_build_window()
	_build_bed()
	_build_table()
	_build_chest()
	_build_rug()
	_lamp()
	exit_marker = _marker("InnerThreshold", Vector3(0, 0, 2.33))
	arrival = _marker("InteriorArrival", Vector3(0, 0.06, 1.17))
	_box(self, Vector3(0, 0.022, 2.62), Vector3(1.65, 0.05, 0.50), Color("#c69159"))
	for x in [-0.86, 0.86]:
		_box(self, Vector3(x, 0.39, 2.82), Vector3(0.17, 0.78, 0.17), Color("#b98554"))

func _build_window() -> void:
	window = _group("MoonWindow", Vector3(0.99, 1.55, -2.816))
	var frame := Color("#5e4d47")
	_box(window, Vector3(0, 0, 0), Vector3(1.74, 1.20, 0.06), frame)
	_box(window, Vector3(0, 0, 0.039), Vector3(1.48, 0.94, 0.04), Color("#476e90"))
	_box(window, Vector3(0, -0.35, 0.069), Vector3(1.48, 0.21, 0.014), Color("#627e9f"))
	var moon := SphereMesh.new()
	moon.radius = 0.18
	moon.height = 0.36
	moon.radial_segments = 12
	moon.rings = 5
	var disk := _mesh(window, moon, Vector3(-0.41, 0.20, 0.078), Color("#e6d9bb"))
	disk.scale.z = 0.06
	_box(window, Vector3(0, 0, 0.088), Vector3(0.065, 0.94, 0.07), frame)
	_box(window, Vector3(0, 0.0, 0.088), Vector3(1.49, 0.062, 0.07), frame)
	_box(window, Vector3(0, -0.58, 0.16), Vector3(1.90, 0.08, 0.32), Color("#c38e5e"))
	for x in [-0.95, 0.95]:
		_box(window, Vector3(x, 0.0, 0.09), Vector3(0.17, 1.21, 0.16), Color("#6a706a"))

func _build_bed() -> void:
	bed = _group("Bed", Vector3(-2.49, 0, -1.11))
	var oak := Color("#725344")
	for x in [-0.61, 0.61]:
		for z in [-0.96, 0.97]:
			_box(bed, Vector3(x, 0.24, z), Vector3(0.14, 0.48, 0.14), oak)
	_box(bed, Vector3(0, 0.39, 0), Vector3(1.42, 0.27, 2.29), oak, true)
	_box(bed, Vector3(0, 0.582, 0.0), Vector3(1.30, 0.13, 2.08), Color("#d5bd98"))
	_box(bed, Vector3(0, 0.76, -1.04), Vector3(1.38, 0.52, 0.15), Color("#855f48"))
	for x in [-0.47, 0.0, 0.47]:
		_box(bed, Vector3(x, 0.80, -0.952), Vector3(0.39, 0.27, 0.025), Color("#a97953"))
	_box(bed, Vector3(0, 0.69, -0.70), Vector3(0.83, 0.14, 0.41), Color("#eee0b9"))
	_box(bed, Vector3(0, 0.68, 0.27), Vector3(1.34, 0.11, 1.54), Color("#577c7e"))
	for i in range(5):
		_box(bed, Vector3(-0.50 + i * 0.25, 0.741, 0.31), Vector3(0.025, 0.008, 1.42), Color("#83a59b"))
	_box(bed, Vector3(0, 0.729, 0.73), Vector3(1.34, 0.021, 0.18), Color("#9bb2a0"))

func _build_table() -> void:
	table = _group("Table", Vector3(1.24, 0, -1.82))
	for x in [-0.75, 0.75]:
		for z in [-0.38, 0.38]:
			_box(table, Vector3(x, 0.42, z), Vector3(0.12, 0.84, 0.12), Color("#82604b"))
	_box(table, Vector3(0, 0.87, 0), Vector3(1.94, 0.14, 1.09), Color("#af835b"), true)
	_box(table, Vector3(0.42, 0.972, 0.13), Vector3(0.44, 0.060, 0.32), Color("#78585b")).rotation.y = -0.21
	_box(table, Vector3(0.42, 1.007, 0.13), Vector3(0.40, 0.027, 0.29), Color("#dec59c")).rotation.y = -0.21
	_box(table, Vector3(-0.44, 0.944, 0.04), Vector3(0.39, 0.04, 0.32), Color("#774a3a"))
	_box(table, Vector3(-0.44, 1.065, 0.04), Vector3(0.10, 0.22, 0.10), Color("#f0d7a3"))
	var flame := SphereMesh.new()
	flame.radius = 0.06
	flame.height = 0.18
	var tiny := _mesh(table, flame, Vector3(-0.44, 1.25, 0.04), Color("#ffce78"))
	tiny.material_override = _ink(Color("#ffce78")).duplicate()
	tiny.material_override.emission_enabled = true
	tiny.material_override.emission = Color("#ffad55")
	tiny.material_override.emission_energy_multiplier = 1.28

func _build_chest() -> void:
	chest = _group("Chest", Vector3(2.89, 0, 0.42))
	chest.rotation.y = -0.10
	_box(chest, Vector3(0, 0.32, 0), Vector3(1.10, 0.58, 0.62), Color("#9c6a4e"), true)
	_box(chest, Vector3(0, 0.65, 0), Vector3(1.12, 0.13, 0.65), Color("#b2825f"))
	_box(chest, Vector3(0, 0.735, -0.042), Vector3(1.04, 0.07, 0.48), Color("#c18c63"))
	for x in [-0.38, 0.38]:
		_box(chest, Vector3(x, 0.70, 0), Vector3(0.08, 0.16, 0.66), Color("#6b5957"))
		_box(chest, Vector3(x, 0.34, 0.317), Vector3(0.075, 0.58, 0.032), Color("#6b5957"))
	_box(chest, Vector3(0, 0.45, 0.335), Vector3(0.17, 0.17, 0.046), Color("#d4a774"))

func _build_rug() -> void:
	var rug := _group("WovenRunner", Vector3(-0.11, 0.02, 0.4))
	_box(rug, Vector3.ZERO, Vector3(1.75, 0.023, 2.61), Color("#855e69"))
	_box(rug, Vector3(0, 0.014, 0), Vector3(1.53, 0.010, 2.42), Color("#a67776"))
	for x in [-0.64, 0.64]:
		_box(rug, Vector3(x, 0.023, 0), Vector3(0.030, 0.010, 2.22), Color("#dbac8b"))
	for z in [-0.76, 0.0, 0.76]:
		var pattern := _box(rug, Vector3(0, 0.027, z), Vector3(0.29, 0.009, 0.29), Color("#dbc3a9"))
		pattern.rotation.y = PI / 4.0
	for i in range(14):
		var x := -0.70 + i * 0.107
		for z in [-1.34, 1.34]:
			_box(rug, Vector3(x, 0.006, z), Vector3(0.031, 0.012, 0.13), Color("#e4ba96"))

func _lamp() -> void:
	light = OmniLight3D.new()
	light.name = "CandleGlow"
	light.position = Vector3(0.8, 1.35, -1.82)
	light.light_color = Color("#ffbe77")
	light.light_energy = 1.23
	light.omni_range = 5.4
	light.shadow_enabled = true
	add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0.9, 1.82, -2.63)
	fill.light_color = Color("#a8cdfb")
	fill.light_energy = 0.68
	fill.omni_range = 3.2
	add_child(fill)

func _group(title: String, at: Vector3) -> Node3D:
	var part := Node3D.new()
	part.name = title
	part.position = at
	add_child(part)
	return part

func _marker(title: String, at: Vector3) -> Marker3D:
	var mark := Marker3D.new()
	mark.name = title
	mark.position = at
	add_child(mark)
	return mark

func _box(group: Node3D, at: Vector3, size: Vector3, color: Color, solid := false) -> MeshInstance3D:
	var geom := BoxMesh.new()
	geom.size = size
	var part := _mesh(group, geom, at, color)
	if solid:
		var body := StaticBody3D.new()
		part.add_child(body)
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.add_child(collider)
	return part

func _mesh(group: Node3D, geom: Mesh, at: Vector3, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = geom
	part.material_override = _ink(color)
	part.position = at
	group.add_child(part)
	return part

func _ink(color: Color) -> StandardMaterial3D:
	if _inks.has(color):
		return _inks[color]
	var pigment := StandardMaterial3D.new()
	pigment.albedo_color = color
	pigment.roughness = 0.87
	_inks[color] = pigment
	return pigment