extends Node3D
## Décor autonome : la lueur n'a aucun effet sur la sauvegarde ni la collision.
@export var lit := true

func _ready() -> void:
	var iron := _material(Color("#293136"), 0.6)
	var brass := _material(Color("#a47943"), 0.4)
	var flame := _material(Color("#ffc678"), 0.0, lit)
	_cylinder("Socle", 0.15, 0.18, 0.075, Vector3(0, 0.04, 0), iron)
	_cylinder("Fût", 0.033, 0.043, 0.35, Vector3(0, 0.23, 0), iron)
	_cylinder("Coupe basse", 0.124, 0.088, 0.065, Vector3(0, 0.425, 0), brass)
	_cylinder("Coiffe", 0.07, 0.152, 0.085, Vector3(0, 0.70, 0), iron)
	_cylinder("Bouton de coiffe", 0.026, 0.026, 0.044, Vector3(0, 0.76, 0), brass)
	_cylinder("Flamme", 0.012, 0.040, 0.115, Vector3(0, 0.53, 0), flame)
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		_cylinder("Montant %d" % i, 0.012, 0.015, 0.23,
			Vector3(cos(angle) * 0.108, 0.555, sin(angle) * 0.108), iron)
	# La plaque à l'avant et les patins donnent un sens au quart de tour.
	_box("Patin gauche", Vector3(0.055, 0.045, 0.26), Vector3(-0.117, 0.033, 0), iron)
	_box("Patin droit", Vector3(0.055, 0.045, 0.26), Vector3(0.117, 0.033, 0), iron)
	_box("Écusson avant", Vector3(0.098, 0.044, 0.021), Vector3(0, 0.70, 0.10), brass)
	var light := OmniLight3D.new()
	light.name = "Halo"
	light.position.y = 0.55
	light.light_color = Color("#ffb965")
	light.light_energy = 0.75 if lit else 0.0
	light.omni_range = 2.8
	add_child(light)

func _material(color: Color, metallic: float, emissive := false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = 0.50
	material.emission_enabled = emissive
	if emissive:
		material.emission = color
		material.emission_energy_multiplier = 1.6
	return material

func _cylinder(label: String, top: float, bottom: float, height: float, at: Vector3,
		material: StandardMaterial3D) -> void:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 0
	part.mesh = mesh
	part.material_override = material
	part.position = at
	add_child(part)


func _box(label: String, size: Vector3, at: Vector3, material: StandardMaterial3D) -> void:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.material_override = material
	part.position = at
	add_child(part)
