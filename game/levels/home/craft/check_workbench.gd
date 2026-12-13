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
	var forage := current_scene.get_node("Forage") as LanterneForageSession
	player = current_scene.get_node("Player")
	var work_position: Vector3 = craft.bench.global_position + Vector3(0, 0, 0.88)
	await put_player(work_position)
	check(craft.prompt.visible and not craft.panel.visible, "invite d’établi à portée")
	await tap(KEY_F)
	check(craft.panel.visible and player.controls_suspended, "F ouvre l’établi et suspend le déplacement")
	check(craft.craft_button.disabled and craft.guidance.text.contains("bois"), "coût et manque expliqués")
	craft.craft_button.pressed.emit()
	check(forage.wood == 0 and not craft.recipe.crafted, "un bouton désactivé ne crée rien")
	await tap(KEY_ESCAPE)
	check(not craft.panel.visible and not player.controls_suspended, "Échap rend les commandes")
	var move_origin := player.global_position
	Input.action_press(&"lanterne_forward")
	for frame in range(5):
		await physics_frame
	Input.action_release(&"lanterne_forward")
	check(player.global_position.distance_to(move_origin) > 0.08, "déplacement effectif après fermeture")
	for name in ["BranchArrival", "BranchHouse", "StoneBench"]:
		var spot := forage.get_node(name) as Node3D
		await put_player(spot.global_position + Vector3(0.26, 0, 0))
		await tap(KEY_F)
	check(forage.wood == 2 and forage.stone == 1 and not craft.panel.visible, "trois prises réelles sans ouverture simultanée")
	await put_player(work_position)
	await tap(KEY_F)
	check(craft.panel.visible and not craft.craft_button.disabled, "la recette devient disponible")
	var dir := OS.get_environment("LANTERNE_CRAFT_CAPTURE")
	var graphical := not dir.is_empty() and DisplayServer.get_name() != "headless"
	if graphical:
		check(await capture(dir.path_join("01-etabli.png")), "capture du panneau")
	craft.craft_button.pressed.emit()
	check(forage.wood == 0 and forage.stone == 0 and craft.recipe.crafted, "transfert unique du stock à la recette")
	check(forage.stock_label.text == "Bois  0     Pierre  0", "compteur de jeu synchronisé")
	craft.craft_button.pressed.emit()
	check(craft.craft_button.disabled and forage.wood == 0 and forage.stone == 0, "double activation sans débit")
	craft.equip_button.pressed.emit()
	check(craft.recipe.equipped and craft.axe.visible and craft.axe.get_parent() == player.silhouette, "accessoire visible sur le joueur")
	craft.close_button.pressed.emit()
	check(not craft.panel.visible and not player.controls_suspended and craft.axe.visible, "la hache reste visible après fermeture")
	if graphical:
		check(await capture(dir.path_join("02-hache-portee.png")), "capture de l’équipement")
	await tap(KEY_F)
	craft.equip_button.pressed.emit()
	check(not craft.recipe.equipped and not craft.axe.visible, "rangement masque l’accessoire")
	print("WORKBENCH_RESULT %d/%d" % [passed, passed + failed])
	quit(0 if failed == 0 else 1)

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1

func put_player(pos: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	var rig := current_scene.get_node("OrbitCamera") as LanterneOrbitCamera
	rig.snap_to_target(rig.initial_yaw)
	for frame in range(4):
		await physics_frame

func tap(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await physics_frame
		await physics_frame

func capture(path: String) -> bool:
	for frame in range(5):
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	return shot != null and not shot.is_empty() and shot.save_png(path) == OK