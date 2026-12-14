class_name LanterneForageSession
extends Node3D
## Stock léger propre à la partie. Pas de sauvegarde ou de recette de craft.

signal empty_interact_requested
signal action_completed

const REACH := 1.10
@export var player: LanternePlayer
@export var stock_label: Label
@export var prompt_label: Label
@export var feedback_label: Label

const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
var inventory := Ledger.new()
var interaction_override: Callable
var wood: int:
	get: return inventory.count(Ledger.Storage.BAG, &"wood")
var stone: int:
	get: return inventory.count(Ledger.Storage.BAG, &"stone")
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
	inventory.changed.connect(_update_stock)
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
	if actor != player or player.controls_suspended:
		return
	var spot := target_at(actor.global_position)
	if spot == null:
		if interaction_override.is_valid() and interaction_override.call():
			return
		empty_interact_requested.emit()
		return
	var item := &"wood" if spot.material_kind == LanterneForageSpot.MaterialKind.WOOD else &"stone"
	if not inventory.exchange({}, {item: 1}):
		_feedback("Sac plein · La ressource reste ici.")
		return
	_taken[spot.pickup_id] = true
	spot.hide()
	_feedback("+1 %s" % spot.material_label().to_lower())
	action_completed.emit()

func _feedback(message: String) -> void:
	feedback_label.text = message
	feedback_label.show()
	_feedback_time = 1.35

func set_stock(remaining: Vector2i) -> void:
	# Compatibility for the older acceptance scripts; in-game actions use transactions.
	var cost := {}
	var gain := {}
	var changes := {&"wood": remaining.x - wood, &"stone": remaining.y - stone}
	for item: StringName in changes:
		var difference := int(changes[item])
		if difference < 0:
			cost[item] = -difference
		elif difference > 0:
			gain[item] = difference
	inventory.exchange(cost, gain)
	_feedback_time = 0.0
	feedback_label.hide()
	_update_stock()

func _update_stock() -> void:
	stock_label.text = "Bois  %d     Pierre  %d" % [wood, stone]

func pickup_ids() -> Array:
	var result := []
	for spot in _spots:
		result.append(String(spot.pickup_id))
	return result

func collected_ids() -> Array:
	var result := []
	for spot in _spots:
		if _taken.has(spot.pickup_id):
			result.append(String(spot.pickup_id))
	return result

func restore_collected(ids: Array) -> void:
	_taken.clear()
	for spot in _spots:
		var collected := String(spot.pickup_id) in ids
		if collected:
			_taken[spot.pickup_id] = true
		spot.visible = not collected
