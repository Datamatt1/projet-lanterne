extends Node3D
## La parcelle est une instance éditable, sans modification de la scène de Théo.

@onready var player: LanternePlayer = $Player
@onready var rig: LanterneOrbitCamera = $OrbitCamera

func _ready() -> void:
	var preview: Camera3D = $Plot/PreviewCamera
	preview.current = false
	# Preserve the standalone diorama; only the playable composition opens the meadow.
	$Plot/Terrain/PaperBottom.hide()
	$Plot/Terrain/PaperEdge.hide()
	$Plot/Grove/PaperTree09.position = Vector3(5.25, 0, 2.62)
	var arrival: Marker3D = $Plot/Markers/ArrivalFromVillage
	player.global_position = arrival.global_position
	player.reset_physics_interpolation()
	rig.snap_to_target(rig.initial_yaw)
	rig.camera.make_current()

	var craft = preload("res://levels/home/craft/workbench.gd").new()
	craft.name = "CraftWorkbench"
	craft.player = player
	craft.forage = $Forage
	craft.bench = $Plot/Accessories/Workbench
	add_child(craft)

	var woodcut = preload("res://levels/home/woodcut/woodcut_session.gd").new()
	woodcut.name = "WoodcutSession"
	woodcut.player = player
	woodcut.forage = $Forage
	woodcut.craft = craft
	woodcut.parcel = self
	add_child(woodcut)
