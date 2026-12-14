extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func verify(condition: bool, subject: String) -> void:
	print(("PASS " if condition else "FAIL ") + subject)
	if condition:
		passed += 1
	else:
		failed += 1

func run() -> void:
	var scene := load("res://levels/b1/home_plot.tscn") as PackedScene
	verify(scene != null, "standalone scene loads")
	if scene == null:
		quit(1)
		return
	var plot := scene.instantiate() as Node3D
	root.add_child(plot)
	current_scene = plot
	await physics_frame
	await physics_frame
	verify(plot.has_node("House/Door") and plot.has_node("Accessories/Workbench"), "house and bench serialized")
	verify(plot.has_node("ExpansionPlot/ExpansionSign"), "annex reserved and labeled")
	var arrival := plot.get_node("Markers/ArrivalFromVillage") as Marker3D
	var exit := plot.get_node("Markers/ExitToVillage") as Marker3D
	verify(arrival.global_position.z < exit.global_position.z, "arrival inside the village exit")
	verify(arrival.global_position.distance_to(exit.global_position) > 0.5, "distinct A2 markers")
	verify(plot.get_node("PreviewCamera") == root.get_camera_3d(), "standalone camera active")
	var state := plot.get_world_3d().direct_space_state
	var house := state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-3.85, 3.5, -1.3), Vector3(-3.85, -0.5, -1.3)))
	verify(not house.is_empty() and str(house.collider.get_path()).contains("HouseBlock"), "house has a collision body")
	var access := state.intersect_ray(PhysicsRayQueryParameters3D.create(arrival.global_position + Vector3.UP, arrival.global_position - Vector3.UP))
	verify(not access.is_empty() and str(access.collider.get_path()).contains("TerrainFloor"), "arrival unblocked with ground")
	var crate := plot.get_node("Accessories/WoodCrate0") as Node3D
	var old_pos := crate.position
	verify(crate.owner == plot, "crate is an owned, editable scene node")
	crate.position += Vector3(0.32, 0, 0.18)
	verify(crate.position.distance_to(old_pos) > 0.3, "crate can be moved without rebuilding")
	crate.position = old_pos
	var file := OS.get_environment("LANTERNE_B1_CAPTURE")
	if not file.is_empty() and DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		verify(shot != null and not shot.is_empty() and shot.save_png(file) == OK, "actual graphical capture")
	print("B1_RESULT %d/%d" % [passed, passed+failed])
	quit(1 if failed>0 else 0)
