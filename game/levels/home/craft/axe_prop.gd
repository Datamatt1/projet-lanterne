extends Node3D
## Silhouette d'accessoire en papier : bois chaud, silex bleuté et ligature crème.
func _ready() -> void:
	var haft := CylinderMesh.new()
	haft.height = 0.47
	haft.top_radius = 0.023
	haft.bottom_radius = 0.032
	haft.radial_segments = 8
	_piece(haft, Color("#a77448"), Vector3(0, 0.04, 0))
	var blade := SurfaceTool.new()
	blade.begin(Mesh.PRIMITIVE_TRIANGLES)
	blade.set_smooth_group(-1)
	var edge: Array[Vector3] = [
		Vector3(-0.075, 0.188, 0), Vector3(-0.139, 0.235, 0),
		Vector3(-0.11, 0.319, 0), Vector3(-0.047, 0.338, 0),
		Vector3(0.065, 0.28, 0), Vector3(0.043, 0.221, 0)
	]
	var ridge_a := Vector3(-0.034, 0.269, 0.035)
	var ridge_b := Vector3(-0.041, 0.265, -0.033)
	for i in range(edge.size()):
		blade.add_vertex(edge[i])
		blade.add_vertex(ridge_a)
		blade.add_vertex(edge[(i + 1) % edge.size()])
		blade.add_vertex(edge[(i + 1) % edge.size()])
		blade.add_vertex(ridge_b)
		blade.add_vertex(edge[i])
	blade.generate_normals()
	_piece(blade.commit(), Color("#89acbe"), Vector3.ZERO, true)
	for i in range(3):
		var wrap := CylinderMesh.new()
		wrap.height = 0.014
		wrap.top_radius = 0.032
		wrap.bottom_radius = 0.032
		wrap.radial_segments = 8
		var stripe := _piece(wrap, Color("#dbc094"), Vector3(0, 0.228 + 0.018 * i, 0))
		stripe.rotation.z = 0.27 if i == 1 else -0.24

func _piece(mesh: Mesh, tint: Color, at: Vector3, both_sides := false) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.85
	if both_sides:
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
	part.material_override = material
	add_child(part)
	return part