extends SceneTree

const Room = preload("res://levels/home/interior/cottage_room.tscn")
var passed := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	var stage := Environment.new()
	stage.background_mode = Environment.BG_COLOR
	stage.background_color = Color("#283c48")
	stage.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	stage.ambient_light_color = Color("#bed4e0")
	stage.ambient_light_energy = 0.70
	env.environment = stage
	world.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-49, -42, 0)
	key.light_color = Color("#cab6a0")
	key.light_energy = 0.76
	key.shadow_enabled = true
	world.add_child(key)
	var room = Room.instantiate()
	world.add_child(room)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.global_position = Vector3(6, 8.3, 10.1)
	camera.look_at(Vector3(0, 0.46, 0))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 10.1
	camera.make_current()
	for i in range(4):
		await physics_frame
	check(room.bed != null and room.bed.get_child_count() >= 12, "lit habillé")
	check(room.table != null and room.table.get_child_count() >= 8, "table et accessoires")
	check(room.chest != null and room.chest.get_child_count() >= 6, "coffre décoratif")
	check(room.window != null and room.window.get_child_count() >= 7, "fenêtre à meneaux")
	check(room.light.light_energy > 1.0 and room.light.shadow_enabled, "lumière chaude")
	check(room.arrival.global_position.distance_to(room.exit_marker.global_position) > 1.0, "repères distincts")
	var space := root.world_3d.direct_space_state
	var floor := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 1.0, 1.1), Vector3(0, -1.0, 1.1)))
	check(not floor.is_empty() and floor.position.y < 0.03 and floor.position.y > -0.10, "plancher sous le point d’arrivée")
	var wall := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 0.5, 2.7), Vector3(0, 0.5, 3.4)))
	check(not wall.is_empty(), "limite du seuil")
	var table := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(1.24, 1.7, -1.82), Vector3(1.24, 0, -1.82)))
	check(not table.is_empty() and table.position.y > 0.8, "table solide")
	var dir := OS.get_environment("LANTERNE_INTERIOR_CAPTURE")
	if not dir.is_empty() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		check(shot != null and not shot.is_empty() and shot.save_png(dir.path_join("01-foyer-maquette.png")) == OK, "rendu graphique de la maquette")
	print("COTTAGE_ASSET %d/%d" % [passed, passed + failed])
	quit(0 if failed == 0 else 1)

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1