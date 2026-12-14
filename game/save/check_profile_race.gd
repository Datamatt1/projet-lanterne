extends SceneTree
const Store := preload("res://save/profile_store.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	var dir := OS.get_environment("LANTERNE_TEST_PROFILE_DIR").simplify_path()
	if not dir.is_absolute_path() or not dir.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(dir):
		push_error("Répertoire isolé requis.")
		quit(2)
		return
	var scenario := OS.get_environment("LANTERNE_TEST_RACE_MODE")
	var profile_dir := dir.path_join("concurrence")
	var a := Store.new(profile_dir, [], {})
	if scenario in ["sim_a", "sim_b"]:
		run_simultaneous(dir, a, scenario)
		return
	if scenario in ["race_a", "race_b"]:
		run_two_processes(dir, a, scenario)
		return
	var b := Store.new(profile_dir, [], {})
	verify(a.load_profile().status == "fresh" and b.load_profile().status == "fresh", "deux fenêtres peuvent initialement lire le même état")
	verify(a.save_profile(profile(1)).ok, "première fenêtre enregistre un gardon")
	var main_path := profile_dir.path_join(Store.MAIN)
	var original := FileAccess.get_file_as_string(main_path)
	var rejected := b.save_profile(profile(0))
	verify(not rejected.ok and rejected.error == "stale_session" and b.writes_locked, "seconde fenêtre périmée mise en lecture seule")
	verify(FileAccess.get_file_as_string(main_path) == original and a.load_profile().profile.chest[4].item == "gardon", "le gardon et le fichier de A restent intacts")
	var c := Store.new(profile_dir, [], {})
	verify(c.load_profile().profile.chest[4].count == 1, "une session relancée retrouve l’état le plus récent")
	var lock := profile_dir.path_join(Store.WRITE_GUARD)
	verify(DirAccess.make_dir_absolute(lock) == OK and a.has_writer_guard(), "verrou concurrent simulé")
	var busy := c.save_profile(profile(2))
	verify(not busy.ok and busy.error == "writer_busy" and not c.writes_locked, "verrou actif : refus avant toute écriture, sans supprimer le verrou")
	verify(DirAccess.dir_exists_absolute(lock) and FileAccess.get_file_as_string(main_path) == original, "verrou et copie du premier écrivain intacts")
	verify(DirAccess.remove_absolute(lock) == OK and c.save_profile(profile(2)).ok and not c.has_writer_guard(), "réessai possible après libération du verrou")
	verify(not a.save_profile(profile(1)).ok, "un écrivain antérieur ne peut pas écraser la nouvelle version")
	var d := Store.new(profile_dir, [], {})
	verify(d.load_profile().profile.chest[4].count == 2, "le dernier état est lisible après refus")
	print("LANTERNE_CONCURRENCE %d/%d" % [passed, passed+failed])
	quit(0 if failed == 0 else 1)

func run_two_processes(dir: String, store: RefCounted, mode: String) -> void:
	if store.load_profile().status != "fresh":
		quit(2)
		return
	if mode == "race_b":
		write_marker(dir.path_join("charge-b"))
		if not wait_for(dir.path_join("action-a")):
			quit(2)
			return
		var attempt: Dictionary = store.save_profile(profile(0))
		var preserved: Dictionary = store.load_profile()
		if attempt.get("error") != "stale_session" or preserved.status != "main" or preserved.profile.chest[4].count != 1:
			quit(1)
			return
		print("LANTERNE_CONCURRENCE_PROCESSUS B_REFUSE")
	else:
		if not wait_for(dir.path_join("charge-b")) or not store.save_profile(profile(1)).ok:
			quit(1)
			return
		write_marker(dir.path_join("action-a"))
		print("LANTERNE_CONCURRENCE_PROCESSUS A_ENREGISTRE")
	quit(0)

func run_simultaneous(dir: String, store: RefCounted, mode: String) -> void:
	if store.load_profile().status != "fresh":
		quit(2)
		return
	var other := "sim_b" if mode == "sim_a" else "sim_a"
	write_marker(dir.path_join(mode))
	if not wait_for(dir.path_join(other)):
		quit(2)
		return
	var result: Dictionary = store.save_profile(profile(1 if mode == "sim_a" else 2))
	if result.ok:
		print("LANTERNE_CONCURRENCE_SIMULTANEE ENREGISTRE")
	elif result.error in ["writer_busy", "stale_session"]:
		print("LANTERNE_CONCURRENCE_SIMULTANEE REFUSE")
	else:
		push_error(str(result))
		quit(1)
		return
	quit(0)

func wait_for(path: String) -> bool:
	var until := Time.get_ticks_msec() + 7000
	while Time.get_ticks_msec() < until:
		if FileAccess.file_exists(path):
			return true
		OS.delay_msec(10)
	return false

func write_marker(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("prêt")
	file.close()

func profile(count: int) -> Dictionary:
	var result := {"version":1,"bag":[],"chest":[],"equipped":"","collected":[],"felled":[],"pending_wood":{},"pending_fish":false}
	result.bag.resize(12)
	result.chest.resize(16)
	if count > 0:
		result.chest[4] = {"item":"gardon","count":count}
	else:
		result.bag[0] = {"item":"stone","count":1}
	return result

func verify(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok: passed += 1
	else: failed += 1
