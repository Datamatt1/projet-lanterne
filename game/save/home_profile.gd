extends Node
## Snapshot only at committed gameplay boundaries, never on a raw ledger signal.
const Store := preload("res://save/profile_store.gd")
const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
const DEFAULT_DIR := "user://foyer-production-v1"
var store: RefCounted
var forage: LanterneForageSession
var woodcut: Node3D
var fishing: Node3D
var status_label: Label
var last_snapshot := ""
var last_status := ""

func begin(path: String, collection: LanterneForageSession, trees: Node3D, fishing_spot: Node3D, craft: Node, inventory: CanvasLayer) -> bool:
	forage = collection
	woodcut = trees
	fishing = fishing_spot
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
		if last_status == "backup":
			_show_notice("Sauvegarde de secours chargée. Elle peut dater d’une action précédente.")
	elif last_status == "blocked":
		var reason := "Version de sauvegarde incompatible." if result.reason == "unsupported_version" else "Aucune sauvegarde lisible."
		_show_notice(reason + " Fichiers conservés. Sauvegarde automatique désactivée.")
	if last_status != "blocked" and store.has_writer_guard():
		var prefix := "Copie de secours chargée. " if last_status == "backup" else ""
		_show_notice(prefix + "Sauvegarde occupée ou interrompue. Ferme l’autre fenêtre ; si l’avertissement persiste, consulte le guide de récupération.")
	last_snapshot = JSON.stringify(snapshot())
	for source in [forage, woodcut, fishing, craft, inventory]:
		source.connect("action_completed", _commit)
	return restored

func snapshot() -> Dictionary:
	return {
		"version": _format_version(),
		"bag": forage.inventory.snapshot(Ledger.Storage.BAG),
		"chest": forage.inventory.snapshot(Ledger.Storage.CHEST),
		"equipped": String(forage.inventory.selected_tool()),
		"collected": forage.collected_ids(),
		"felled": woodcut.felled_ids(),
		"pending_wood": woodcut.pending_wood(),
		"pending_fish": fishing.pending_catch,
	}

func _commit() -> void:
	if store.writes_locked:
		return
	var current := snapshot()
	var encoded := JSON.stringify(current)
	if encoded == last_snapshot:
		return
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
			"guard_release_failed":
				_show_notice("Sauvegarde interrompue. Ferme toutes les fenêtres du jeu et consulte le guide de récupération.")
			_:
				_show_notice("Sauvegarde non enregistrée. La dernière copie lisible est conservée.")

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
	for id: Variant in forage.collected_ids():
		if str(id).begins_with("home.fibre."):
			return 2
	for storage: int in [forage.Ledger.Storage.BAG, forage.Ledger.Storage.CHEST]:
		if forage.inventory.count(storage, &"rod") > 0 or forage.inventory.count(storage, &"fibre") > 0:
			return 2
	return 1
