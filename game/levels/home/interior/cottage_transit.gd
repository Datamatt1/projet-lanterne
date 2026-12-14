extends Node3D
## Le même joueur et le même stock restent vivants pendant le passage de la porte.
const Cottage = preload("res://levels/home/interior/cottage_room.tscn")
const INTERIOR_ORIGIN := Vector3(96, 0, 0)
const REACH := 0.94
const INTERIOR_ZOOM := 10.1
var player: LanternePlayer
var rig: LanterneOrbitCamera
var forage: LanterneForageSession
var craft: Node
var entrance := Vector3.ZERO
var return_point := Vector3.ZERO
var inside := false
var room: Node3D
var prompt: Label
var heading: Label
var exterior_title: Label
var outside_yaw := 0.0
var outside_zoom := 10.3

func _ready() -> void:
	room = Cottage.instantiate()
	room.position = INTERIOR_ORIGIN
	add_child(room)
	forage.empty_interact_requested.connect(_cross_if_near)
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	var screen := Control.new()
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt = Label.new()
	screen.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.offset_left = -192
	prompt.offset_right = 192
	prompt.offset_top = -76
	prompt.offset_bottom = -42
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_style(prompt)
	prompt.hide()
	heading = Label.new()
	screen.add_child(heading)
	heading.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	heading.offset_left = -262
	heading.offset_right = -20
	heading.offset_top = 18
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heading.text = "Foyer des Saules"
	_label_style(heading)
	heading.hide()

func _label_style(label: Label) -> void:
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color("#ffe4b2"))
	label.add_theme_color_override("font_outline_color", Color("#19262e"))
	label.add_theme_constant_override("outline_size", 6)

func _physics_process(_delta: float) -> void:
	prompt.visible = _can_cross() and not craft.panel.visible and not craft._is_near() and forage.target_at(player.global_position) == null
	if prompt.visible:
		prompt.text = "F · Revenir sur la parcelle" if inside else "F · Entrer dans la maison"

func _can_cross() -> bool:
	var destination: Vector3 = room.exit_marker.global_position if inside else entrance
	var delta := player.global_position - destination
	return Vector2(delta.x, delta.z).length_squared() <= REACH * REACH and absf(delta.y) < 0.8

func _cross_if_near() -> void:
	if not _can_cross() or craft.panel.visible or craft._is_near():
		return
	if inside:
		_place(return_point, outside_yaw, outside_zoom)
	else:
		outside_yaw = rig.yaw_goal
		outside_zoom = rig.size_goal
		_place(room.arrival.global_position, 0.51, INTERIOR_ZOOM)
	inside = not inside
	heading.visible = inside
	if exterior_title != null:
		exterior_title.visible = not inside
	prompt.hide()

func _place(position_in_world: Vector3, yaw: float, zoom: float) -> void:
	player.global_position = position_in_world
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	rig.snap_to_target(yaw)
	rig.size_goal = zoom
	rig.camera.size = zoom
	rig.camera.reset_physics_interpolation()