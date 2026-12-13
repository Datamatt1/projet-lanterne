class_name LanternePlayer
extends CharacterBody3D
## Unité réutilisable ; la scène hôte choisit la caméra de référence.
signal interact_requested(actor: LanternePlayer)

@export_range(0.5, 10.0, 0.1) var speed: float = 4.2
@export var steering_camera: Camera3D
@onready var silhouette: Node3D = $Silhouette
@onready var left_foot: Node3D = $Silhouette/LeftFoot
@onready var right_foot: Node3D = $Silhouette/RightFoot
var gait := 0.0
var controls_suspended := false

func _physics_process(delta: float) -> void:
	var axis := Input.get_vector(&"lanterne_left", &"lanterne_right", &"lanterne_forward", &"lanterne_back")
	if controls_suspended:
		axis = Vector2.ZERO
	var wanted := Vector3(axis.x, 0, axis.y)
	if is_instance_valid(steering_camera):
		var right := steering_camera.global_basis.x
		var back := steering_camera.global_basis.z
		right.y = 0.0
		back.y = 0.0
		wanted = right.normalized() * axis.x + back.normalized() * axis.y
	velocity.x = wanted.x * speed
	velocity.z = wanted.z * speed
	velocity.y = -0.5 if is_on_floor() else velocity.y - 19.0 * delta
	var old_pos := global_position
	move_and_slide()
	var travelled := Vector2(global_position.x - old_pos.x, global_position.z - old_pos.z).length()
	if wanted.length_squared() > 0.001:
		silhouette.rotation.y = lerp_angle(silhouette.rotation.y, atan2(-wanted.x, -wanted.z), 1.0 - exp(-15.0 * delta))
	gait += travelled * 3.6
	var step := sin(gait) * 0.32 if travelled > 0.002 else 0.0
	left_foot.rotation.x = lerpf(left_foot.rotation.x, step, minf(delta * 14.0, 1.0))
	right_foot.rotation.x = -left_foot.rotation.x
	silhouette.position.y = lerpf(silhouette.position.y, absf(step) * 0.074, minf(delta * 14.0, 1.0))
	if not controls_suspended and Input.is_action_just_pressed(&"lanterne_interact"):
		interact_requested.emit(self)
