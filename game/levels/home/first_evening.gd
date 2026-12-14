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

	var door: Node3D = $Plot/House/Door
	var transit = preload("res://levels/home/interior/cottage_transit.gd").new()
	transit.name = "CottageTransit"
	transit.player = player
	transit.rig = rig
	transit.forage = $Forage
	transit.craft = craft
	transit.exterior_title = $UI/Tip/Text/Title
	transit.entrance = door.global_position + Vector3(0, -0.61, 0.50)
	transit.return_point = door.global_position + Vector3(0, -0.62, 1.57)
	add_child(transit)

	var exit = preload("res://levels/home/river/river_transit.gd").new()
	exit.name = "RiverTransit"
	exit.player = player
	exit.rig = rig
	exit.forage = $Forage
	exit.craft = craft
	exit.cabin = transit
	exit.outside_title = $UI/Tip/Text/Title
	exit.entrance = $EastTrail/TrailEnd
	add_child(exit)

	var fishing = preload("res://levels/home/river/fishing/fishing_spot.gd").new()
	fishing.name = "FishingSpot"
	fishing.player = player
	fishing.transit = exit
	fishing.forage = $Forage
	add_child(fishing)

	var inventory = preload("res://levels/home/inventory/inventory_ui.gd").new()
	inventory.name = "InventoryUI"
	inventory.player = player
	inventory.forage = $Forage
	inventory.cabin = transit
	inventory.craft = craft
	inventory.fishing = fishing
	add_child(inventory)

	var decor = preload("res://levels/home/decoration/decoration_session.gd").new()
	decor.name = "Decoration"
	decor.home = self
	decor.player = player
	add_child(decor)
	craft.decoration = decor

	var shelter = preload("res://levels/home/appentis/appentis_session.gd").new()
	shelter.name = "ExpansionSession"
	shelter.home = self
	add_child(shelter)
	craft.expansion = shelter

	# Godot acceptance scripts use a separate SceneTree. No real profile is loaded in those tests.
	if get_tree().get_script() == null and "--lanterne-no-profile" not in OS.get_cmdline_user_args():
		enable_profile(preload("res://save/home_profile.gd").DEFAULT_DIR)

func enable_profile(path: String) -> Node:
	var persistence = preload("res://save/home_profile.gd").new()
	persistence.name = "HomeProfile"
	add_child(persistence)
	var resumed: bool = persistence.begin(path, $Forage, $WoodcutSession, $FishingSpot, $CraftWorkbench, $InventoryUI, $Decoration, $ExpansionSession)
	if resumed:
		player.global_position = $CottageTransit.return_point
		player.reset_physics_interpolation()
		rig.snap_to_target(rig.initial_yaw)
	return persistence
