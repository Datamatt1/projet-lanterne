extends SceneTree
const Store = preload("res://save/profile_store.gd")
const Ledger = preload("res://levels/home/inventory/inventory_ledger.gd")
const OK_SITE := Vector3(-2.0, 0, 3.0)
const SAVED := {"gx":-8,"gz":12,"turn":1}
var passed := 0
var count := 0
var home: Node3D
var decor: Node3D
var persistence: Node
var craft: Node
var ledger
var profile_path: String

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var testdir := OS.get_environment("LANTERNE_TEST_PROFILE_DIR")
	if not testdir.is_absolute_path() or not testdir.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(testdir):
		quit(2)
		return
	profile_path = testdir.path_join("pose-integree")
	home = load("res://levels/home/first_evening.tscn").instantiate()
	root.add_child(home)
	decor = home.get_node("Decoration")
	craft = home.get_node("CraftWorkbench")
	ledger = home.get_node("Forage").inventory
	var inputs := OS.get_cmdline_user_args()
	if "--blocked" in inputs:
		# Safe restoration when a placement no longer matches the known map.
		var block := testdir.path_join("pose-incompatible")
		var bad := Store.new(block, home.get_node("Forage").pickup_ids(), home.get_node("WoodcutSession").allowed_tree_ids())
		bad.load_profile()
		var saved := _blank()
		saved.version = 3
		var porch: Vector3 = home.get_node("CottageTransit").return_point
		saved.lantern = {"gx":roundi(porch.x * 4.0), "gz":roundi(porch.z * 4.0), "turn":0}
		_check(bad.save_profile(saved).ok, "ancien profil valide dont la pose est maintenant interdite")
		var id := FileAccess.get_sha256(block.path_join(Store.MAIN))
		persistence = home.enable_profile(block)
		await _frames(3)
		_check(decor.placed == null and decor.incompatible_placement and persistence.store.writes_locked, "emplacement incompatible bloqué sans supprimer ni déplacer la lanterne")
		_check(persistence.status_label != null and not decor.can_craft(), "alerte visible et pas de duplication possible")
		ledger.exchange({}, {&"wood":1})
		home.get_node("Forage").action_completed.emit()
		_check(id == FileAccess.get_sha256(block.path_join(Store.MAIN)), "fichier original inchangé après une action")
	elif "--read" in inputs:
		persistence = home.enable_profile(profile_path)
		await _frames(3)
		_check(persistence.last_status == "main" and not persistence.awaiting_decoration, "profil restauré dans un deuxième processus")
		_check(decor.save_position() == SAVED and is_instance_valid(decor.placed), "la même lampe est instanciée sur sa case")
		_check(is_instance_valid(decor.placed) and decor.placed.get_child(1).get_node("Halo").light_energy > 0.0, "la lumière est de nouveau active")
		_check(persistence.snapshot().version == 3 and ledger.count(Ledger.Storage.BAG, &"lantern") == 0, "pas de duplication de la lampe")
		_check(ledger.count(Ledger.Storage.BAG, &"rod") == 1 and ledger.selected_tool() == &"rod", "canne et outil choisi conservés")
		_check(ledger.count(Ledger.Storage.CHEST, &"gardon") == 1, "poisson du coffre intact")
		_check(home.get_node("Forage").was_collected(&"home.wood.house"), "la ressource ramassée reste absente à la relance")
		_check(not persistence.store.writes_locked, "la sauvegarde reste possible")
	elif "--write" in inputs:
		var store := Store.new(profile_path, home.get_node("Forage").pickup_ids(), home.get_node("WoodcutSession").allowed_tree_ids())
		_check(store.load_profile().status == "fresh" and store.save_profile(_blank()).ok, "V2 déjà jouée")
		persistence = home.enable_profile(profile_path)
		await _frames(3)
		_check(persistence.snapshot().version == 2 and persistence.snapshot().get("lantern") == null, "pas de migration à l’ouverture")
		home.player.global_position = craft.bench.global_position + Vector3(0, 0.04, 0.9)
		craft._open_if_near()
		_check(craft.panel.visible and not craft.lantern_button.disabled, "fabrication proposée à l’établi")
		craft.lantern_button.pressed.emit()
		_check(ledger.count(Ledger.Storage.BAG, &"lantern") == 1 and ledger.count(Ledger.Storage.BAG, &"wood") == 1 and ledger.count(Ledger.Storage.BAG, &"stone") == 1, "coût prélevé une seule fois")
		_check(persistence.store.load_profile().profile.version == 3 and persistence.snapshot().lantern == null, "fabrication sauvegardée avant pose")
		craft.lantern_button.pressed.emit()
		_check(ledger.count(Ledger.Storage.BAG, &"wood") == 1, "double clic ne redébite rien")
		craft._close()
		_press(KEY_G)
		_check(decor.previewing and home.player.controls_suspended, "commande de pose au clavier")
		decor.site = home.get_node("CottageTransit").return_point
		_press(KEY_ENTER)
		await _frames(3)
		_check(decor.previewing and decor.placed == null and ledger.count(Ledger.Storage.BAG, &"lantern") == 1, "seuil refusé, objet gardé et pose toujours active")
		decor.site = OK_SITE
		_press(KEY_T)
		await _frames(2)
		_check(decor.rotated and decor.cursor.visible, "quart de tour montré avant confirmation")
		_press(KEY_ENTER)
		await _frames(3)
		_check(decor.previewing and decor.placed == null and decor.badge.text.contains("Ramasse"), "branches visibles : refus explicite à la case du test Windows")
		_check(ledger.count(Ledger.Storage.BAG, &"lantern") == 1 and ledger.count(Ledger.Storage.BAG, &"wood") == 1, "refus sans aucun débit")
		_press(KEY_ESCAPE)
		var forage: LanterneForageSession = home.get_node("Forage")
		home.player.global_position = OK_SITE + Vector3(0, 0.04, 0.90)
		forage._collect(home.player)
		_check(forage.was_collected(&"home.wood.house") and ledger.count(Ledger.Storage.BAG, &"wood") == 2, "le joueur peut ramasser la branche sans toucher à la lanterne")
		_press(KEY_G)
		decor.site = OK_SITE
		_press(KEY_T)
		await _frames(2)

		_press(KEY_ENTER)
		await _frames(3)
		_check(not decor.previewing and not home.player.controls_suspended and decor.save_position() == SAVED, "pose et contrôles rendus")
		_check(persistence.store.load_profile().profile.lantern == SAVED, "position validée sauvegardée")
		_check(decor.placed != null and decor.placed.get_child(1).get_node("Halo").light_energy > 0, "lampe réelle et éclairée")
		home.player.global_position = OK_SITE + Vector3(0, 0.04, 0.87)
		_press(KEY_G)
		_check(decor.previewing, "déplacement proposé près de la lampe")
		decor.site += Vector3(0.75, 0, 0)
		await _frames(2)
		_press(KEY_ESCAPE)
		_check(not decor.previewing and decor.save_position() == SAVED and is_instance_valid(decor.placed), "annulation conserve lampe et orientation")
		_check(persistence.store.load_profile().profile.lantern == SAVED, "annulation sans écriture de placement")
		var cottage = home.get_node("CottageTransit")
		home.player.global_position = cottage.entrance
		cottage._cross_if_near()
		_check(cottage.inside and not decor.begin_placement(), "intérieur toujours accessible et pose interdite")
		home.player.global_position = cottage.room.exit_marker.global_position
		cottage._cross_if_near()
		var river = home.get_node("RiverTransit")
		home.player.global_position = river.entrance.global_position
		river.cross()
		_check(not cottage.inside and river.on_bank and not decor.begin_placement(), "accès est fonctionnel et pose interdite à la berge")
		home.player.global_position = river.river.return_marker.global_position
		river.cross()
		_check(not river.on_bank and decor.save_position() == SAVED, "retour à la parcelle sans modifier la lampe")

	else:
		quit(2)
		return
	print("LANTERNE_POSE_JEU %d/%d" % [passed,count])
	quit(0 if passed == count else 1)

func _blank() -> Dictionary:
	var doc := {"version":2,"bag":[],"chest":[],"equipped":"rod","collected":[],"felled":[],"pending_wood":{},"pending_fish":false}
	doc.bag.resize(12)
	doc.chest.resize(16)
	doc.bag[0] = {"item":"wood","count":2}
	doc.bag[1] = {"item":"stone","count":2}
	doc.bag[3] = {"item":"rod","count":1}
	doc.chest[3] = {"item":"gardon","count":1}
	return doc

func _frames(n: int) -> void:
	for i in n:
		await physics_frame

func _press(key: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = key
	e.pressed = true
	root.push_input(e)

func _check(ok: bool, label: String) -> void:
	count += 1
	print(("PASS " if ok else "FAIL ") + label)
	if ok:
		passed += 1
