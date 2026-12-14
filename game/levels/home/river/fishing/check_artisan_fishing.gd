extends SceneTree
const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
const BAG := Ledger.Storage.BAG
const CHEST := Ledger.Storage.CHEST
var total := 0
var failed := 0
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var dir := OS.get_environment("LANTERNE_TEST_PROFILE_DIR").simplify_path()
	if not dir.is_absolute_path() or not dir.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(dir):
		quit(3)
		return
	if change_scene_to_file("res://levels/home/first_evening.tscn") != OK:
		quit(2)
		return
	await scene_changed
	var game := current_scene
	var player := game.get_node("Player") as LanternePlayer
	var forage := game.get_node("Forage") as LanterneForageSession
	var craft := game.get_node("CraftWorkbench")
	var river := game.get_node("RiverTransit")
	var fish := game.get_node("FishingSpot")
	var ledger := forage.inventory
	var profile: Node = game.enable_profile(dir)
	if OS.get_environment("LANTERNE_TEST_MODE") == "read":
		verify(profile.last_status == "main" and profile.snapshot().version == 2, "relance lit vraiment V2")
		verify(ledger.count(CHEST,&"rod") == 1 and ledger.count(CHEST,&"gardon") == 1 and ledger.count(BAG,&"rod") == 0, "canne et gardon dans les bonnes cases")
		verify(ledger.snapshot(CHEST)[4].item == &"rod" and ledger.snapshot(CHEST)[7].item == &"gardon", "cases exactes")
		verify(forage.was_collected(&"home.fibre.1") and not forage.get_node("Fibre1").visible, "roseau reste ramasse")
		verify(fish.cast.phase == fish.Cast.Phase.IDLE and not fish.fight.state == fish.Fight.State.FIGHT and not fish.catch_card.visible, "defi et carte non restaures")
	else:
		var b := forage.get_node("BranchArrival") as Node3D
		player.global_position = b.global_position
		forage._collect(player)
		verify(ledger.count(BAG,&"wood") == 1 and profile.store.load_profile().profile.version == 1, "premier ramassage ecrit V1")
		river.on_bank = true
		player.global_position = fish.marker.global_position
		fish.interact()
		verify(fish.cast.phase == fish.Cast.Phase.IDLE, "pas de canne gratuite")
		river.on_bank = false
		var reed := forage.get_node("Fibre1") as Node3D
		player.global_position = reed.global_position
		forage._collect(player)
		var fresh: Dictionary = profile.store.load_profile()
		verify(ledger.count(BAG,&"fibre") == 1 and not reed.visible and fresh.profile.version == 2, "fibre ramassee et migration V2")
		verify(fresh.profile.collected.has("home.wood.arrival"), "ancien ramassage conserve")
		player.global_position = craft.bench.global_position + Vector3(0,0,.70)
		craft._open_if_near()
		await shot("Atelier_Canne.png")
		craft._craft_rod()
		craft._craft_rod()
		verify(ledger.count(BAG,&"rod") == 1 and ledger.count(BAG,&"wood") == 0 and ledger.count(BAG,&"fibre") == 0, "fabrication et debit uniques")
		craft._close()
		player.global_position = river.entrance.global_position
		river.cross()
		player.global_position = fish.marker.global_position
		var rig := game.get_node("OrbitCamera") as LanterneOrbitCamera
		rig.snap_to_target(rig.yaw_goal)
		for _frame in 5: await physics_frame
		fish.interact()
		for _phase in 13: fish._physics_process(1.0/60)
		var wind_hand: Vector3 = fish.right_hand.position
		var wind_rod: Quaternion = fish.active_rod.quaternion
		await shot("01_Armer_le_lancer.png")
		for _phase in 19: fish._physics_process(1.0/60)
		verify(fish.gesture.launch < fish.Gesture.CAST_LENGTH and fish.float_body.position.y > fish.water.y + .40, "bouchon vole vers l eau")
		verify(wind_hand.distance_to(fish.hand_base_r) > .07 and absf(wind_rod.dot(fish.active_rod.quaternion)) < .98, "main et canne changent vraiment de pose")
		await shot("02_Bouchon_en_vol.png")
		for _bite_frame in 190:
			if fish.cast.phase != fish.Cast.Phase.WAITING:
				break
			fish._physics_process(1.0/60)
		fish.interact()
		verify(fish.cast.phase == fish.Cast.Phase.FIGHT and ledger.count(BAG,&"gardon") == 0,"ferrer ne donne pas de poisson")
		fish._physics_process(1.0/60)
		verify(fish.tension_meter.visible and not fish.catch_card.visible and not fish.label.visible, "jauge visuelle pendant le combat")
		await shot("Peche_Tension.png")
		var ui := game.get_node("InventoryUI")
		verify(ui.open_bag(), "sac ouvert durant le defi")
		var before: float = fish.fight.time
		for i in range(260): fish._physics_process(1.0/60)
		verify(fish.fight.time == before and not fish.tension_meter.visible, "combat en pause dans le sac")
		ui.close_bag()
		for i in range(260): fish._physics_process(1.0/60)
		verify(fish.cast.phase == fish.Cast.Phase.ESCAPED and ledger.count(BAG,&"gardon") == 0,"echec sans gain")
		verify(not fish.catch_card.visible and not fish.tension_meter.visible, "echec sans celebration")
		verify(fish.victory_play_count == 0, "aucun jingle apres echec")
		fish.interact()
		for _bite_frame in 190:
			if fish.cast.phase != fish.Cast.Phase.WAITING:
				break
			fish._physics_process(1.0/60)
		fish.interact()
		var held := true
		for i in range(950):
			if fish.cast.phase != fish.Cast.Phase.FIGHT: break
			if fish.fight.tension > .57: held = false
			elif fish.fight.tension < .43: held = true
			fish._advance_fight(1.0/60, held)
		verify(fish.cast.phase == fish.Cast.Phase.CAUGHT and ledger.count(BAG,&"gardon") == 1,"defi reussi, un gardon")
		verify(fish.gesture.reeling and not fish.catch_card.visible and fish.victory_play_count == 1 and (DisplayServer.get_name() == "headless" or fish.victory_sound.playing), "prise enregistree avant la revelation animee")
		for _phase in 30: fish._physics_process(1.0/60)
		verify(fish.reel_fish.visible and fish.float_body.position.distance_to(fish.water) > .40, "gardon remonte dans l air avec le bouchon")
		await shot("03_Gardon_remonte.png")
		for _phase in 60: fish._physics_process(1.0/60)
		verify(not fish.reel_fish.visible and fish.victory_play_count == 1 and fish.victory_sound.stream.get_length() > .5, "un jingle original uniquement a la victoire")
		verify(ledger.count(BAG,&"gardon") == 1,"aucun doublon")
		verify(fish.catch_card.visible and fish.catch_card.get("_fish_name") == "Gardon" and fish.catch_card.get("_in_bag"), "nom et mode range apres prise")
		verify(fish.catch_card.mouse_filter == Control.MOUSE_FILTER_IGNORE and not player.controls_suspended, "carte non bloquante")
		if OS.has_environment("LANTERNE_PECHE_CAPTURE"):
			await create_timer(.76).timeout
			await shot("Revelation_Gardon.png")
		fish.interact()
		verify(not fish.catch_card.visible and fish.cast.phase == fish.Cast.Phase.WAITING, "relance sans attendre la carte")
		ui.panel.show()
		ui.chest_group.show()
		ui.move_from(BAG,0,CHEST,4)
		ui.move_from(BAG,1,CHEST,7)
		verify(ledger.snapshot(CHEST)[4].item == &"rod" and ledger.snapshot(CHEST)[7].item == &"gardon","depot en cases distinctes")
	fish.victory_sound.stop()
	for _cleanup in 4: await process_frame
	print("LANTERNE_PECHE_%s %d/%d" % [OS.get_environment("LANTERNE_TEST_MODE"), total-failed,total])
	quit(0 if failed == 0 else 1)

func verify(ok: bool, label: String) -> void:
	total += 1
	if not ok: failed += 1
	print(("PASS " if ok else "FAIL ") + label)
func shot(filename: String) -> void:
	var folder := OS.get_environment("LANTERNE_PECHE_CAPTURE").simplify_path()
	if DisplayServer.get_name() == "headless" or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder):
		return
	await physics_frame
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	if pic != null and not pic.is_empty():
		pic.save_png(folder.path_join(filename))