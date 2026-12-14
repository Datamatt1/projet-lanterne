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
	var mode := OS.get_environment("LANTERNE_TEST_MODE")
	if not dir.is_absolute_path() or not dir.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(dir) or not mode in ["write", "read"]:
		push_error("Répertoire isolé et mode write/read requis.")
		quit(2)
		return
	if change_scene_to_file("res://levels/home/first_evening.tscn") != OK:
		quit(2)
		return
	await scene_changed
	var home := current_scene
	var player: LanternePlayer = home.get_node("Player")
	var forage: LanterneForageSession = home.get_node("Forage")
	var craft := home.get_node("CraftWorkbench")
	var trees := home.get_node("WoodcutSession")
	var fish := home.get_node("FishingSpot")
	var ui := home.get_node("InventoryUI")
	var cabin := home.get_node("CottageTransit")
	var profile: Node = home.enable_profile(dir)
	var ledger := forage.inventory
	var spot: LanterneForageSpot = forage._spots.front()
	var tree: Node3D = trees.trees.front()
	var other: Node3D = trees.trees.back()
	if mode == "write":
		verify(profile.last_status == "fresh" and not FileAccess.file_exists(dir.path_join("profil.json")), "nouvelle partie sans fichier")
		player.global_position = spot.global_position
		forage._collect(player)
		verify(profile.store.load_profile().profile.collected == [String(spot.pickup_id)], "ramassage écrit avec disparition")
		verify(ledger.exchange({}, {&"wood": 8, &"stone": 4}), "ressources d’essai ajoutées")
		craft.panel.show()
		craft._craft()
		craft._equip()
		craft.panel.hide()
		for i: int in 3:
			tree.strike(tree.global_position, true, 500 + i * 400)
		verify(tree.chopped and trees.credited.has(tree.tree_id), "abattage avec crédit immédiat")
		fish.cast.interact(true, 0.1)
		fish.cast.advance(0.55, true)
		fish.cast.interact(true)
		fish.cast.resolve_fight(true)
		verify(ledger.count(BAG, &"gardon") == 1, "premier gardon au sac")
		ui.panel.show()
		ui.chest_group.show()
		ui.move_from(BAG, slot_of(ledger, &"gardon"), CHEST, 4)
		ui.move_from(BAG, slot_of(ledger, &"wood"), CHEST, 7)
		ui.panel.hide()
		verify(ledger.snapshot(CHEST)[4] != null and ledger.snapshot(CHEST)[4].item == &"gardon" and ledger.snapshot(CHEST)[7] != null and ledger.snapshot(CHEST)[7].item == &"wood", "coffre : bons emplacements")
		var stone_top_up := (12 - 1) * 20 - ledger.count(BAG, &"stone")
		verify(ledger.exchange({}, {&"stone": stone_top_up}) and ledger.snapshot(BAG).count(null) == 0, "sac rempli pour provoquer les deux butins en attente")
		for i: int in 3:
			other.strike(other.global_position, true, 500 + i * 400)
		fish.cast.interact(true, 0.1)
		fish.cast.advance(0.55, true)
		fish.cast.interact(true)
		fish.cast.resolve_fight(true)
		verify(trees.pending.has(other.tree_id) and fish.pending_catch, "bois et gardon en attente simultanément")
		verify(profile.store.load_profile().profile.pending_fish, "gardon en attente dans le fichier")
		verify(ledger.count(BAG, &"rod") == 0, "canne jamais au sac")
		var expected := FileAccess.open(dir.path_join("attendu.json"), FileAccess.WRITE)
		expected.store_string(JSON.stringify(profile.snapshot()))
		expected.close()
	else:
		var expected: String = FileAccess.get_file_as_string(dir.path_join("attendu.json"))
		verify(profile.last_status == "main" and JSON.stringify(profile.snapshot()) == expected, "mêmes cases et même état du monde au redémarrage")
		verify(player.global_position.is_equal_approx(cabin.return_point) and not cabin.inside, "reprise devant la porte du foyer")
		verify(not spot.visible and forage.was_collected(spot.pickup_id), "ressource ramassée toujours absente")
		verify(tree.chopped and not tree.falling and not tree.crown.visible and trees.credited.has(tree.tree_id), "souche restaurée sans animation ni nouveau crédit")
		verify(other.chopped and trees.pending.has(other.tree_id) and fish.pending_catch, "les deux récompenses attendent encore")
		verify(craft.recipe.equipped and craft.axe.visible and not fish.rod_selected and fish.cast.phase == fish.Cast.Phase.IDLE, "hache portée, ni canne ni lancer restaurés")
		verify(ledger.exchange({&"stone": 40}, {}), "deux cases libérées")
		var drop: int = trees.pending[other.tree_id]
		trees._credit_drop(other.tree_id, drop)
		trees._credit_drop(other.tree_id, drop)
		verify(ledger.count(BAG, &"wood") == drop and not trees.pending.has(other.tree_id), "bois récupéré une seule fois")
		var river := home.get_node("RiverTransit")
		river.on_bank = true
		player.global_position = fish.marker.global_position
		fish.interact()
		fish.interact()
		verify(ledger.count(BAG, &"gardon") == 1 and not fish.pending_catch, "gardon récupéré une seule fois")
		verify(not profile.store.load_profile().profile.pending_fish and profile.store.load_profile().profile.pending_wood.is_empty(), "les récupérations sont persistées")
	print("LANTERNE_SAUVEGARDE_%s %d/%d" % [mode.to_upper(), total - failed, total])
	quit(0 if failed == 0 else 1)

func slot_of(ledger: RefCounted, item: StringName) -> int:
	var rows: Array = ledger.snapshot(BAG)
	for i: int in rows.size():
		if rows[i] != null and rows[i].item == item:
			return i
	return -1

func verify(ok: bool, label: String) -> void:
	total += 1
	if not ok:
		failed += 1
		push_error(label)
