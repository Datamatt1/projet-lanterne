extends Node3D
## Décor original de la parcelle jouable. Aucun collider ni état sauvegardé.
## Les surfaces et les plantations utilisent les repères de la scène d'origine.

const PAPER := preload("res://levels/home/art/paper_surface.gdshader")
const WILLOW := preload("res://levels/home/art/paper_willow.gd")
const GRASS := [Color("#48604d"), Color("#5d7358"), Color("#708156"), Color("#405f58")]
const FLOWERS := [Color("#dab57d"), Color("#ead6a9"), Color("#bf8a91")]
var rng := RandomNumberGenerator.new()
var ribbons: Array[PackedVector3Array] = []
var leaves: SurfaceTool


func _ready() -> void:
	rng.seed = 60442
	var level := get_parent()
	var plot := level.get_node("Plot")
	var terrain := plot.get_node("Terrain")
	# Hide only superseded artwork; nodes and collision remain untouched.
	for child in terrain.get_children():
		if child is MeshInstance3D and str(child.name).begins_with("Tuft"):
			child.hide()
	var grass := paper("#3b5449", "#647557", false)
	terrain.get_node("Field").material_override = grass
	level.get_node("MeadowEdges/Ground").material_override = grass

	var paths := plot.get_node("Paths")
	for lane: String in ["Main", "Workshop", "East"]:
		var marks := PackedVector3Array()
		var path_owner: Node = level.get_node("EastTrail") if lane == "East" else paths
		var prefix := "Chalk" if lane == "East" else lane + "Chalk"
		for child in path_owner.get_children():
			if child is MeshInstance3D and str(child.name).begins_with(prefix):
				child.hide()
				marks.append(Vector3(child.position.x, 0.006, child.position.z))
		# Join the workbench spur and the river path at the original sign approach.
		if lane == "East":
			marks.insert(0, Vector3(2.04, 0.006, 0.75))
			marks.append(Vector3(7.10, 0.006, 1.53))
		elif lane == "Main":
			marks.insert(0, Vector3(-4.15, 0.006, 0.86))
			marks.append(Vector3(1.93, 0.006, 5.22))
		elif lane == "Workshop":
			marks.insert(0, Vector3(-0.45, 0.006, 2.98))
			marks.append(Vector3(3.35, 0.006, -0.65))
		ribbon(marks, 0.48 if lane != "Main" else 0.56)

	# Raise the lettering above the willow; the post collider stays as authored.
	var marker_sign := level.get_node("EastTrailSign")
	var cedar: MeshInstance3D = marker_sign.get_node("CedarPost")
	cedar.position.y += 0.18
	cedar.scale.y += 0.36
	for part in marker_sign.get_children():
		if part is Node3D and part.name not in [&"PostCollision", &"CedarPost", &"StoneCollar"]:
			part.position.y += 0.36

	var house := plot.get_node("House")
	house.get_node("CabinBody").material_override = paper("#9d775d", "#d4aa7e", false)
	house.get_node("StonePlinth").material_override = paper("#595965", "#898081", false)
	var roof: Node3D = house.get_node("TiledRoof")
	var slate := paper("#4b4c65", "#797084", false)
	for child in roof.get_children():
		if child is MeshInstance3D and (str(child.name).contains("Course") or str(child.name).contains("Tile")):
			child.material_override = slate
	add_shingles(roof)
	window_box(house.get_node("FrontWindow"))
	window_box(house.get_node("GardenWindow"))
	var window_light: OmniLight3D = house.get_node("WindowSpill")
	window_light.light_energy *= 0.72
	var tree_index := 0
	for tree in plot.get_node("Grove").get_children():
		if not str(tree.name).begins_with("PaperTree") or str(tree.name) in ["PaperTree04", "PaperTree09"]:
			continue
		var trunk: MeshInstance3D = tree.get_node("Trunk")
		var original := trunk.mesh as CylinderMesh
		for part in tree.get_children():
			if str(part.name).begins_with("Crown"):
				part.hide()
		trunk.hide()
		var near_exit := str(tree.name) == "PaperTree10"
		var scale_factor := 0.76 if near_exit else 0.83 + original.height * 0.28
		WILLOW.dress(tree, scale_factor, 610 + tree_index, original.height - 0.91, true)
		tree_index += 1

	leaves = surface()
	var outside := leaves
	var shelter_leaves := surface()
	var origin: Vector3 = plot.get_node("Markers/ExpansionAnchor").position
	# Split only the herbs on the floor, without changing seeding elsewhere.
	var shelter_rect := Rect2(Vector2(origin.x-1.30,origin.z-0.60),Vector2(2.6,1.20))
	# Clusters, not a uniform carpet: leave the porch, bench and travel lanes clear.
	for patch: Vector3 in [
		Vector3(-6.07, 0, 0.32), Vector3(-5.76, 0, 1.1), Vector3(-3.06, 0, 0.39),
		Vector3(-2.39, 0, 1.52), Vector3(-3.71, 0, 3.11), Vector3(-4.79, 0, 3.56),
		Vector3(-5.60, 0, 4.12), Vector3(-1.92, 0, 4.88), Vector3(-0.16, 0, 4.51),
		Vector3(3.70, 0, 3.8), Vector3(5.05, 0, 3.10), Vector3(5.92, 0, 3.78),
		Vector3(6.26, 0, 2.51), Vector3(5.87, 0, 0.14), Vector3(4.80, 0, -0.45),
		Vector3(2.13, 0, -2.37), Vector3(4.62, 0, -3.32), Vector3(6.11, 0, -3.9),
		Vector3(0.18, 0, -3.68), Vector3(-1.63, 0, -4.11), Vector3(2.44, 0, -4.73)
	]:
		for i in range(19):
			var angle := rng.randf_range(0.0, TAU)
			var radius := sqrt(rng.randf()) * 0.69
			var p := patch + Vector3(cos(angle) * radius, -0.015, sin(angle) * radius)
			if not near_trail(p, 0.68):
				leaves = shelter_leaves if shelter_rect.has_point(Vector2(p.x,p.z)) else outside
				tuft(p, rng.randf_range(0.12, 0.31), i % 7 == 0)
	drop_mesh(self, outside, vertex_material(), "Herbiers")
	drop_mesh(self, shelter_leaves, vertex_material(), "HerbesEmpriseAppentis")


func paper(low: String, high: String, edge: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = PAPER
	mat.set_shader_parameter("ink", Color(low))
	mat.set_shader_parameter("paper", Color(high))
	mat.set_shader_parameter("soft_edge", edge)
	return mat


func surface() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	return tool


func vertex_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.98
	return mat


func drop_mesh(parent: Node3D, tool: SurfaceTool, mat: Material, label: String) -> void:
	var model := MeshInstance3D.new()
	model.name = label
	model.mesh = tool.commit()
	model.material_override = mat
	parent.add_child(model)


func ribbon(marks: PackedVector3Array, half_width: float) -> void:
	var curve := Curve3D.new()
	curve.bake_interval = 0.11
	for i in range(marks.size()):
		var p := marks[i]
		var tangent := (marks[mini(i + 1, marks.size() - 1)] - marks[maxi(i - 1, 0)]) * 0.19
		curve.add_point(p, -tangent, tangent)
	var points := curve.get_baked_points()
	ribbons.append(points)
	var tool := surface()
	var edges := PackedVector3Array()
	for i in range(points.size()):
		var p := points[i] + Vector3.UP * 0.0015 * ribbons.size()
		var forward := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var sideways := Vector3(-forward.z, 0, forward.x)
		var width := half_width * (0.96 + 0.10 * sin(p.x * 2.6 + p.z))
		edges.append(p + sideways * width)
		edges.append(p - sideways * width)
	for i in range(points.size() - 1):
		var j := i * 2
		for k: int in [j, j + 1, j + 2, j + 1, j + 3, j + 2]:
			tool.set_normal(Vector3.UP)
			tool.set_uv(Vector2(float(k % 2), floorf(float(k) * 0.5) / float(points.size() - 1)))
			tool.add_vertex(edges[k])
	drop_mesh(self, tool, paper("#8e7764", "#b6a384", true), "Sentier")


func near_trail(p: Vector3, limit: float) -> bool:
	for points in ribbons:
		for q in points:
			if p.distance_squared_to(q) < limit * limit:
				return true
	return false


func triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, shade: Color) -> void:
	tool.set_color(shade)
	tool.set_normal((c - a).cross(b - a).normalized())
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)


func blade(tool: SurfaceTool, p: Vector3, dir: Vector3, height: float, width: float, shade: Color) -> void:
	var side := Vector3(-dir.z, 0, dir.x) * width
	var mid := p + Vector3.UP * height * 0.56 + dir * height * 0.21
	var tip := p + Vector3.UP * height + dir * height * 0.66
	triangle(tool, p - side * 0.5, mid - side, tip, shade)
	triangle(tool, p - side * 0.5, tip, mid + side, shade.lightened(0.15))
	triangle(tool, p - side * 0.5, mid + side, p + side * 0.53, shade)


func tuft(p: Vector3, h: float, blossom: bool) -> void:
	for i in range(4):
		var t := rng.randf_range(0, TAU)
		blade(leaves, p, Vector3(cos(t), 0, sin(t)), h * rng.randf_range(0.62, 1.18),
			h * rng.randf_range(0.12, 0.21), GRASS[rng.randi_range(0, GRASS.size() - 1)])
	if blossom:
		flower(leaves, p, h * 1.45, 0.043, FLOWERS[rng.randi_range(0, FLOWERS.size() - 1)])


func flower(tool: SurfaceTool, p: Vector3, h: float, r: float, shade: Color) -> void:
	var tip := p + Vector3(0.03, h, 0)
	triangle(tool, p - Vector3(0.009, 0, 0), tip, tip + Vector3(0.008, 0, 0.005), GRASS[1])
	var direction := rng.randf_range(0, TAU)
	for i in range(5):
		var t := direction + i * TAU / 5
		var petal := Vector3(cos(t), 0.36, sin(t)) * r
		var side := Vector3(-sin(t), 0, cos(t)) * r * 0.39
		var middle := tip + petal * 0.61
		triangle(tool, tip, middle - side, tip + petal, shade)
		triangle(tool, tip, tip + petal, middle + side, shade.darkened(0.15))


func window_box(window: Node3D) -> void:
	var box := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(0.73, 0.19, 0.26)
	box.mesh = shape
	box.material_override = paper("#54433a", "#885f4b", false)
	box.position = Vector3(0, -0.36, 0.15)
	window.add_child(box)
	var tool := surface()
	for i in range(9):
		var p := Vector3(-0.29 + i * 0.072, -0.26, rng.randf_range(0.12, 0.24))
		blade(tool, p, Vector3.FORWARD.rotated(Vector3.UP, i * 2.4), rng.randf_range(0.11, 0.22), 0.028, GRASS[i % 4])
		flower(tool, p, rng.randf_range(0.14, 0.22), 0.034, FLOWERS[i % 3])
	drop_mesh(window, tool, vertex_material(), "Jardiniere")


func add_shingles(roof: Node3D) -> void:
	var tool := surface()
	for tile in roof.get_children():
		if not tile is MeshInstance3D or not str(tile.name).contains("Tile"):
			continue
		var shape := tile.mesh as BoxMesh
		if shape == null:
			continue
		var half := shape.size * 0.5
		var x := half.x - 0.004
		var z := half.z - 0.008
		var y := half.y + 0.003
		var cut := rng.randf_range(0.013, 0.034)
		var shade := Color("#4b526a").lerp(Color("#84718a"), rng.randf() * 0.77)
		var points := PackedVector3Array([
			Vector3(-x, y, -z + cut), Vector3(-x + cut, y, -z),
			Vector3(x - cut, y, -z + 0.003), Vector3(x, y, -z + cut * 1.2),
			Vector3(x, y, z - cut), Vector3(x - cut, y, z),
			Vector3(-x + cut, y, z), Vector3(-x, y, z - cut)])
		for j in range(points.size()):
			points[j] = tile.transform * points[j]
		for j in range(1, points.size() - 1):
			triangle(tool, points[0], points[j], points[j + 1], shade)
	drop_mesh(roof, tool, vertex_material(), "ArdoisesDecoupees")
