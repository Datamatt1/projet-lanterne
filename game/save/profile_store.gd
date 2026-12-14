extends RefCounted
## One guarded commit at a time. Never responds to an inventory signal.
const Format := preload("res://save/profile_format.gd")
const MAIN := "profil.json"
const BACKUP := "profil.precedent.json"
const CANDIDATE := "profil.ecriture.tmp"
const BACKUP_STAGE := "profil.secours.tmp"
const WRITE_GUARD := "profil.ecriture-verrou"
var directory: String
var pickups: Array
var trees: Dictionary
var writes_locked := false
var _revision := ""

func _init(path: String, known_pickups: Array, allowed_trees: Dictionary) -> void:
	directory = path
	pickups = known_pickups.duplicate()
	trees = allowed_trees.duplicate()

func load_profile() -> Dictionary:
	var main := _inspect(MAIN)
	var backup := _inspect(BACKUP)
	# The first load is this session's reference, not a way to silently rebase it.
	if _revision.is_empty():
		_revision = _fingerprint(main, backup)
	return _decide(main, backup)

func _decide(main: Dictionary, backup: Dictionary) -> Dictionary:
	# Do not silently downgrade an unknown version, even with an older valid copy.
	if main.get("error") == "unsupported_version" or backup.get("error") == "unsupported_version":
		writes_locked = true
		return {"status":"blocked","reason":"unsupported_version"}
	if main.ok:
		return {"status":"main","profile":main.profile}
	if backup.ok:
		return {"status":"backup","profile":backup.profile,"warning":"La copie de secours peut dater d’une action précédente."}
	if main.error == "missing" and backup.error == "missing":
		return {"status":"fresh"}
	writes_locked = true
	return {"status":"blocked","reason":"no_valid_copy"}

func save_profile(profile: Dictionary) -> Dictionary:
	if writes_locked:
		return {"ok":false,"error":"locked"}
	var encoded := JSON.stringify(profile)
	if not Format.decode(encoded, pickups, trees).ok:
		return {"ok":false,"error":"invalid_snapshot"}
	if _revision.is_empty():
		return {"ok":false,"error":"not_loaded"}
	# Directory creation is exclusive. Never remove a lock owned by another process.
	var relative := directory.path_join(WRITE_GUARD)
	var guard := ProjectSettings.globalize_path(relative)
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) != OK:
		return {"ok":false,"error":"stage_failed"}
	var acquire := DirAccess.make_dir_absolute(guard)
	if acquire != OK:
		return {"ok":false,"error":"writer_busy" if acquire == ERR_ALREADY_EXISTS else "guard_failed"}
	var result := _commit_guarded(encoded)
	if DirAccess.remove_absolute(guard) != OK:
		writes_locked = true
		return {"ok":false,"error":"guard_release_failed"}
	return result

func _commit_guarded(encoded: String) -> Dictionary:
	var main := _inspect(MAIN)
	var backup := _inspect(BACKUP)
	if _fingerprint(main, backup) != _revision:
		writes_locked = true
		return {"ok":false,"error":"stale_session"}
	if _decide(main, backup).status == "blocked":
		return {"ok":false,"error":"locked"}
	if not _stage(CANDIDATE, encoded):
		return {"ok":false,"error":"stage_failed"}
	# Never copy a broken primary over a valid backup. Stage and verify the backup first.
	if main.ok:
		if not _stage(BACKUP_STAGE, main.raw) or not _replace(BACKUP_STAGE, BACKUP):
			return {"ok":false,"error":"backup_failed"}
	# A replacement failure may still leave a new, valid backup from this writer.
	var backup_now := _inspect(BACKUP)
	_revision = _fingerprint(main, backup_now)
	if not _replace(CANDIDATE, MAIN):
		return {"ok":false,"error":"replace_failed"}
	var written := _inspect(MAIN)
	if not written.ok or written.raw != encoded:
		writes_locked = true
		return {"ok":false,"error":"readback_failed"}
	_revision = _fingerprint(written, backup_now)
	return {"ok":true}

func has_writer_guard() -> bool:
	return DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(directory.path_join(WRITE_GUARD)))

func _fingerprint(main: Dictionary, backup: Dictionary) -> String:
	return JSON.stringify([
		[main.get("error", ""), main.get("digest", "")],
		[backup.get("error", ""), backup.get("digest", "")],
	])

func _inspect(name: String) -> Dictionary:
	var path := directory.path_join(name)
	if not FileAccess.file_exists(path):
		return {"ok":false,"error":"missing"}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok":false,"error":"read_failed"}
	if file.get_length() > Format.MAX_BYTES:
		return {"ok":false,"error":"too_large"}
	var raw := file.get_as_text()
	file.close()
	var result := Format.decode(raw, pickups, trees)
	# Fingerprint invalid but readable data as well as validated snapshots.
	result["digest"] = raw.sha256_text()
	if result.ok:
		result["raw"] = raw
	return result

func _stage(name: String, raw: String) -> bool:
	var destination := ProjectSettings.globalize_path(directory)
	if DirAccess.make_dir_recursive_absolute(destination) != OK:
		return false
	var f := FileAccess.open(directory.path_join(name), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(raw)
	f.flush()
	f.close()
	var staged := _inspect(name)
	return staged.ok and staged.raw == raw

func _replace(from: String, to: String) -> bool:
	# Same filesystem; never remove the destination first.
	return DirAccess.rename_absolute(
		ProjectSettings.globalize_path(directory.path_join(from)),
		ProjectSettings.globalize_path(directory.path_join(to))
	) == OK
