extends RefCounted
## Pure validation: no scene mutation, no file access, and no use of a player profile.
const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
const VERSION := 2
const FIELDS := ["version", "bag", "chest", "equipped", "collected", "felled", "pending_wood", "pending_fish"]
const MAX_BYTES := 65536

static func decode(raw: String, known_pickups: Array, allowed_trees: Dictionary) -> Dictionary:
	if raw.length() > MAX_BYTES or raw.to_utf8_buffer().size() > MAX_BYTES:
		return {"ok": false, "error": "too_large"}
	var json := JSON.new()
	if json.parse(raw) != OK:
		return {"ok": false, "error": "invalid_json"}
	return validate(json.data, known_pickups, allowed_trees)

static func validate(value: Variant, known_pickups: Array, allowed_trees: Dictionary) -> Dictionary:
	if not value is Dictionary or not value.has("version"):
		return {"ok": false, "error": "bad_envelope"}
	if not _integer(value.version, 1, VERSION):
		return {"ok": false, "error": "unsupported_version"}
	if value.size() != FIELDS.size() or not value.has_all(FIELDS):
		return {"ok": false, "error": "bad_envelope"}
	var axes := 0
	var rods := 0
	var rod_in_bag := false
	var axe_in_bag := false
	var cap := Ledger.new()
	var box_sizes := {"bag": cap.snapshot(Ledger.Storage.BAG).size(), "chest": cap.snapshot(Ledger.Storage.CHEST).size()}
	for key: String in ["bag", "chest"]:
		var rows: Variant = value[key]
		if not rows is Array or rows.size() != box_sizes[key]:
			return {"ok": false, "error": "bad_container"}
		for slot: Variant in rows:
			if slot == null:
				continue
			if not slot is Dictionary or slot.size() != 2 or not slot.has_all(["item", "count"]) or not slot.item is String:
				return {"ok": false, "error": "bad_slot"}
			var item := StringName(slot.item)
			if not Ledger.LIMITS.has(item) or (int(value.version) == 1 and item in [&"rod", &"fibre"]):
				return {"ok": false, "error": "unknown_item"}
			if not _integer(slot.count, 1, Ledger.LIMITS[item]):
				return {"ok": false, "error": "bad_quantity"}
			if item == &"axe":
				axes += 1
				axe_in_bag = axe_in_bag or key == "bag"
			if item == &"rod":
				rods += 1
				rod_in_bag = rod_in_bag or key == "bag"
	if rods > 1:
		return {"ok": false, "error": "duplicate_rod"}
	if axes > 1:
		return {"ok": false, "error": "duplicate_axe"}
	if not value.equipped is String or (value.equipped != "" and not (value.equipped == "axe" and axe_in_bag or value.equipped == "rod" and rod_in_bag)):
		return {"ok": false, "error": "invalid_tool"}
	if not _ids(value.collected, known_pickups) or not _ids(value.felled, allowed_trees.keys()):
		return {"ok": false, "error": "world_ids"}
	if not value.pending_wood is Dictionary or not value.pending_fish is bool:
		return {"ok": false, "error": "pending_type"}
	for id: Variant in value.pending_wood:
		if not id is String or not id in value.felled or not allowed_trees.has(id):
			return {"ok": false, "error": "invalid_wood"}
		if not _integer(value.pending_wood[id], 1, allowed_trees[id]):
			return {"ok": false, "error": "invalid_wood"}
	var checked: Dictionary = value.duplicate(true)
	checked.version = int(value.version)
	for key: String in ["bag", "chest"]:
		for slot: Variant in checked[key]:
			if slot != null:
				slot.count = int(slot.count)
	for id: Variant in checked.pending_wood:
		checked.pending_wood[id] = int(checked.pending_wood[id])
	return {"ok": true, "profile": checked}

static func _integer(value: Variant, lo: int, hi: int) -> bool:
	return (value is int or value is float) and value >= lo and value <= hi and floorf(float(value)) == float(value)

static func _ids(values: Variant, allowed: Array) -> bool:
	if not values is Array or values.size() > allowed.size():
		return false
	var seen := {}
	for id: Variant in values:
		if not id is String or not id in allowed or seen.has(id):
			return false
		seen[id] = true
	return true
