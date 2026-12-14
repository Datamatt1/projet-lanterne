extends RefCounted
## Site checks run in the actual parcel during preview and just before a transaction.
const Preview = preload("res://levels/home/decoration/pose_preview.gd")
const SITE := Rect2(-6.8, -4.85, 13.6, 9.65)
const WALK_MARGIN := 0.53
const SHAPE_HEIGHT := 0.76
var rules = Preview.new()
var parcel: Node3D
var replaced_body: RID
var shape := BoxShape3D.new()
var forage: LanterneForageSession
var pickup_bounds: Dictionary[StringName, Rect2] = {}

func _init(home: Node3D) -> void:
	parcel = home
	rules.playable = SITE
	var doorway := _xz(home.get_node("CottageTransit").return_point)
	var arrival := _xz(home.get_node("Plot/Markers/ArrivalFromVillage").global_position)
	var bench := _xz(home.get_node("Plot/Accessories/Workbench").global_position)
	var east := _xz(home.get_node("EastTrail/TrailEnd").global_position)
	var junction := Vector2(2.40, 1.12)
	# Conservative walkway reservations: preserve passages to the door, bench and east.
	rules.protected.assign([
		Rect2(doorway - Vector2(0.73, 1.2), Vector2(1.46, 1.94)),
		Rect2(bench - Vector2(1.08, 0.48), Vector2(2.16, 1.63)),
		Rect2(arrival - Vector2(0.72, 0.72), Vector2(1.44, 1.44)),
		_corridor(doorway, junction), _corridor(junction, east),
		_corridor(junction, Vector2(bench.x, bench.y + 0.85)),
		_corridor(arrival, Vector2(junction.x, 3.35)),
	])
	# Réserver la seule zone matérialisée par quatre piquets pour le futur appentis.
	var expansion := home.get_node("Plot/ExpansionPlot")
	var first := _xz(expansion.get_node("Peg00").global_position)
	var opposite := _xz(expansion.get_node("Peg11").global_position)
	rules.protected.append(Rect2(first.min(opposite), first.max(opposite) - first.min(opposite)).grow(0.13))
	rules.can_keep_routes = _physical_clear
	rules.has_resource = _overlaps_resource
	forage = home.get_node("Forage")
	# Static pick-up meshes can have no collider. Cache their actual, rotated
	# footprint once, but check the session's collected state on every attempt.
	for child: Node in forage.get_children():
		var spot := child as LanterneForageSpot
		if spot == null:
			continue
		var bounds := Rect2()
		var has_mesh := false
		for node: Node in spot.find_children("*", "MeshInstance3D", true, false):
			var part := node as MeshInstance3D
			if part.mesh == null:
				continue
			var world := part.global_transform * part.get_aabb()
			var surface := Rect2(_xz(world.position), _xz(world.size))
			bounds = bounds.merge(surface) if has_mesh else surface
			has_mesh = true
		if has_mesh:
			pickup_bounds[spot.pickup_id] = bounds

func _overlaps_resource(base: Rect2) -> bool:
	for pickup_id: StringName in pickup_bounds:
		if not forage.was_collected(pickup_id) and base.intersects(pickup_bounds[pickup_id], true):
			return true
	return false

func inspect(at: Vector3, rotated: bool) -> int:
	return rules.inspect_at(_xz(at), rotated)

func _physical_clear(base: Rect2) -> bool:
	# Leave the ground below the query; include existing props, player and trees.
	shape.size = Vector3(base.size.x, SHAPE_HEIGHT, base.size.y)
	var center := base.get_center()
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = Vector3(center.x, SHAPE_HEIGHT * 0.5 + 0.065, center.y)
	query.collide_with_bodies = true
	if replaced_body.is_valid():
		query.exclude = [replaced_body]
	return parcel.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _corridor(a: Vector2, b: Vector2) -> Rect2:
	return Rect2(a.min(b), a.max(b) - a.min(b)).grow(WALK_MARGIN)

func _xz(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)
