extends SceneTree

var passed := 0
var failed := 0
var player: LanternePlayer

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene"))) != OK:
		quit(1)
		return
	await scene_changed
	var craft = current_scene.get_node("CraftWorkbench")
	var cut = current_scene.get_node("WoodcutSession")
	var forage := current_scene.get_node("Forage") as LanterneForageSession
	player = current_scene.get_node("Player")
	var east = cut.get_node("EastWillow")
	var north = cut.get_node("NorthWillow")
	check(east.tree_id != north.tree_id and not east.chopped and not north.chopped, "deux arbres actifs et identifiants distincts")
	var near_east := Vector3(east.global_position.x - 0.75, 0, east.global_position.z)
	await move_player(near_east)
	check(cut.target() == east and cut.prompt.text.contains("hache"), "invite lisible sans outil")
	await tap()
	check(east.hits == 0 and forage.wood == 0, "F sans hache ne coupe pas")
	for name in ["BranchArrival", "BranchHouse", "StoneBench"]:
		var spot := forage.get_node(name) as Node3D
		await move_player(spot.global_position + Vector3(0.26, 0, 0))
		await tap()
	check(forage.wood == 2 and forage.stone == 1, "stock obtenu par ramassage")
	await move_player(craft.bench.global_position + Vector3(0, 0, 0.88))
	await tap()
	check(craft.panel.visible, "établi accessible sans coupe")
	craft.craft_button.pressed.emit()
	craft.equip_button.pressed.emit()
	craft.close_button.pressed.emit()
	check(craft.recipe.equipped and forage.wood == 0 and forage.stone == 0, "recette puis équipement")
	await move_player(Vector3(0, 0, 0))
	await tap()
	check(east.hits == 0 and north.hits == 0, "aucun impact à distance")
	await move_player(near_east)
	await tap()
	check(east.hits == 1 and forage.wood == 0, "un premier coup sans bois")
	await tap()
	check(east.hits == 1, "l’anti-double appui reste actif dans le jeu")
	await create_timer(0.42).timeout
	await tap()
	check(east.hits == 2 and forage.wood == 0, "deux coups sans bois")
	await create_timer(0.42).timeout
	await tap()
	check(east.chopped and north.hits == 0 and forage.wood == 3, "trois coups, trois bois, autre arbre intact")
	await create_timer(0.95).timeout
	await tap()
	check(east.stump.visible and not east.crown.visible and forage.wood == 3, "souche persistante et pas de butin dupliqué")
	var dir := OS.get_environment("LANTERNE_WOODCUT_CAPTURE")
	if not dir.is_empty() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		check(shot != null and not shot.is_empty() and shot.save_png(dir.path_join("01-souche.png")) == OK, "capture de la souche dans la parcelle")
	var near_north := Vector3(north.global_position.x, 0, north.global_position.z + 0.8)
	await move_player(near_north)
	await tap()
	check(north.hits == 1 and forage.wood == 3, "le second arbre fonctionne indépendamment")
	await create_timer(0.42).timeout
	print("WOODCUT_RESULT %d/%d" % [passed, passed + failed])
	quit(0 if failed == 0 else 1)

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1

func move_player(pos: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	var rig := current_scene.get_node("OrbitCamera") as LanterneOrbitCamera
	rig.snap_to_target(rig.initial_yaw)
	for frame in range(4):
		await physics_frame

func tap() -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_F
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await physics_frame
		await physics_frame