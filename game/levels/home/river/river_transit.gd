extends Node3D
## The two maps share the player/camera/session. No scene reload or copied inventory.
const River := preload("res://levels/home/river/river_bank.tscn")
const FAR_SIDE := Vector3(161, 0, 0)
const REACH := 0.91
const RIVER_ZOOM := 12.7

var player: LanternePlayer
var rig: LanterneOrbitCamera
var forage: LanterneForageSession
var craft: Node
var cabin: Node
var outside_title: Label
var entrance: Node3D
var return_to_plot: Marker3D
var river: Node3D
var on_bank := false
var prompt: Label
var heading: Label
var foyer_return_hint: Label
var _return_from_delivery := false
var village_transit: Node
var back_yaw := 0.0
var back_zoom := 10.3

func _ready() -> void:
	river = River.instantiate()
	river.position = FAR_SIDE
	add_child(river)
	river.hide()
	return_to_plot = Marker3D.new()
	return_to_plot.name = "RetourParcelle"
	add_child(return_to_plot)
	return_to_plot.global_position = entrance.global_position + Vector3(-1.15, 0.02, -0.42)
	forage.empty_interact_requested.connect(cross)
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	var screen := Control.new()
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt = make_label(screen, "", false)
	heading = make_label(screen, "Berge des Saules", true)
	prompt.hide()
	heading.hide()
	foyer_return_hint = make_label(screen, "Retour au foyer : traverse le pont et suis le panneau « Parcelle ».", false)
	foyer_return_hint.name = "RetourAuFoyer"
	foyer_return_hint.set_anchors_preset(Control.PRESET_TOP_WIDE)
	foyer_return_hint.offset_left = 26
	foyer_return_hint.offset_right = -26
	foyer_return_hint.offset_top = 112
	foyer_return_hint.offset_bottom = 112
	foyer_return_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	foyer_return_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foyer_return_hint.hide()
	village_transit = preload("res://levels/village/village_transit.gd").new()
	village_transit.name = "VillageTransit"
	village_transit.bank = self
	add_child(village_transit)

func make_label(screen: Control, title: String, top: bool) -> Label:
	var label := Label.new()
	screen.add_child(label)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color("#ffe4b2"))
	label.add_theme_color_override("font_outline_color", Color("#19262e"))
	label.add_theme_constant_override("outline_size", 6)
	label.text = title
	if top:
		label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		label.offset_left = -282
		label.offset_right = -20
		label.offset_top = 18
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	else:
		label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		label.offset_left = -215
		label.offset_right = 215
		label.offset_top = -76
		label.offset_bottom = -42
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label

func set_foyer_return_hint(enabled: bool) -> void:
	_return_from_delivery = enabled
	if not enabled:
		foyer_return_hint.hide()

func _physics_process(_dt: float) -> void:
	foyer_return_hint.visible = _return_from_delivery and on_bank and not village_transit.active and not player.controls_suspended
	prompt.visible = can_cross() and forage.target_at(player.global_position) == null
	if prompt.visible:
		prompt.text = "F · Revenir sur la parcelle" if on_bank else "F · Suivre le chemin de la berge"

func can_cross() -> bool:
	if cabin.inside or craft.panel.visible or craft._is_near() or (is_instance_valid(village_transit) and village_transit.active):
		return false
	var marker: Marker3D = river.return_marker if on_bank else entrance
	var relative := player.global_position - marker.global_position
	return Vector2(relative.x, relative.z).length_squared() <= REACH * REACH and absf(relative.y) < 0.7

func cross() -> void:
	if not can_cross():
		return
	if on_bank:
		set_foyer_return_hint(false)
		place(return_to_plot.global_position, back_yaw, back_zoom)
	else:
		back_yaw = rig.yaw_goal
		back_zoom = rig.size_goal
		place(river.arrival.global_position, -0.38, RIVER_ZOOM)
	on_bank = not on_bank
	river.visible = on_bank
	heading.visible = on_bank
	outside_title.visible = not on_bank
	prompt.hide()

func place(where: Vector3, yaw: float, zoom: float) -> void:
	player.global_position = where
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	rig.snap_to_target(yaw)
	rig.size_goal = zoom
	rig.camera.size = zoom
	rig.camera.reset_physics_interpolation()
