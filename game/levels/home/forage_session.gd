class_name LanterneForageSession
extends Node3D
## Stock léger propre à la partie. Pas de sauvegarde ou de recette de craft.

signal empty_interact_requested

const REACH := 1.10
@export var player: LanternePlayer
@export var stock_label: Label
@export var prompt_label: Label
@export var feedback_label: Label

var wood := 0
var stone := 0
var _taken: Dictionary[StringName, bool] = {}
var _spots: Array[LanterneForageSpot] = []
var _feedback_time := 0.0

func _ready() -> void:
	var ids: Dictionary[StringName, bool] = {}
	for child in get_children():
		var spot := child as LanterneForageSpot
		if spot == null:
			continue
		if spot.pickup_id == &"" or ids.has(spot.pickup_id):
			push_error("Identifiant de ressource absent ou dupliqué : %s" % spot.name)
			continue
		ids[spot.pickup_id] = true
		_spots.append(spot)
	player.interact_requested.connect(_collect)
	_update_stock()
	feedback_label.hide()
	prompt_label.hide()

func _physics_process(delta: float) -> void:
	var spot := target_at(player.global_position)
	if spot != null:
		var action := "F · Ramasser — %s" % spot.material_label()
		if prompt_label.text != action:
			prompt_label.text = action
	prompt_label.visible = spot != null
	_feedback_time = maxf(0.0, _feedback_time - delta)
	feedback_label.visible = _feedback_time > 0.0

func target_at(point: Vector3) -> LanterneForageSpot:
	var closest: LanterneForageSpot
	var best := REACH * REACH
	for spot in _spots:
		if _taken.has(spot.pickup_id):
			continue
		var distance := point.distance_squared_to(spot.global_position)
		if distance <= best and (closest == null or distance < best):
			closest = spot
			best = distance
	return closest

func was_collected(pickup_id: StringName) -> bool:
	return _taken.has(pickup_id)

func _collect(actor: LanternePlayer) -> void:
	if actor != player:
		return
	var spot := target_at(actor.global_position)
	if spot == null:
		empty_interact_requested.emit()
		return
	_taken[spot.pickup_id] = true
	if spot.material_kind == LanterneForageSpot.MaterialKind.WOOD:
		wood += 1
	else:
		stone += 1
	spot.hide()
	_update_stock()
	feedback_label.text = "+1 %s" % spot.material_label().to_lower()
	feedback_label.show()
	_feedback_time = 1.35

func set_stock(remaining: Vector2i) -> void:
	wood = remaining.x
	stone = remaining.y
	_feedback_time = 0.0
	feedback_label.hide()
	_update_stock()

func _update_stock() -> void:
	stock_label.text = "Bois  %d     Pierre  %d" % [wood, stone]
