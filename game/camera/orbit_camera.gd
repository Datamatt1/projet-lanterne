class_name LanterneOrbitCamera
extends Node3D
## À placer dans une scène hôte et à cibler sur un Node3D indépendant.
@export var target: Node3D
@export var initial_yaw := -0.34
@export var initial_size := 10.3
@export var height := 8.6
@export var distance := 10.3
@onready var camera: Camera3D = $Camera3D
var yaw_goal := 0.0
var yaw := 0.0
var size_goal := 10.3
var focus := Vector3.ZERO

func _ready() -> void:
	snap_to_target(initial_yaw)

func snap_to_target(angle: float) -> void:
	yaw_goal = angle
	yaw = angle
	size_goal = initial_size
	if is_instance_valid(target):
		focus = target.global_position + Vector3.UP * 0.53
	camera.size = initial_size
	position_camera()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed(&"lanterne_orbit_left"):
		yaw_goal -= PI * 0.25
	if Input.is_action_just_pressed(&"lanterne_orbit_right"):
		yaw_goal += PI * 0.25
	if Input.is_action_just_pressed(&"lanterne_zoom_in"):
		size_goal = maxf(6.3, size_goal - 0.85)
	if Input.is_action_just_pressed(&"lanterne_zoom_out"):
		size_goal = minf(16.0, size_goal + 0.85)
	var damping := 1.0 - exp(-9.0 * delta)
	yaw = lerp_angle(yaw, yaw_goal, damping)
	camera.size = lerpf(camera.size, size_goal, damping)
	if is_instance_valid(target):
		focus = focus.lerp(target.global_position + Vector3.UP * 0.53, damping)
	position_camera()

func position_camera() -> void:
	camera.global_position = focus + Vector3(0, height, distance).rotated(Vector3.UP, yaw)
	camera.look_at(focus)
