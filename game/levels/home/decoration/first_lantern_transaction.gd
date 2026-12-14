extends RefCounted
## Contrat de session pour le raccord #39. L'adaptateur sauvegarde après committed.
signal committed
const Ledger = preload("res://levels/home/inventory/inventory_ledger.gd")
const Preview = preload("res://levels/home/decoration/pose_preview.gd")
const ITEM := &"lantern"
const COST := {&"wood": 1, &"stone": 1}
var ledger: Ledger
var pose := Preview.new()
var _busy := false

func _init(inventory: Ledger) -> void:
	ledger = inventory

func craft() -> bool:
	if _busy or pose.current != null:
		return false
	_busy = true
	var exchanged := ledger.exchange(COST, {ITEM: 1})
	if exchanged:
		committed.emit()
	_busy = false
	return exchanged

func confirm() -> bool:
	if _busy or not pose.recheck():
		return false
	var moving := pose.current != null
	_busy = true
	if not moving:
		if not ledger.can_exchange({ITEM: 1}, {}):
			_busy = false
			return false
		var candidate: Dictionary = pose.preview.duplicate()
		# Afficher l'état final aux observateurs du signal inventaire.
		pose.current = candidate
		if not ledger.exchange({ITEM: 1}, {}):
			pose.current = null
			_busy = false
			return false
		pose.preview = null
	else:
		if not pose.accept():
			_busy = false
			return false
	committed.emit()
	_busy = false
	return true

func cancel() -> void:
	if not _busy:
		pose.cancel()
