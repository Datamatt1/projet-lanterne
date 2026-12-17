extends RefCounted
## Original paper-diorama residents. No imported assets required.

const COATS := ["#ac5942", "#406e74", "#746184", "#9d743e", "#6a7953", "#9c6870", "#4d6380", "#aa6e51"]
const SKINS := ["#e6b28b", "#bb8058", "#81543d", "#d5a187", "#a3674c", "#e7bb9c"]
const HAIRS := ["#35272a", "#594037", "#b07b47", "#47424a", "#786358", "#b5a396"]

static func make_resident(idx: int) -> Node3D:
	var figure := Node3D.new()
	figure.name = "Figurine"
	var coat := _ink(COATS[posmod(idx - 1, COATS.size())])
	var skin := _ink(SKINS[posmod(idx * 5, SKINS.size())])
	var hair := _ink(HAIRS[posmod(idx * 7 + idx / 4, HAIRS.size())])
	var leather := _ink("#49393b")
	var trousers := _ink("#4d4a50" if idx % 2 == 0 else "#595459")
	var trim := _ink("#f7d58d" if idx % 2 == 0 else "#e1c4a4")
	var black := _ink("#302830")
	var group := _pivot(figure, "Silhouette", Vector3.ZERO)
	group.scale *= 0.94 + 0.035 * float(idx % 5)

	var chest := _pivot(group, "Jacket", Vector3(0, .66, 0))
	_poly(chest, Vector3(0, .025, 0), Vector3(.35,.38,.25), coat)
	_poly(chest, Vector3(0, .164, .008), Vector3(.205,.09,.19), trim)
	_poly(chest, Vector3(.042, .09, .12), Vector3(.072,.11,.025), trim)
	for y in [-.025, -.10]:
		_poly(chest, Vector3(0,y,.126), Vector3(.026,.026,.015), trim)
	if idx % 4 == 2:
		_poly(chest, Vector3(-.14,-.095,-.09), Vector3(.15,.16,.13), leather)

	var head := _pivot(group, "Head", Vector3(0,.965,.017))
	_poly(head, Vector3.ZERO, Vector3(.28,.295,.25), skin)
	_poly(head, Vector3(0,.105,-.027), Vector3(.304,.17,.27), hair)
	_poly(head, Vector3(0,-.015,-.09), Vector3(.29,.194,.12), hair)
	_poly(head, Vector3(.076,.070,.080), Vector3(.15,.068,.084), hair)
	for side in [-1, 1]:
		_poly(head, Vector3(.141*side,-.014,0), Vector3(.053,.081,.055), skin)
		_poly(head, Vector3(.056*side,.010,.115), Vector3(.027,.037,.020), black)
	_poly(head, Vector3(0,-.04,.119), Vector3(.036,.054,.062), skin)
	match idx % 4:
		0:
			_poly(head,Vector3(0,.137,.018),Vector3(.34,.084,.307),coat)
			_poly(head,Vector3(0,.116,.135),Vector3(.24,.028,.14),leather)
		1:
			_poly(head,Vector3(-.1,-.046,-.104),Vector3(.12,.25,.123),hair)
		2:
			_poly(head,Vector3(0,-.096,.074),Vector3(.186,.108,.13),hair)
		3:
			_poly(head,Vector3(.015,.177,-.065),Vector3(.156,.103,.15),hair)

	for side in [-1, 1]:
		var suffix := "L" if side < 0 else "R"
		var leg := _pivot(group, "Leg"+suffix, Vector3(.082*side,.46,0))
		_poly(leg, Vector3(0,-.17,0), Vector3(.133,.34,.15), trousers)
		_poly(leg, Vector3(0,-.385,.035), Vector3(.146,.145,.22), leather)
		var arm := _pivot(group, "Arm"+suffix, Vector3(.206*side,.795,0))
		_poly(arm, Vector3(.016*side,-.098,0), Vector3(.125,.22,.145), coat)
		_poly(arm, Vector3(.016*side,-.204,0), Vector3(.109,.056,.124), trim)
		_poly(arm, Vector3(.016*side,-.252,0), Vector3(.098,.095,.105), skin)

	var animator := AnimationPlayer.new()
	animator.name = "AnimationPlayer"
	figure.add_child(animator)
	var clips := AnimationLibrary.new()
	clips.add_animation(&"Idle", _motion(.9, .04, true))
	clips.add_animation(&"Walk", _motion(.68, .47, false))
	clips.add_animation(&"Run", _motion(.48, .67, false))
	var wave := Animation.new()
	wave.length = .90
	_track(wave,"Silhouette/ArmR:rotation", [0.0,.22,.39,.56,.73,.9], [
		Vector3.ZERO, Vector3(-1.75,0,.62), Vector3(-1.57,0,.97), Vector3(-1.75,0,.56), Vector3(-1.61,0,.87), Vector3.ZERO])
	clips.add_animation(&"Wave", wave)
	animator.add_animation_library(&"", clips)
	return figure

static func _motion(duration: float, swing: float, idle: bool) -> Animation:
	var clip := Animation.new()
	clip.length = duration
	clip.loop_mode = Animation.LOOP_LINEAR
	var times := [0.0, duration*.25, duration*.5, duration*.75, duration]
	if idle:
		_track(clip, "Silhouette/Head:rotation", times, [Vector3.ZERO, Vector3(0,swing,.02), Vector3.ZERO, Vector3(0,-swing,-.02), Vector3.ZERO])
	else:
		for limb in ["LegL", "LegR", "ArmL", "ArmR"]:
			var v := Vector3(swing if limb in ["LegL","ArmR"] else -swing,0,0)
			_track(clip,"Silhouette/"+limb+":rotation",times,[Vector3.ZERO,v,Vector3.ZERO,-v,Vector3.ZERO])
	_track(clip,"Silhouette:position",times,[Vector3.ZERO,Vector3(0,.016 if idle else .034,0),Vector3.ZERO,Vector3(0,.016 if idle else .034,0),Vector3.ZERO])
	return clip

static func _track(clip: Animation, path: String, times: Array, values: Array) -> void:
	var track := clip.add_track(Animation.TYPE_VALUE)
	clip.track_set_path(track, NodePath(path))
	for i in times.size():
		clip.track_insert_key(track, times[i], values[i])

static func _ink(hex: String) -> StandardMaterial3D:
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color(hex)
	ink.roughness = 1.0
	return ink

static func _pivot(parent: Node3D, label: String, pos: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = label
	node.position = pos
	parent.add_child(node)
	return node

static func _poly(parent: Node3D, pos: Vector3, size: Vector3, ink: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 8
	mesh.rings = 4
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = ink
	piece.scale = size
	piece.position = pos
	parent.add_child(piece)