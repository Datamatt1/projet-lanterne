extends Node
## Snapshot only at committed gameplay boundaries, never on a raw ledger signal.
const Store := preload("res://save/profile_store.gd")
const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
const DEFAULT_DIR := "user://foyer-production-v1"
var store: RefCounted
var forage: LanterneForageSession
var woodcut: Node3D
var fishing: Node3D
var decoration: Node3D
var expansion: Node3D
var awaiting_decoration := false
var status_label: Label
var last_snapshot := ""
var last_status := ""
var _pli_state := "a_proposer"
var _committing_pli := false

func begin(path: String, collection: LanterneForageSession, trees: Node3D, fishing_spot: Node3D, craft: Node, inventory: CanvasLayer, furniture: Node3D, shelter: Node3D) -> bool:
	forage = collection
	woodcut = trees
	fishing = fishing_spot
	decoration = furniture
	expansion = shelter
	decoration.restore_finished.connect(_finish_decoration_restore)
	store = Store.new(path, forage.pickup_ids(), woodcut.allowed_tree_ids())
	var result: Dictionary = store.load_profile()
	last_status = result.status
	var restored := last_status in ["main", "backup"]
	if restored:
		var profile: Dictionary = result.profile
		forage.restore_collected(profile.collected)
		woodcut.restore_felled(profile.felled, profile.pending_wood)
		fishing.pending_catch = profile.pending_fish
		forage.inventory.restore_validated_profile(profile.bag, profile.chest, StringName(profile.equipped))
		if profile.version >= 4 and profile.appentis:
			expansion.restore_built()
		_pli_state = profile.get("pli_du_soir", "a_proposer")
		if profile.version >= 3 and profile.lantern != null:
			awaiting_decoration = true
			decoration.queue_restore(profile.lantern)
		if last_status == "backup":
			_show_notice("Sauvegarde de secours chargée. Elle peut dater d’une action précédente.")
	elif last_status == "blocked":
		var reason := "Version de sauvegarde incompatible." if result.reason == "unsupported_version" else "Aucune sauvegarde lisible."
		_show_notice(reason + " Fichiers conservés. Sauvegarde automatique désactivée.")
	if last_status != "blocked" and store.has_writer_guard():
		var prefix := "Copie de secours chargée. " if last_status == "backup" else ""
		_show_notice(prefix + "Sauvegarde occupée ou interrompue. Ferme l’autre fenêtre ; si l’avertissement persiste, consulte le guide de récupération.")
	last_snapshot = JSON.stringify(snapshot())
	expansion.blocked = store.writes_locked
	for source in [forage, woodcut, fishing, craft, inventory, decoration, expansion]:
		source.connect("action_completed", _commit)
	return restored

func _finish_decoration_restore(accepted: bool) -> void:
	awaiting_decoration = false
	if not accepted:
		store.writes_locked = true
		expansion.blocked = true
		_show_notice("L’emplacement de la lanterne n’est plus disponible. Sauvegarde automatique désactivée ; tes fichiers sont conservés.")

func snapshot() -> Dictionary:
	var value := {
		"version": _format_version(),
		"bag": forage.inventory.snapshot(Ledger.Storage.BAG),
		"chest": forage.inventory.snapshot(Ledger.Storage.CHEST),
		"equipped": String(forage.inventory.selected_tool()),
		"collected": forage.collected_ids(),
		"felled": woodcut.felled_ids(),
		"pending_wood": woodcut.pending_wood(),
		"pending_fish": fishing.pending_catch,
	}
	if value.version >= 3:
		value.lantern = decoration.save_position()
	if value.version >= 4:
		value.appentis = expansion.built
	if value.version == 5:
		value.pli_du_soir = _pli_state
	return value

func _commit() -> void:
	if store.writes_locked or awaiting_decoration or _committing_pli:
		return
	var current := snapshot()
	var encoded := JSON.stringify(current)
	if encoded == last_snapshot:
		return
	_save_snapshot(current, encoded)

func pli_state() -> String:
	return _pli_state

## Aucun changement du sac ou du pli avant l'écriture des deux dans le même profil.
func commit_pli(data: Dictionary, reward: bool) -> String:
	if data.get("id") != "pli_du_soir":
		return "invalid_transition"
	var next: Variant = data.get("state")
	if not ((_pli_state == "a_proposer" and next == "confie" and not reward)
		or (_pli_state == "confie" and next == "livre" and reward)):
		return "invalid_transition"
	if store.writes_locked or awaiting_decoration or _committing_pli:
		return "save_unavailable"
	var candidate := snapshot()
	if reward:
		var trial := Ledger.new()
		trial.restore_validated_profile(candidate.bag, candidate.chest, StringName(candidate.equipped))
		if not trial.exchange({}, {&"wood": 1}):
			return "bag_full"
		candidate.bag = trial.snapshot(Ledger.Storage.BAG)
	candidate.version = 5
	candidate.lantern = decoration.save_position()
	candidate.appentis = expansion.built
	candidate.pli_du_soir = next
	_committing_pli = true
	var saved := _save_snapshot(candidate, JSON.stringify(candidate))
	if saved:
		_pli_state = next
		if reward:
			forage.inventory.restore_validated_profile(candidate.bag, candidate.chest, StringName(candidate.equipped))
	_committing_pli = false
	return "ok" if saved else "save_unavailable"

func _save_snapshot(current: Dictionary, encoded: String) -> bool:
	var result: Dictionary = store.save_profile(current)
	if result.ok:
		last_snapshot = encoded
		if status_label != null:
			status_label.get_parent().hide()
	else:
		match result.error:
			"stale_session":
				_show_notice("Une autre fenêtre a sauvegardé. Cette session ne sauvegarde plus. Ferme-la et relance le jeu pour reprendre la dernière partie.")
			"writer_busy", "guard_failed":
				_show_notice("Sauvegarde occupée ou interrompue. Ferme l’autre fenêtre ; si l’avertissement persiste, consulte le guide de récupération.")
			"guard_release_failed", "readback_failed":
				_show_notice("Sauvegarde interrompue. Ferme toutes les fenêtres du jeu et consulte le guide de récupération.")
			_:
				_show_notice("Sauvegarde non enregistrée. La dernière copie lisible est conservée.")

	return result.ok

func _show_notice(message: String) -> void:
	if status_label == null:
		var layer := CanvasLayer.new()
		layer.layer = 5
		add_child(layer)
		var bar := PanelContainer.new()
		layer.add_child(bar)
		bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
		bar.offset_top = 18
		bar.offset_bottom = 18
		status_label = Label.new()
		status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		status_label.custom_minimum_size.x = 280
		bar.add_child(status_label)
	status_label.text = message
	status_label.get_parent().show()

func _format_version() -> int:
	if _pli_state != "a_proposer":
		return 5
	if expansion.built:
		return 4
	if decoration.save_position() != null:
		return 3
	for storage: int in [Ledger.Storage.BAG, Ledger.Storage.CHEST]:
		if forage.inventory.count(storage, &"lantern") > 0:
			return 3
	for id: Variant in forage.collected_ids():
		if str(id).begins_with("home.fibre."):
			return 2
	for storage: int in [forage.Ledger.Storage.BAG, forage.Ledger.Storage.CHEST]:
		if forage.inventory.count(storage, &"rod") > 0 or forage.inventory.count(storage, &"fibre") > 0:
			return 2
	return 1
