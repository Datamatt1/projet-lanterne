extends RefCounted
## Règles du prototype : valider toutes les conditions avant de dépenser.
var wood := 0
var stone := 0
var lanterns := 0
var lantern_placed := false
var extended := false
var harvested: Dictionary = {}

func harvest(id: StringName, kind: StringName, amount: int) -> bool:
	if id.is_empty() or harvested.has(id) or amount <= 0 or kind not in [&"wood",&"stone"]:
		return false
	harvested[id] = true
	if kind == &"wood":
		wood += amount
	else:
		stone += amount
	return true

func spend(w: int,s: int) -> bool:
	if wood<w or stone<s or w<0 or s<0:
		return false
	wood -= w
	stone -= s
	return true

func craft() -> bool:
	if lantern_placed or lanterns>0 or not spend(2,1):
		return false
	lanterns += 1
	return true

func place_lantern() -> bool:
	if lantern_placed or lanterns<1:
		return false
	lanterns -= 1
	lantern_placed = true
	return true

func extend_house() -> bool:
	if not lantern_placed or extended or not spend(3,1):
		return false
	extended = true
	return true
