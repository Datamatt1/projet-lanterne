extends Node3D
## Arbre papier autonome. Le monde est seul responsable d'ajouter le butin.
signal felled(pickup_id: StringName, wood: int)

const CUTS := 3
const WOOD := 3
const REACH := 1.4
const BEAT_MS := 390
@export var tree_id: StringName
@export var variant := 0
var hits := 0
var chopped := false
var falling := false
var last_hit_ms := -BEAT_MS
var crown: Node3D
var stump: Node3D
var collision: CollisionShape3D
var sound: AudioStreamPlayer3D

func _ready() -> void:
	stump = Node3D.new()
	add_child(stump)
	_bark(stump, 0.19, 0.21, 0.33, Vector3(0, 0.165, 0), Color("#6a4b41"))
	_bark(stump, 0.166, 0.178, 0.012, Vector3(0, 0.336, 0), Color("#c9905b"))
	_bark(stump, 0.105, 0.11, 0.006, Vector3(0, 0.344, 0), Color("#a9704e"))
	_bark(stump, 0.047, 0.055, 0.004, Vector3(0, 0.348, 0), Color("#d8a56e"))
	crown = Node3D.new()
	crown.position.y = 0.30
	add_child(crown)
	_bark(crown, 0.095, 0.184, 1.62, Vector3(0, 0.81, 0), Color("#745449"))
	_branch(Vector3(0, 0.58, 0), Vector3(0.54, 1.62, 0.14), 0.055, 0.10)
	_branch(Vector3(0, 0.90, 0), Vector3(-0.49, 1.59, -0.22), 0.042, 0.082)
	var r := RandomNumberGenerator.new()
	r.seed = 24621 + variant * 116
	var palette := [Color("#355876"), Color("#557d92"), Color("#73969d"), Color("#416b79")]
	for i in range(7):
		var angle := i * TAU / 7.0 + r.randf_range(-0.2, 0.2)
		var radius := r.randf_range(0.26, 0.72)
		var pos := Vector3(radius * cos(angle), r.randf_range(1.63, 2.26), radius * sin(angle))
		_leaf(pos, Vector3(r.randf_range(0.52, 0.76), r.randf_range(0.46, 0.63), r.randf_range(0.47, 0.71)), palette[(i + variant) % palette.size()], angle)
	_leaf(Vector3(-0.05, 2.34, 0.04), Vector3(0.75, 0.55, 0.67), palette[(variant + 1) % palette.size()], 0.3)
	var body := StaticBody3D.new()
	add_child(body)
	collision = CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.19
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	body.add_child(collision)
	sound = AudioStreamPlayer3D.new()
	sound.unit_size = 1.1
	sound.volume_db = -11.0
	sound.stream = _thunk()
	add_child(sound)

func strike(actor_position: Vector3, axe_equipped: bool, now_ms: int = -1) -> bool:
	if not axe_equipped or chopped or tree_id == &"":
		return false
	if actor_position.distance_squared_to(global_position) > REACH * REACH:
		return false
	if now_ms < 0:
		now_ms = Time.get_ticks_msec()
	if now_ms - last_hit_ms < BEAT_MS:
		return false
	last_hit_ms = now_ms
	hits += 1
	sound.pitch_scale = 0.88 if hits == CUTS else 1.0 + 0.07 * hits
	if DisplayServer.get_name() != "headless":
		sound.play()
	if hits < CUTS:
		var rest := crown.rotation
		var sway := create_tween().set_trans(Tween.TRANS_SINE)
		sway.tween_property(crown, "rotation", rest + Vector3(0.025, 0, -0.041), 0.085)
		sway.tween_property(crown, "rotation", rest, 0.20)
	else:
		chopped = true
		falling = true
		var away := global_position - actor_position
		var roll := -1.43 if away.x >= 0 else 1.43
		var t := create_tween()
		t.tween_property(crown, "rotation:z", roll, 0.60).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_interval(0.22)
		t.tween_callback(_settle)
		felled.emit(tree_id, WOOD)
	return true

func _settle() -> void:
	crown.hide()
	falling = false
	var low_shape := CylinderShape3D.new()
	low_shape.radius = 0.20
	low_shape.height = 0.34
	collision.shape = low_shape
	collision.position.y = 0.17

func _branch(a: Vector3, b: Vector3, r_top: float, r_bottom: float) -> void:
	var mesh := _bark(crown, r_top, r_bottom, a.distance_to(b), (a + b) / 2.0, Color("#6e4e44"))
	mesh.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))

func _bark(group: Node3D, upper: float, lower: float, height: float, offset: Vector3, tint: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = upper
	mesh.bottom_radius = lower
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 0
	return _piece(group, mesh, offset, tint)

func _leaf(offset: Vector3, size: Vector3, tint: Color, angle: float) -> void:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 7
	mesh.rings = 3
	var lobe := _piece(crown, mesh, offset, tint)
	lobe.scale = size
	lobe.rotation.y = angle

func _piece(group: Node3D, mesh: Mesh, offset: Vector3, tint: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = offset
	var ink := StandardMaterial3D.new()
	ink.albedo_color = tint
	ink.roughness = 0.93
	part.material_override = ink
	group.add_child(part)
	return part

func _thunk() -> AudioStreamWAV:
	const RATE := 22050
	var frames := int(RATE * 0.16)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6861
	for i in range(frames):
		var t := float(i) / RATE
		var wave := sin(TAU * (138.0 * t - 135.0 * t * t)) * exp(-t * 29.0)
		wave = wave * 0.7 + rng.randf_range(-0.4, 0.4) * exp(-t * 94.0)
		var pcm := clampi(int(wave * 27000.0), -32768, 32767)
		data.encode_s16(i * 2, pcm)
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = RATE
	wave.data = data
	return wave
## Called only on startup, never emits a reward.
func restore_stump() -> void:
	hits = CUTS
	chopped = true
	_settle()
