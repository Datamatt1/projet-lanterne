extends SceneTree
const Format := preload("res://save/profile_format.gd")
const Store := preload("res://save/profile_store.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	var root := OS.get_environment("LANTERNE_TEST_PROFILE_DIR")
	if root.is_empty() or not root.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(root):
		quit(2)
		return
	var before := {"version":1,"bag":[],"chest":[],"equipped":"","collected":[],"felled":[],"pending_wood":{},"pending_fish":false}
	before.bag.resize(12)
	before.chest.resize(16)
	before.bag[0] = {"item":"stone", "count":2}
	var v2 := before.duplicate(true)
	v2.version = 2
	v2.bag[1] = {"item":"fibre","count":1}
	var v3 := v2.duplicate(true)
	v3.version = 3
	v3.lantern = {"gx":8,"gz":-1,"turn":1}
	var v4 := v3.duplicate(true)
	v4.version = 4
	v4.appentis = true
	for old: Dictionary in [before, v2, v3, v4]:
		var read := decode(old)
		check(read.ok and read.profile.version == old.version and not read.profile.has("pli_du_soir"), "lecture V%d sans migration implicite" % old.version)
	var early := before.duplicate(true)
	early.version = 5
	early.appentis = false
	early.lantern = null
	early.pli_du_soir = "confie"
	check(decode(early).ok, "premier pli possible sans lanterne ni appentis")
	var late := v4.duplicate(true)
	late.version = 5
	late.pli_du_soir = "livre"
	check(decode(late).ok and decode(late).profile.lantern == v4.lantern and decode(late).profile.appentis, "appentis et lanterne conservés lors de la remise")
	for invalid: Variant in [null, true, 1, [], "a_proposer", "inconnu", "livre "]:
		var bad := early.duplicate(true)
		bad.pli_du_soir = invalid
		check(decode(bad).get("error") == "invalid_pli_du_soir", "rejette l’état invalide %s" % JSON.stringify(invalid))
	var absent := early.duplicate(true)
	absent.erase("pli_du_soir")
	check(decode(absent).get("error") == "bad_envelope", "refuse V5 sans champ de quête")
	absent = early.duplicate(true)
	absent.appentis = null
	check(decode(absent).get("error") == "invalid_appentis", "appentis V5 strictement booléen")
	absent = v4.duplicate(true)
	absent.appentis = false
	check(decode(absent).get("error") == "invalid_appentis", "V4 continue d’exiger un appentis construit")
	absent = late.duplicate(true)
	absent.bag[3] = {"item":"lantern","count":1}
	check(decode(absent).get("error") == "duplicate_lantern", "interdit toujours une lanterne en double")
	var current := Store.new(root.path_join("verrou"), [], {})
	current.load_profile()
	check(current.save_profile(v4).ok and current.save_profile(late).ok, "V5 commis et secours V4 conservé")
	var future := late.duplicate(true)
	future.version = Format.VERSION + 1
	var encoded := JSON.stringify(future)
	var principal := current.directory.path_join(Store.MAIN)
	var secours := current.directory.path_join(Store.BACKUP)
	var backup := FileAccess.get_file_as_string(secours)
	var file := FileAccess.open(principal, FileAccess.WRITE)
	file.store_string(encoded)
	file.close()
	var after := Store.new(current.directory, [], {})
	check(after.load_profile().get("reason") == "unsupported_version" and after.writes_locked, "version inconnue bloque malgré secours V4 lisible")
	check(not after.save_profile(late).ok and FileAccess.get_file_as_string(principal) == encoded and FileAccess.get_file_as_string(secours) == backup, "ni principal ni secours réécrits")
	print("LANTERNE_FORMAT_V5 %d/%d" % [passed, passed+failed])
	quit(0 if failed == 0 else 1)

func decode(value: Dictionary) -> Dictionary:
	return Format.decode(JSON.stringify(value), [], {})

func check(ok: bool, label: String) -> void:
	passed += int(ok)
	failed += int(not ok)
	print(("PASS " if ok else "FAIL ") + label)
