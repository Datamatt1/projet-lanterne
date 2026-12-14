extends Node3D
## Adaptateur du modèle fourni. Les contrôles et les collisions restent au joueur.
const PALM_R := Vector3(-0.0064, 0.04, -0.055)
const PALM_L := Vector3(0.0036, 0.04, -0.055)

@onready var rig: Skeleton3D = $Scout/Saules/Skeleton3D
@onready var clips: AnimationPlayer = $Scout/AnimationPlayer
@onready var actor := get_parent() as CharacterBody3D
@onready var hands: Array[Node3D] = [$LHand, $RHand]
var hand_rest: Array[Vector3] = []
var running := false

func _ready() -> void:
	clips.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for hand in hands:
		hand_rest.append(hand.position)
	for clip in [&"Idle", &"Walk", &"Run"]:
		clips.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	clips.play(&"Idle")
	clips.advance(0.0)

func _process(delta: float) -> void:
	var real_speed := Vector2(actor.get_real_velocity().x, actor.get_real_velocity().z).length()
	running = real_speed > (0.065 if running else 0.12)
	var clip := &"Run" if real_speed > 3.2 else &"Walk"
	if not running:
		clip = &"Idle"
	clips.speed_scale = clampf(real_speed / (4.2 if clip == &"Run" else 2.4), 0.65, 1.25) if running else 1.0
	if clips.current_animation != clip:
		clips.play(clip, 0.14)
	clips.advance(delta)
	var axe := get_node_or_null("EquippedStoneAxe") as Node3D
	for i in range(2):
		var right := i == 1
		var upper := rig.find_bone(&"ArmR" if right else &"ArmL")
		var forearm := rig.find_bone(&"ElbowR" if right else &"ElbowL")
		var socket := hands[i]
		var grip := PALM_R if right else PALM_L
		var posed := socket.position.distance_squared_to(hand_rest[i]) > 0.000025
		var holding_axe := right and is_instance_valid(axe) and axe.visible
		if posed or holding_axe:
			var target := rig.to_local(socket.global_position)
			_aim_hand(upper, forearm, grip, target)
		if holding_axe:
			axe.position = to_local(rig.to_global(rig.get_bone_global_pose(forearm) * grip))

## Paume effectivement dessinée par le squelette, même si la cible de pose est hors d’atteinte.
func right_tool_grip_world() -> Vector3:
	var elbow := rig.find_bone(&"ElbowR")
	return rig.to_global(rig.get_bone_global_pose(elbow) * PALM_R)

func _aim_hand(upper: int, forearm: int, grip: Vector3, target: Vector3) -> void:
	var shoulder := rig.get_bone_global_pose(upper)
	var elbow := rig.get_bone_global_pose(forearm)
	var upper_len := shoulder.origin.distance_to(elbow.origin)
	var lower_len := grip.length()
	var ray := target - shoulder.origin
	if ray.length_squared() < 0.000001:
		return
	var axis := ray.normalized()
	var reach := clampf(ray.length(), absf(upper_len - lower_len) + 0.0005, upper_len + lower_len - 0.0005)
	var bend := Vector3(signf(shoulder.origin.x), -0.8, 0.0)
	bend = (bend - axis * bend.dot(axis)).normalized()
	if bend.length_squared() < 0.5:
		bend = axis.cross(Vector3.FORWARD).normalized()
	var along := (upper_len * upper_len - lower_len * lower_len + reach * reach) / (2.0 * reach)
	var joint := shoulder.origin + axis * along + bend * sqrt(maxf(upper_len * upper_len - along * along, 0.0))
	shoulder.basis = Basis(Quaternion((elbow.origin - shoulder.origin).normalized(), (joint - shoulder.origin).normalized())) * shoulder.basis
	rig.set_bone_global_pose(upper, shoulder)
	elbow = rig.get_bone_global_pose(forearm)
	var toward := shoulder.origin + axis * reach - elbow.origin
	if toward.length_squared() > 0.000001:
		elbow.basis = Basis(Quaternion((elbow.basis * grip).normalized(), toward.normalized())) * elbow.basis
		rig.set_bone_global_pose(forearm, elbow)
