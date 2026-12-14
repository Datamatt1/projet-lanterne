extends RefCounted
## Feuillage à plis et branches d'un saule, construit en deux surfaces.
## Attaché à la couronne : accompagne la chute des arbres récoltables.

const LEAF_INK := [
	Color("#325353"), Color("#486b64"), Color("#5d8070"),
	Color("#70866e"), Color("#3d6261"), Color("#8b9b76")
]


static func dress(parent: Node3D, size: float, seed_value: int, rise: float, small_trunk: bool) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var canopy := SurfaceTool.new()
	canopy.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood := SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	var root := Vector3(0, 0.84 + rise, 0)
	if small_trunk:
		taper(wood, Vector3(0.01, 0, 0), root, 0.12, 0.065)
	for spoke in range(11):
		var angle := spoke * 2.39996323 + random.randf_range(-0.2, 0.2)
		var direction := Vector3(cos(angle), 0, sin(angle))
		var across := Vector3(-direction.z, 0, direction.x)
		var outer := random.randf_range(0.40, 0.90)
		var height := random.randf_range(0.32, 0.69) + (0.25 if spoke < 4 else 0.0)
		var fork := root + (direction * outer * 0.49 + Vector3.UP * height * 0.66) * size
		var shoulder := root + (direction * outer + Vector3.UP * height) * size
		taper(wood, root - Vector3.UP * (0.12 + spoke * 0.017), fork, 0.034, 0.020)
		taper(wood, fork, shoulder, 0.020, 0.007)
		for shower in range(5):
			var offset := float(shower) / 4.0
			var width := random.randf_range(-0.26, 0.26)
			var drape := random.randf_range(0.43, 0.86)
			var start := fork.lerp(shoulder, offset) + (across * width + Vector3.UP * random.randf_range(-0.05, 0.12)) * size
			var prior := start
			for i in range(11):
				var t := float(i) / 10.0
				var head := start + (direction * (sin(t * 2.3) * 0.28) + across * (t * width)
					+ Vector3.UP * (0.14 * sin(t * PI) - drape * t * t)) * size
				if i > 0:
					taper(wood, prior, head, 0.005 * size * (1.0 - t * 0.7), 0.002 * size)
				prior = head
				for sign_value: float in [-1.0, 1.0]:
					var v := (((across * sign_value + direction * random.randf_range(0.17, 0.69))
						* random.randf_range(0.10, 0.24) + Vector3.DOWN * random.randf_range(0.08, 0.22))
						* size * (1.0 - t * 0.48))
					var tint: Color = LEAF_INK[random.randi_range(0, LEAF_INK.size() - 1)]
					leaf(canopy, head, v, size * random.randf_range(0.025, 0.062) * (1.0 - 0.45*t), tint)
	install(parent, wood, "Rameaux")
	install(parent, canopy, "FeuillesPliees")


static func leaf(tool: SurfaceTool, start: Vector3, v: Vector3, w: float, tint: Color) -> void:
	var width := v.cross(Vector3.UP).normalized() * w
	var mid := start + v * 0.48
	var ridge := mid + Vector3.UP * w * 0.52
	var tip := start + v + Vector3.DOWN * 0.031
	face(tool, start, mid - width, ridge, tint)
	face(tool, mid - width, tip, ridge, tint)
	face(tool, start, ridge, mid + width, tint.lightened(0.14))
	face(tool, ridge, tip, mid + width, tint.lightened(0.10))


static func taper(tool: SurfaceTool, start: Vector3, end: Vector3, a: float, b: float) -> void:
	var direction := (end - start).normalized()
	var side := direction.cross(Vector3.FORWARD).normalized()
	if side.length_squared() < 0.5:
		side = direction.cross(Vector3.RIGHT).normalized()
	for i in range(5):
		var v0 := side.rotated(direction, i * TAU / 5.0)
		var v1 := side.rotated(direction, (i + 1) * TAU / 5.0)
		var tint := Color("#604a40").lightened(float(i % 3) * 0.06)
		face(tool, start + v0*a, end + v0*b, start + v1*a, tint)
		face(tool, start + v1*a, end + v0*b, end + v1*b, tint)


static func face(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	tool.set_color(tint)
	tool.set_normal((c - a).cross(b - a).normalized())
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)


static func install(parent: Node3D, tool: SurfaceTool, label: String) -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.95
	var model := MeshInstance3D.new()
	model.name = label
	model.mesh = tool.commit()
	model.material_override = mat
	parent.add_child(model)
