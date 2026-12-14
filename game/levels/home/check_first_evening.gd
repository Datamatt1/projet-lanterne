extends SceneTree

var passed := 0
var failed := 0
var player: LanternePlayer
var rig: LanterneOrbitCamera
const MOVE_ACTIONS := [&"lanterne_left", &"lanterne_right", &"lanterne_forward", &"lanterne_back"]

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1

func run() -> void:
	var start := str(ProjectSettings.get_setting("application/run/main_scene"))
	if change_scene_to_file(start) != OK:
		quit(1)
		return
	await scene_changed
	var home := current_scene
	player = home.get_node_or_null("Player") as LanternePlayer
	rig = home.get_node_or_null("OrbitCamera") as LanterneOrbitCamera
	verify(player != null and rig != null, "normal game entry has player and orbit rig")
	if player == null or rig == null:
		quit(1)
		return
	var arrival: Marker3D = home.get_node("Plot/Markers/ArrivalFromVillage")
	verify(player.global_position.distance_to(arrival.global_position) < 0.15, "player spawns at plot arrival")
	verify(root.get_camera_3d() == rig.camera and not home.get_node("Plot/PreviewCamera").current, "only player camera controls the viewport")
	verify(player.steering_camera == rig.camera and rig.target == player, "camera-relative controls")
	verify(home.has_node("Plot/House/Door") and home.has_node("Plot/Accessories/Workbench"), "house and bench present")
	verify(home.get_node("PlotTrees").get_child_count() == 3, "three colliding plot trees")
	verify(home.has_node("EastTrailSign/FrontLabel") and home.has_node("EastTrail/TrailEnd"), "marked east path")
	var capture_dir := OS.get_environment("LANTERNE_PARCEL_CAPTURE")
	if not capture_dir.is_empty() and DisplayServer.get_name() != "headless":
		verify(await capture(capture_dir.path_join("01-arrivee.png")), "arrival graphical capture")
	var reached := await walk_to(Vector2(1.0, 3.72))
	var next := await walk_to(Vector2(-3.85, 1.48))
	verify(reached and next, "walk from arrival to house")
	await push(Vector2(0, -1), 35)
	verify(player.global_position.z > 0.26 and player.global_position.z < 0.75, "house blocks actual movement")
	reached = await walk_to(Vector2(-2.0, 1.75))
	next = await walk_to(Vector2(0.1, 2.0))
	var bench := await walk_to(Vector2(3.35, -0.26))
	verify(reached and next and bench, "walk around house to bench")
	var yaw_start := rig.yaw_goal
	var zoom_start := rig.size_goal
	Input.action_press(&"lanterne_orbit_right")
	Input.action_press(&"lanterne_zoom_in")
	await process_frame
	await process_frame
	Input.action_release(&"lanterne_orbit_right")
	Input.action_release(&"lanterne_zoom_in")
	verify(rig.yaw_goal > yaw_start + 0.5 and rig.size_goal < zoom_start, "orbit and zoom respond")
	reached = await walk_to(Vector2(4.4, 1.08))
	next = await walk_to(Vector2(6.52, 1.35))
	verify(reached and next, "east trail walkable after pivot and zoom")
	await push(Vector2(1, 0), 30)
	verify(player.global_position.x > 6.35 and player.global_position.x < 6.94 and player.is_on_floor(), "east edge stops player without falling")
	rig.snap_to_target(rig.initial_yaw)
	if not capture_dir.is_empty() and DisplayServer.get_name() != "headless":
		verify(await capture(capture_dir.path_join("02-sentier-est.png")), "east trail graphical capture")
	print("PARCEL_RESULT %d/%d" % [passed, passed + failed])
	quit(0 if failed == 0 else 1)

func world_xy() -> Vector2:
	return Vector2(player.global_position.x, player.global_position.z)

func set_direction(direction: Vector2) -> void:
	var right := rig.camera.global_basis.x
	var back := rig.camera.global_basis.z
	var camera_right := Vector2(right.x, right.z).normalized()
	var camera_back := Vector2(back.x, back.z).normalized()
	var x := direction.dot(camera_right)
	var y := direction.dot(camera_back)
	var strengths := [maxf(0, -x), maxf(0, x), maxf(0, -y), maxf(0, y)]
	for i in range(4):
		if strengths[i] > 0.01:
			Input.action_press(MOVE_ACTIONS[i], strengths[i])
		else:
			Input.action_release(MOVE_ACTIONS[i])

func release_move() -> void:
	for action in MOVE_ACTIONS:
		Input.action_release(action)

func walk_to(destination: Vector2) -> bool:
	for frame in range(250):
		var difference := destination - world_xy()
		if difference.length() <= 0.23:
			release_move()
			return true
		set_direction(difference.normalized())
		await physics_frame
	release_move()
	print("Blocked while aiming for %s; player at %s" % [destination, world_xy()])
	return false

func push(direction: Vector2, frames: int) -> void:
	for frame in range(frames):
		set_direction(direction)
		await physics_frame
	release_move()

func capture(path: String) -> bool:
	for frame in range(6):
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	return shot != null and not shot.is_empty() and shot.save_png(path) == OK
