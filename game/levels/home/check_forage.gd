extends SceneTree

var passed := 0
var failed := 0
var player: LanternePlayer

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
	var forage := home.get_node_or_null("Forage") as LanterneForageSession
	if player == null or forage == null:
		push_error("La scène jouable ne contient pas le joueur et les ressources")
		quit(1)
		return
	var wood_first := forage.get_node("BranchArrival") as LanterneForageSpot
	var wood_second := forage.get_node("BranchHouse") as LanterneForageSpot
	var stone_first := forage.get_node("StoneBench") as LanterneForageSpot
	var ids: Dictionary[StringName, bool] = {}
	for child in forage.get_children():
		var spot := child as LanterneForageSpot
		if spot != null and spot.pickup_id != &"":
			ids[spot.pickup_id] = true
	verify(ids.size() == 7, "seven independent durable IDs")
	verify(forage.wood == 0 and forage.stone == 0 and forage.stock_label.text == "Bois  0     Pierre  0", "new game empty visible stock")
	await move_to(Vector3(0, 0, 0))
	verify(not forage.prompt_label.visible, "no prompt out of reach")
	await tap_f()
	verify(forage.wood == 0 and forage.stone == 0 and wood_first.visible, "F out of reach does not take anything")
	await move_to(wood_first.global_position + Vector3(0.26, 0, 0))
	verify(forage.target_at(player.global_position) == wood_first and forage.prompt_label.visible and forage.prompt_label.text.contains("Bois"), "approach shows the wood prompt")
	var capture_dir := OS.get_environment("LANTERNE_FORAGE_CAPTURE")
	if not capture_dir.is_empty() and DisplayServer.get_name() != "headless":
		verify(await capture(capture_dir.path_join("01-ramassage-invite.png")), "pickup prompt captured in game")
	await tap_f()
	verify(forage.wood == 1 and not wood_first.visible and forage.was_collected(wood_first.pickup_id), "F takes one wood and hides the branch")
	verify(forage.feedback_label.visible and forage.feedback_label.text == "+1 bois", "wood feedback visible")
	await tap_f()
	verify(forage.wood == 1 and forage.stone == 0, "F again at same spot has no effect")
	await move_to(wood_second.global_position + Vector3(0.26, 0, 0))
	await tap_f()
	await move_to(stone_first.global_position + Vector3(0.26, 0, 0))
	verify(forage.target_at(player.global_position) == stone_first and forage.prompt_label.text.contains("Pierre"), "approach shows the stone prompt")
	await tap_f()
	verify(not wood_second.visible and not stone_first.visible and forage.wood == 2 and forage.stone == 1, "two branches plus one stone produce 2 wood 1 stone")
	verify(forage.stock_label.text == "Bois  2     Pierre  1" and forage.feedback_label.text == "+1 pierre", "stock and stone feedback agree")
	verify(forage.get_node("BranchEast").visible and forage.get_node("StoneEntry").visible, "one branch and one stone remain in world")
	if not capture_dir.is_empty() and DisplayServer.get_name() != "headless":
		verify(await capture(capture_dir.path_join("02-stock.png")), "stock and confirmation captured in game")
	await reload()
	var fresh := current_scene.get_node("Forage") as LanterneForageSession
	verify(fresh.wood == 0 and fresh.stone == 0 and fresh.get_node("BranchArrival").visible, "a new game starts clear")
	print("FORAGE_RESULT %d/%d" % [passed, passed + failed])
	quit(0 if failed == 0 else 1)

func move_to(pos: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	var rig := current_scene.get_node("OrbitCamera") as LanterneOrbitCamera
	rig.snap_to_target(rig.initial_yaw)
	await physics_frame
	await physics_frame
	await physics_frame

func tap_f() -> void:
	var press := InputEventKey.new()
	press.keycode = KEY_F
	press.pressed = true
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	var release := InputEventKey.new()
	release.keycode = KEY_F
	Input.parse_input_event(release)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame

func reload() -> void:
	if reload_current_scene() == OK:
		await scene_changed

func capture(path: String) -> bool:
	for frame in range(6):
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	return shot != null and not shot.is_empty() and shot.save_png(path) == OK
