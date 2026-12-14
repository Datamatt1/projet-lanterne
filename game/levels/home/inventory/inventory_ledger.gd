extends RefCounted
## Session-only inventory. Gameplay adapters and UI must call these transactions.
signal changed
enum Storage { BAG, CHEST }
const LIMITS := {&"wood": 20, &"stone": 20, &"gardon": 20, &"axe": 1, &"rod": 1, &"fibre": 20, &"lantern": 1}
const TOOLS := [&"axe", &"rod"]
const UNIQUE := [&"axe", &"rod", &"lantern"]
var _bag: Array = []
var _chest: Array = []
var _selected: StringName = &""

func _init(bag_slots: int = 12, chest_slots: int = 16) -> void:
	_bag.resize(maxi(0, bag_slots))
	_chest.resize(maxi(0, chest_slots))

func _slots(container: int) -> Array:
	match container:
		Storage.BAG: return _bag
		Storage.CHEST: return _chest
	return []

func snapshot(container: int) -> Array:
	return _slots(container).duplicate(true)

func _count(slots: Array, item: StringName) -> int:
	var total := 0
	for slot in slots:
		if slot != null and slot.item == item:
			total += int(slot.count)
	return total

func count(container: int, item: StringName) -> int:
	return _count(_slots(container), item)

func selected_tool() -> StringName:
	return _selected

func select_tool(item: StringName) -> bool:
	if item != &"" and (not TOOLS.has(item) or count(Storage.BAG, item) == 0):
		return false
	if _selected != item:
		_selected = item
		changed.emit()
	return true

func _changed() -> void:
	if _selected != &"" and count(Storage.BAG, _selected) == 0:
		_selected = &""
	changed.emit()

func can_exchange(cost: Dictionary, gain: Dictionary) -> bool:
	return _prepare(cost, gain) != null

## Debit and credit are one operation; never consume ingredients without room.
func exchange(cost: Dictionary, gain: Dictionary) -> bool:
	var planned: Variant = _prepare(cost, gain)
	if planned == null:
		return false
	if planned != _bag:
		_bag = planned
		_changed()
	return true

func _prepare(cost: Dictionary, gain: Dictionary) -> Variant:
	var proposed := _bag.duplicate(true)
	for key: Variant in cost:
		if not _valid_quantity(key, cost[key]) or _count(proposed, StringName(key)) < int(cost[key]):
			return null
		var amount := int(cost[key])
		for i: int in range(proposed.size()-1, -1, -1):
			var source: Variant = proposed[i]
			if source == null or source.item != StringName(key):
				continue
			var moved := mini(amount, int(source.count))
			source.count -= moved
			amount -= moved
			if source.count == 0:
				proposed[i] = null
			if amount == 0:
				break
	for key: Variant in gain:
		if not _valid_quantity(key, gain[key]):
			return null
		var item := StringName(key)
		var amount := int(gain[key])
		if UNIQUE.has(item) and (_count(proposed, item) + _count(_chest, item) + amount > 1):
			return null
		var cap := int(LIMITS[item])
		for slot in proposed:
			if slot == null or slot.item != item:
				continue
			var fill := mini(cap - int(slot.count), amount)
			slot.count += fill
			amount -= fill
		for i: int in range(proposed.size()):
			if amount == 0:
				break
			if proposed[i] == null:
				var fill := mini(cap, amount)
				proposed[i] = {"item": item, "count": fill}
				amount -= fill
		if amount != 0:
			return null
	return proposed

func _valid_quantity(item: Variant, quantity: Variant) -> bool:
	return (item is String or item is StringName) and LIMITS.has(StringName(item)) and quantity is int and quantity > 0

## Move into an empty slot or merge compatible stacks; return the number moved.
func transfer(from_box: int, from_slot: int, to_box: int, to_slot: int, amount: int = 2147483647) -> int:
	var source := _slots(from_box)
	var target := _slots(to_box)
	if from_slot < 0 or from_slot >= source.size() or to_slot < 0 or to_slot >= target.size() or amount < 1:
		return 0
	if from_box == to_box and from_slot == to_slot:
		return 0
	var left: Variant = source[from_slot]
	var right: Variant = target[to_slot]
	if left == null or (right != null and right.item != left.item):
		return 0
	var room := int(LIMITS[left.item]) - (0 if right == null else int(right.count))
	var moved := mini(amount, mini(room, int(left.count)))
	if moved <= 0:
		return 0
	if right == null:
		target[to_slot] = {"item": left.item, "count": moved}
	else:
		right.count += moved
	left.count -= moved
	if left.count == 0:
		source[from_slot] = null
	_changed()
	return moved

## The profile coordinator has validated the entire snapshot before this call.
func restore_validated_profile(bag: Array, chest: Array, equipped: StringName) -> void:
	_bag = _native_slots(bag)
	_chest = _native_slots(chest)
	_selected = equipped
	changed.emit()

func _native_slots(rows: Array) -> Array:
	var slots := []
	for row in rows:
		slots.append(null if row == null else {"item": StringName(row.item), "count": int(row.count)})
	return slots
