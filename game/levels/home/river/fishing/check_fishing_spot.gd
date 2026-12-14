extends SceneTree

var passed := 0
var failed := 0
var player: LanternePlayer
var rig: LanterneOrbitCamera
const KEYS: Array[StringName] = [&"lanterne_left", &"lanterne_right", &"lanterne_forward", &"lanterne_back"]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene"))) != OK:
		quit(1)
		return
	await scene_changed
	var home := current_scene
	player = home.get_node("Player")
	rig = home.get_node("OrbitCamera")
	var forage: LanterneForageSession = home.get_node("Forage")
	var craft = home.get_node("CraftWorkbench")
	var transit = home.get_node("RiverTransit")
	var cabin = home.get_node("CottageTransit")
	var fish = home.get_node("FishingSpot")
	var phase = fish.Cast.Phase
	var initial_player := player.get_instance_id()
	var initial_forage := forage.get_instance_id()
	var initial_craft: int = craft.get_instance_id()
	var initial_camera := rig.camera.get_instance_id()
	await tap()
	verify(not transit.on_bank, "F hors de portée ne change pas de carte")
	forage.set_stock(Vector2i(3, 2))
	forage.inventory.exchange({}, {&"rod": 1})
	verify(await walk(Vector3(3.35, 0.02, 0.75)), "depuis l’arrivée, marche vers l’établi")
	verify(await walk(craft.bench.global_position + Vector3(0, 0.02, 0.88)), "approche physique de l’établi")
	await tap()
	var opened: bool = craft.panel.visible
	craft.craft_button.pressed.emit()
	craft.equip_button.pressed.emit()
	craft.close_button.pressed.emit()
	verify(opened and craft.recipe.equipped and forage.wood == 1 and forage.stone == 1, "hache réellement fabriquée et stock non vide")
	verify(await walk(Vector3(4.10, 0, 0.62)), "depuis l’établi, rejoint le sentier est")
	for trip in range(5):
		verify(await walk(transit.entrance.global_position + Vector3(-0.25, 0, 0)), "approche de l’entrée est %d" % (trip + 1))
		if trip == 2:
			rig.yaw_goal = 0.17
			rig.size_goal = 9.5
			await frames(9)
		var prev_yaw := rig.yaw_goal
		var prev_zoom := rig.size_goal
		verify(transit.prompt.visible and transit.prompt.text.contains("berge"), "invite affichée depuis le sentier %d" % (trip + 1))
		await tap()
		verify(transit.on_bank and transit.heading.visible and not transit.outside_title.visible, "nouvelle carte visible %d" % (trip + 1))
		verify(rig.camera.get_instance_id() == initial_camera and is_equal_approx(rig.size_goal, transit.RIVER_ZOOM), "même caméra et cadrage berge %d" % (trip + 1))
		await tap()
		verify(transit.on_bank and not transit.prompt.visible, "l’arrivée ne retraverse pas %d" % (trip + 1))
		if trip == 0:
			var o: Vector3 = transit.river.global_position
			verify(await walk(o + Vector3(-3.55, 0, 1.65)), "rejoint le pont depuis le chemin")
			await shot("01-berge-depuis-le-pont.png")
			verify(await walk(o + Vector3(-3.50, 0, -0.75)), "rejoint la rive hors du pont")
			var crossed_water := await walk(o + Vector3(0.0, 0, -0.75), 76)
			verify(not crossed_water and player.global_position.x - o.x < -1.9 and player.is_on_floor(), "les berges stoppent le joueur hors du pont")
			verify(await walk(o + Vector3(-3.48, 0, 1.65)), "retour à l’entrée du pont")
			verify(await walk(o + Vector3(3.40, 0, 1.65), 230), "pont traversé dans le sens aller")
			verify(player.is_on_floor(), "traversée portée par le pont")
			verify(await walk(o + Vector3(4.95, 0, 1.62)), "sortie de pont accessible")
			verify(await walk(transit.river.fishing_view.global_position), "pointe des Roseaux accessible à pied")
			var bank: Node3D = transit.river
			var landing := bank.to_local(fish.to_global(fish.water))
			var left_edge: Vector3 = bank.water_point(landing.z, 0.0)
			var right_edge: Vector3 = bank.water_point(landing.z, 1.0)
			verify(landing.x - left_edge.x > 0.65 and right_edge.x - landing.x > 0.65 and is_equal_approx(landing.y, bank.WATER_Y), "bouchon et ondulation entièrement sur l’eau, loin des rives")
			verify(fish.label.visible and fish.label.text.contains("canne") and not transit.prompt.visible, "invite de pêche distincte du retour")
			await tap()
			verify(fish.cast.phase == phase.WAITING and fish.float_body.visible, "F lance et rend le bouchon visible")
			for i in range(195):
				if fish.cast.phase == phase.BITE:
					break
				await frames(1)
			verify(fish.cast.phase == phase.BITE and fish.label.text.contains("mord"), "touche perceptible à l’écran")
			verify(fish.float_body.visible and fish.halo.visible and fish.line.visible and absf(fish.halo.global_position.x - fish.float_body.global_position.x) < 0.002, "bouchon, ligne et onde visibles pendant la touche")
			await shot("00-touche-au-milieu-de-leau.png")
			await tap()
			await win_fight(fish)
			verify(fish.cast.phase == phase.CAUGHT and fish.cast.fish_count == 1, "une prise créditée exactement une fois")
			await tap()
			verify(fish.gesture.reeling and fish.cast.phase == phase.CAUGHT and fish.cast.fish_count == 1, "F pendant la remontee ne relance pas")
			for _frame in 90:
				if not fish.gesture.reeling and not fish.pending_reveal:
					break
				await frames(1)
			verify(not fish.gesture.reeling and not fish.pending_reveal and fish.catch_card.visible and fish.catch_card.get("_fish_name") == "Gardon", "le carnet apparait a la fin de la remontee")
			await shot("01-premier-gardon.png")
			await tap()
			verify(fish.cast.phase == phase.WAITING and fish.cast.fish_count == 1, "lancer suivant sans duplication")
			await tap()
			verify(fish.cast.phase == phase.ESCAPED and not fish.float_body.visible, "F annule pendant l’attente")
			await tap()
			await frames(288)
			verify(fish.cast.phase == phase.ESCAPED and fish.cast.fish_count == 1, "hors délai le poisson s’échappe")
			await tap()
			verify(await walk(o + Vector3(5.2, 0, -0.5)), "sortie physique de la zone")
			verify(fish.cast.phase == phase.IDLE and not fish.label.visible and not fish.float_body.visible, "éloignement range la canne et ferme l’invite")
			await tap()
			verify(transit.on_bank and fish.cast.phase == phase.IDLE, "F hors zone n’invoque ni canne ni retour")
			verify(await walk(o + Vector3(5.2, 0, 1.36)), "la rive ne coince pas lors du retour")
			verify(await walk(o + Vector3(5.5, 0, 3.35)), "amorce du détour accessible")
			verify(await walk(transit.river.willow_detour.global_position), "détour au pied du grand saule")
			verify(await walk(o + Vector3(8.09, 0, 3.8)), "boucle latérale praticable")
			verify(await walk(o + Vector3(7.7, 0, 1.55)), "la boucle rejoint le sentier")
			verify(await walk(o + Vector3(3.38, 0, 1.65)), "retrouve le pont après la boucle")
			verify(await walk(o + Vector3(-3.52, 0, 1.65), 230), "pont traversé dans le sens retour")
			verify(await walk(o + Vector3(-5.1, 0, 2.80)), "retrouve le chemin vers la parcelle")
		verify(await walk(transit.river.return_marker.global_position), "retour gagnable à pied %d" % (trip + 1))
		await tap()
		verify(not transit.on_bank and not transit.heading.visible and transit.outside_title.visible, "retour à la parcelle par F %d" % (trip + 1))
		verify(is_zero_approx(angle_difference(rig.yaw_goal, prev_yaw)) and is_equal_approx(rig.size_goal, prev_zoom), "caméra retrouvée %d" % (trip + 1))
		verify(player.get_instance_id() == initial_player and craft.get_instance_id() == initial_craft and forage.get_instance_id() == initial_forage and craft.recipe.equipped and forage.wood == 1 and forage.stone == 1, "même stock, même hache, même session %d" % (trip + 1))
		await tap()
		verify(not transit.on_bank, "pas de rebond au retour %d" % (trip + 1))
	verify(await walk(Vector3(3.95, 0, 0.85)), "retour dans la parcelle par le chemin")
	verify(await walk(Vector3(2.04, 0, 1.15)), "retrouve l’accès du foyer")
	verify(await walk(cabin.entrance + Vector3(0, 0.02, 0.18)), "approche de la porte du foyer")
	await tap()
	verify(cabin.inside and not transit.on_bank and forage.wood == 1 and craft.recipe.equipped, "foyer et stock toujours opérationnels")
	verify(fish.cast.fish_count == 1 and not fish.label.visible, "prise présente en session jusqu’au foyer")
	print("FIRST_FISHING %d/%d" % [passed, passed+failed])
	quit(0 if failed == 0 else 1)

func walk(goal: Vector3, limit: int = 155) -> bool:
	for i in range(limit):
		var delta := goal - player.global_position
		delta.y = 0
		if delta.length() < 0.13:
			clear_move()
			await frames(2)
			return true
		var basis := rig.camera.global_basis
		var right := Vector3(basis.x.x, 0, basis.x.z).normalized()
		var back := Vector3(basis.z.x, 0, basis.z.z).normalized()
		var speed := minf(1.0, delta.length() * 2.9)
		var input := Vector2(delta.normalized().dot(right), delta.normalized().dot(back)) * speed
		clear_move()
		if input.x < -0.02: Input.action_press(KEYS[0], -input.x)
		if input.x > 0.02: Input.action_press(KEYS[1], input.x)
		if input.y < -0.02: Input.action_press(KEYS[2], -input.y)
		if input.y > 0.02: Input.action_press(KEYS[3], input.y)
		await physics_frame
	clear_move()
	print("POSITION actuelle %s ciblée %s" % [player.global_position, goal])
	return false

func clear_move() -> void:
	for key: StringName in KEYS:
		Input.action_release(key)

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame

func tap() -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_F
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await frames(3)

func shot(file: String) -> void:
	var dir := OS.get_environment("LANTERNE_RIVER_CAPTURE")
	if dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	await frames(8)
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	verify(pic != null and not pic.is_empty() and pic.save_png(dir.path_join(file)) == OK, "capture au cadrage joueur " + file)

func verify(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok: passed += 1
	else: failed += 1


func win_fight(fishing: Node) -> void:
	var held := true
	for i in range(1080):
		if fishing.cast.phase != fishing.Cast.Phase.FIGHT:
			break
		if fishing.fight.tension > .57: held = false
		elif fishing.fight.tension < .43: held = true
		if held: Input.action_press(&"lanterne_interact")
		else: Input.action_release(&"lanterne_interact")
		await frames(1)
	Input.action_release(&"lanterne_interact")
