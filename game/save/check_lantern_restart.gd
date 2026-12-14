extends SceneTree
## Runs in two Godot processes against an explicitly isolated test directory.
const Store = preload("res://save/profile_store.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	var isolated := OS.get_environment("LANTERNE_TEST_PROFILE_DIR")
	if not isolated.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(isolated):
		quit(2)
		return
	var path := isolated.path_join("lantern-restart")
	var store := Store.new(path, [], {})
	var inputs := OS.get_cmdline_user_args()
	if "--write" in inputs:
		_check(store.load_profile().status == "fresh", "profil isolé neuf")
		var v2 := {"version":2,"bag":[],"chest":[],"equipped":"rod","collected":[],"felled":[],"pending_wood":{},"pending_fish":false}
		v2.bag.resize(12)
		v2.chest.resize(16)
		v2.bag[5] = {"item":"rod","count":1}
		v2.chest[3] = {"item":"gardon","count":1}
		_check(store.save_profile(v2).ok, "écriture sans migration du V2")
		var loaded := Store.new(path, [], {}).load_profile()
		_check(loaded.profile == v2, "lecture V2 inchangée")
		var v3 := v2.duplicate(true)
		v3.version = 3
		v3.lantern = {"gx":18,"gz":-10,"turn":1}
		_check(store.save_profile(v3).ok, "V3 avec pose")
		var main := path.path_join(Store.MAIN)
		var digest := FileAccess.get_sha256(main)
		v3.bag[1] = {"item":"lantern","count":1}
		_check(store.save_profile(v3).error == "invalid_snapshot", "aucune écriture en cas de doublon")
		_check(FileAccess.get_sha256(main) == digest, "pose valide intacte après refus")
	elif "--read" in inputs:
		var result := store.load_profile()
		_check(result.status == "main", "reprise réelle au deuxième processus")
		var doc: Dictionary = result.get("profile", {})
		_check(doc.get("version") == 3, "lecture au format V3")
		_check(doc.get("lantern") == {"gx":18,"gz":-10,"turn":1}, "même position et orientation")
		_check(doc.bag[5].item == "rod" and doc.chest[3].item == "gardon", "canne et prise conservées")
		var backup := Store.Format.decode(FileAccess.get_file_as_string(path.path_join(Store.BACKUP)), [], {})
		_check(backup.ok and backup.profile.version == 2 and not backup.profile.has("lantern"), "copie de secours V2 inchangée")
	else:
		quit(2)
		return
	print("LANTERNE_V3_RELANCE %d/%d" % [passed, passed+failed])
	quit(0 if failed == 0 else 1)

func _check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if ok:
		passed += 1
	else:
		failed += 1
