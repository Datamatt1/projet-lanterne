extends SceneTree

const Transit = preload("res://levels/home/interior/cottage_transit.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene"))) != OK:
		quit(1)
		return
	await scene_changed
	var home := current_scene
	var player := home.get_node("Player") as LanternePlayer
	var rig := home.get_node("OrbitCamera") as LanterneOrbitCamera
	var forage := home.get_node("Forage") as LanterneForageSession
	var craft = home.get_node("CraftWorkbench")
	var transit = home.get_node("CottageTransit")
	var original_player := player.get_instance_id()
	var original_forage := forage.get_instance_id()
	var original_craft := craft.get_instance_id()
	await tap()
	check(not transit.inside, "F hors de portée ne change pas de zone")
	forage.set_stock(Vector2i(3, 2))
	await move_player(player, craft.bench.global_position + Vector3(0, 0, 0.88))
	await tap()
	craft.craft_button.pressed.emit()
	craft.equip_button.pressed.emit()
	craft.close_button.pressed.emit()
	check(craft.recipe.equipped and forage.wood == 1 and forage.stone == 1, "hache équipée et stock de départ non vide")
	await move_player(player, transit.entrance + Vector3(0, 0.02, 0.18))
	check(transit.prompt.visible and transit.prompt.text.contains("Entrer"), "invite visible près de la porte")
	craft.panel.show()
	await tap()
	check(not transit.inside and not transit.prompt.visible, "Panneau ouvert : F ne change pas de zone")
	craft.panel.hide()
	var east = home.get_node("WoodcutSession/EastWillow")
	var north = home.get_node("WoodcutSession/NorthWillow")
	await move_player(player, Vector3(east.global_position.x - 0.75, 0, east.global_position.z))
	for hit in range(3):
		await tap()
		await create_timer(0.44).timeout
	await create_timer(0.95).timeout
	check(east.chopped and east.stump.visible and north.hits == 0 and forage.wood == 4, "Recolte et souche avant le foyer")
	for trip in range(5):
		await move_player(player, transit.entrance + Vector3(0, 0.02, 0.18))
		rig.size_goal = 8.6 if trip == 2 else 10.3
		var expected_yaw := -0.75 if trip == 2 else 0.36
		rig.yaw_goal = expected_yaw
		await tap()
		check(transit.inside and transit.heading.visible and not transit.exterior_title.visible and player.global_position.distance_to(transit.room.arrival.global_position) < 0.24, "entrée et caméra %d" % (trip + 1))
		check(is_equal_approx(rig.size_goal, Transit.INTERIOR_ZOOM) and is_equal_approx(rig.camera.size, Transit.INTERIOR_ZOOM), "cadrage du foyer %d" % (trip + 1))
		check(not transit.prompt.visible and root.get_camera_3d() == rig.camera, "pas de rebond au point d’arrivée %d" % (trip + 1))
		var dir := OS.get_environment("LANTERNE_TRANSIT_CAPTURE")
		if trip == 0 and not dir.is_empty() and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			check(shot != null and not shot.is_empty() and shot.save_png(dir.path_join("02-foyer-joueur.png")) == OK, "rendu du personnage dans le foyer")
		await move_player(player, transit.room.exit_marker.global_position - Vector3(0, -0.04, 0.2))
		await tap()
		check(not transit.inside and player.global_position.distance_to(transit.return_point) < 0.26, "retour au seuil extérieur %d" % (trip + 1))
		check(not transit.heading.visible and transit.exterior_title.visible and is_zero_approx(angle_difference(rig.yaw_goal, expected_yaw)), "cap caméra restauré et titre intérieur masqué %d" % (trip + 1))
		check(forage.get_instance_id() == original_forage and craft.get_instance_id() == original_craft, "modules de stock et établi non recréés %d" % (trip + 1))
		if trip == 2:
			check(is_equal_approx(rig.size_goal, 8.6), "zoom extérieur conservé")
		check(east.chopped and east.stump.visible and north.hits == 0 and forage.wood == 4 and forage.stone == 1 and craft.recipe.equipped and player.get_instance_id() == original_player, "même personnage, stock et hache %d" % (trip + 1))
	print("COTTAGE_TRANSIT %d/%d" % [passed, passed + failed])
	quit(0 if failed == 0 else 1)

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1

func move_player(player: LanternePlayer, pos: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	for i in range(4):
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