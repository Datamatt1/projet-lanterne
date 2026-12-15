extends SceneTree
const Store := preload("res://save/profile_store.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	var root := OS.get_environment("LANTERNE_TEST_PROFILE_DIR")
	if root.is_empty() or not root.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(root):
		push_error("Répertoire de test isolé requis")
		quit(2)
		return
	var before := profile(2)
	var after := profile(5)
	var tests := Store.new(root.path_join("normal"), [], {})
	check(tests.load_profile().status == "fresh", "aucun profil : démarrage normal")
	check(tests.save_profile(before).ok, "première écriture vérifiée")
	check(tests.save_profile(after).ok, "remplacement vérifié")
	check(Store.new(tests.directory, [], {}).load_profile().profile.bag[5].count == 5, "une autre instance reprend les mêmes cases")
	check(tests._inspect(Store.BACKUP).profile.bag[5].count == 2, "le secours contient l’action précédente")
	check(tests._stage(Store.CANDIDATE, JSON.stringify(profile(9))), "interruption simulée après écriture du temporaire")
	check(Store.new(tests.directory, [], {}).load_profile().profile.bag[5].count == 5, "pas de promotion d’un temporaire non validé")
	var corrupt := tests.directory.path_join(Store.MAIN)
	var good_backup := FileAccess.get_file_as_string(tests.directory.path_join(Store.BACKUP))
	write(corrupt, "{")
	var restarted := Store.new(tests.directory, [], {})
	var recovered := restarted.load_profile()
	check(recovered.status == "backup" and not recovered.warning.is_empty() and recovered.profile.bag[5].count == 2, "principal tronqué : reprise avec avertissement")
	check(FileAccess.get_file_as_string(corrupt) == "{", "le chargement ne réécrit pas le principal")
	check(restarted.save_profile(after).ok, "première action après la reprise")
	check(FileAccess.get_file_as_string(tests.directory.path_join(Store.BACKUP)) == good_backup, "le secours valide survit à la première action")
	var locked := Store.new(root.path_join("locked"), [], {})
	DirAccess.make_dir_recursive_absolute(locked.directory)
	write(locked.directory.path_join(Store.MAIN), "principal cassé")
	write(locked.directory.path_join(Store.BACKUP), "secours cassé")
	check(locked.load_profile().status == "blocked" and locked.writes_locked, "deux fichiers invalides bloquent l’auto-écriture")
	check(not locked.save_profile(after).ok, "aucun écrasement implicite")
	check(FileAccess.get_file_as_string(locked.directory.path_join(Store.MAIN)) == "principal cassé" and FileAccess.get_file_as_string(locked.directory.path_join(Store.BACKUP)) == "secours cassé", "les deux originaux sont préservés")
	var future := Store.new(root.path_join("future"), [], {})
	future.load_profile()
	check(future.save_profile(before).ok and future.save_profile(after).ok, "cas version future avec secours préparé")
	var newer := after.duplicate(true)
	newer.version = Store.Format.VERSION + 1
	write(future.directory.path_join(Store.MAIN), JSON.stringify(newer))
	check(future.load_profile().reason == "unsupported_version", "ne reprend pas silencieusement une version plus ancienne")
	check(not future.save_profile(after).ok and JSON.parse_string(FileAccess.get_file_as_string(future.directory.path_join(Store.MAIN))).version == newer.version, "le fichier d’une autre version reste intact")
	print("LANTERNE_STOCKAGE_PROFIL %d/%d" % [passed, passed+failed])
	quit(1 if failed else 0)

func profile(n: int) -> Dictionary:
	var result := {"version":1,"bag":[],"chest":[],"equipped":"","collected":[],"felled":[],"pending_wood":{},"pending_fish":false}
	result.bag.resize(12)
	result.chest.resize(16)
	result.bag[5] = {"item":"stone","count":n}
	return result

func write(path: String, value: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(value)
		f.close()

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok: passed += 1
	else: failed += 1
