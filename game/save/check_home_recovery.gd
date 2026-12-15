extends SceneTree
## Runs in a fresh process against a disposable directory seeded with game snapshots.
const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
const Store := preload("res://save/profile_store.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var dir := OS.get_environment("LANTERNE_TEST_PROFILE_DIR").simplify_path()
	if not dir.is_absolute_path() or not dir.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(dir):
		push_error("Répertoire isolé requis.")
		quit(2)
		return
	var good := FileAccess.get_file_as_string(dir.path_join("attendu.json"))
	if not JSON.parse_string(good) is Dictionary:
		push_error("Exécuter d’abord la recette des instantanés du jeu.")
		quit(2)
		return
	var newer: Dictionary = JSON.parse_string(good)
	newer.version = Store.Format.VERSION + 1
	var future := JSON.stringify(newer)

	for mode: String in ["secours", "incompatibles", "illisibles", "interruption"]:
		var folder := dir.path_join(mode)
		DirAccess.make_dir_recursive_absolute(folder)
		var primary := good if mode == "interruption" else (future if mode == "incompatibles" else "{")
		var backup := "?" if mode == "illisibles" else good
		write(folder.path_join(Store.MAIN), primary)
		write(folder.path_join(Store.BACKUP), backup)
		if mode == "interruption":
			write(folder.path_join(Store.CANDIDATE), future)
		var err := change_scene_to_file("res://levels/home/first_evening.tscn")
		if err != OK:
			quit(2)
			return
		await scene_changed
		var home := current_scene
		var profile: Node = home.enable_profile(folder)
		var forage: LanterneForageSession = home.get_node("Forage")
		var player: LanternePlayer = home.get_node("Player")
		var fishing := home.get_node("FishingSpot")
		if mode == "secours" or mode == "interruption":
			verify(JSON.stringify(profile.snapshot()) == good and fishing.pending_catch, mode + " : instantané complet restauré")
			verify((profile.last_status == "backup" and profile.status_label.get_parent().visible) if mode == "secours" else profile.last_status == "main", mode + " : bonne origine, secours annoncé")
			verify(FileAccess.get_file_as_string(folder.path_join(Store.MAIN)) == primary, mode + " : aucune écriture au chargement")
			if mode == "secours":
				forage.inventory.exchange({&"stone": 20}, {})
				profile._commit()
				verify(FileAccess.get_file_as_string(folder.path_join(Store.BACKUP)) == good and profile.store.load_profile().status == "main", "secours sain préservé après la première écriture")
		else:
			verify(profile.last_status == "blocked" and profile.store.writes_locked and profile.status_label.get_parent().visible, mode + " : blocage annoncé")
			verify(forage.inventory.count(Ledger.Storage.BAG, &"axe") == 0 and not fishing.pending_catch, mode + " : jamais d’application partielle")
			var spot: LanterneForageSpot = forage._spots.front()
			player.global_position = spot.global_position
			forage._collect(player)
			verify(forage.was_collected(spot.pickup_id), mode + " : la partie reste jouable")
			verify(FileAccess.get_file_as_string(folder.path_join(Store.MAIN)) == primary and FileAccess.get_file_as_string(folder.path_join(Store.BACKUP)) == backup, mode + " : aucune copie écrasée après une action")
	# A second real game session must warn without overwriting the first one.
	var conflict := dir.path_join("conflit-dans-le-jeu")
	DirAccess.make_dir_recursive_absolute(conflict)
	var err := change_scene_to_file("res://levels/home/first_evening.tscn")
	if err != OK:
		quit(2)
		return
	await scene_changed
	var game := current_scene
	var persistence: Node = game.enable_profile(conflict)
	var forage_other: LanterneForageSession = game.get_node("Forage")
	var concurrent := Store.new(conflict, forage_other.pickup_ids(), game.get_node("WoodcutSession").allowed_tree_ids())
	verify(concurrent.load_profile().status == "fresh" and persistence.last_status == "fresh", "jeu et autre instance chargent le même état")
	var current: Dictionary = persistence.snapshot()
	current.chest[4] = {"item":"gardon", "count":1}
	verify(concurrent.save_profile(current).ok, "l’autre instance sauvegarde le gardon au coffre")
	var target: LanterneForageSpot = forage_other._spots.front()
	var actor: LanternePlayer = game.get_node("Player")
	actor.global_position = target.global_position
	forage_other._collect(actor)
	verify(persistence.store.writes_locked and persistence.status_label.get_parent().visible and "ne sauvegarde plus" in persistence.status_label.text, "le joueur voit que sa fenêtre ne sauvegarde plus")
	verify(concurrent.load_profile().profile.chest[4].count == 1 and concurrent.load_profile().profile.collected.is_empty(), "ce ramassage n’écrase pas la partie plus récente")
	print("LANTERNE_SECOURS_JEU %d/%d" % [checks - failures, checks])
	quit(0 if failures == 0 else 1)

func write(path: String, raw: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(raw)
	file.close()

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
