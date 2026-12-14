extends RefCounted
## Pure preview: no inventory, file IO, lighting or scene side-effects.
enum Result { OK, OUTSIDE, PROTECTED, OCCUPIED, ROUTE_BLOCKED, RESOURCE }
var playable: Rect2
var protected: Array[Rect2] = []
var fixed: Array[Rect2] = []
var current: Variant = null
var preview: Variant = null
var step := 0.25
var feet := Vector2(0.38, 0.30)
var tolerance := 0.04
## Optional actual-world path/terrain predicate. False is a distinct occupied reason.
var can_keep_routes := Callable()
var has_resource := Callable()

func start() -> void:
	preview = current

func inspect_at(raw: Vector2, rotated: bool) -> int:
	var position_on_grid := raw.snapped(Vector2.ONE * step)
	var size := feet if not rotated else Vector2(feet.y, feet.x)
	var base := Rect2(position_on_grid - size * 0.5, size).grow(tolerance)
	preview = {"center": position_on_grid, "rotated": rotated, "result": Result.OK}
	if not playable.encloses(base):
		preview.result = Result.OUTSIDE
	else:
		for zone in protected:
			if base.intersects(zone, true):
				preview.result = Result.PROTECTED
				break
		if preview.result == Result.OK:
			for zone in fixed:
				if base.intersects(zone, true):
					preview.result = Result.OCCUPIED
					break
	if preview.result == Result.OK and can_keep_routes.is_valid() and not bool(can_keep_routes.call(base)):
		preview.result = Result.ROUTE_BLOCKED
	if preview.result == Result.OK and has_resource.is_valid() and bool(has_resource.call(base)):
		preview.result = Result.RESOURCE
	return preview.result

func cancel() -> void:
	preview = null

func recheck() -> bool:
	if preview == null or preview.result != Result.OK:
		return false
	return inspect_at(preview.center, preview.rotated) == Result.OK

func accept() -> bool:
	if not recheck():
		return false
	current = preview.duplicate()
	preview = null
	return true
