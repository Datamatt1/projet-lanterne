extends SceneTree
## Three fresh processes, isolated fictitious profile only.
const BAG := preload("res://levels/home/inventory/inventory_ledger.gd").Storage.BAG
const CONFIE := {"id":"pli_du_soir","state":"confie"}
const LIVRE := {"id":"pli_du_soir","state":"livre"}
var total := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var dir := OS.get_environment("LANTERNE_TEST_PROFILE_DIR").simplify_path()
	var mode := OS.get_environment("LANTERNE_TEST_MODE")
	if not dir.is_absolute_path() or not dir.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(dir) or mode not in ["confier", "livrer", "relire"]:
		quit(2)
		return
	if change_scene_to_file("res://levels/home/first_evening.tscn") != OK:
		quit(2)
		return
	await scene_changed
	var home := current_scene
	var profile: Node = home.enable_profile(dir)
	var ledger: RefCounted = home.get_node("Forage").inventory
	var file := dir.path_join("profil.json")
	if mode == "confier":
		verify(profile.pli_state() == "a_proposer" and profile.snapshot().version == 1, "profil neuf reste V1")
		verify(profile.commit_pli(LIVRE, true) == "invalid_transition", "remise prématurée refusée")
		verify(ledger.exchange({}, {&"stone": 240}), "sac plein")
		verify(profile.commit_pli(CONFIE, false) == "ok", "pli confié même avec le sac plein")
		verify(profile.pli_state() == "confie" and profile.snapshot().version == 5, "phase confie en V5")
		verify(ledger.count(BAG, &"wood") == 0, "pas de récompense à l'acceptation")
	elif mode == "livrer":
		verify(profile.last_status == "main" and profile.pli_state() == "confie", "pli repris après relance du jeu")
		var hash := FileAccess.get_sha256(file)
		var bag: Array = ledger.snapshot(BAG)
		verify(bag.count(null) == 0, "sac plein restauré")
		verify(profile.commit_pli(LIVRE, true) == "bag_full", "sac plein signalé")
		verify(profile.pli_state() == "confie" and ledger.snapshot(BAG) == bag and hash == FileAccess.get_sha256(file), "pas de mutation ni d'écriture sur sac plein")
		verify(ledger.exchange({&"stone":20}, {}), "place libérée")
		profile.store.writes_locked = true
		verify(profile.commit_pli(LIVRE, true) == "save_unavailable", "échec de sauvegarde distinct du sac plein")
		verify(profile.pli_state() == "confie" and ledger.count(BAG, &"wood") == 0 and hash == FileAccess.get_sha256(file), "pas de gain fantôme")
		profile.store.writes_locked = false
		verify(profile.commit_pli(LIVRE, true) == "ok", "remise rejouable")
		verify(profile.pli_state() == "livre" and ledger.count(BAG, &"wood") == 1, "remise et une récompense")
		verify(profile.commit_pli(LIVRE, true) == "invalid_transition" and ledger.count(BAG, &"wood") == 1, "répétition sans crédit")
	else:
		var hash := FileAccess.get_sha256(file)
		verify(profile.last_status == "main" and profile.pli_state() == "livre", "remise persistante dans un troisième processus")
		verify(ledger.count(BAG, &"wood") == 1 and ledger.count(BAG, &"stone") == 220, "récompense unique et inventaire cohérent")
		verify(profile.commit_pli(LIVRE, true) == "invalid_transition" and hash == FileAccess.get_sha256(file), "impossible de recréditer après relance")
	print("LANTERNE_PLI_%s %d/%d" % [mode, total - failed, total])
	quit(1 if failed else 0)

func verify(ok: bool, label: String) -> void:
	total += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failed += 1
