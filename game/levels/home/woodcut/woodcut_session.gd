extends Node3D

signal action_completed
## Deux arbres de la parcelle, avec une seule voie d'accès au stock de session.
const TreeProp = preload("res://levels/home/woodcut/tree_prop.gd")
var player: LanternePlayer
var forage: LanterneForageSession
var craft: Node
var parcel: Node3D
var trees: Array[Node3D] = []
var prompt: Label
var cue_time := 0.0
var cue := ""
var credited: Dictionary[StringName, bool] = {}
var pending: Dictionary[StringName, int] = {}
var swing: Tween

func _ready() -> void:
	_replace_tree("PaperTree04", "Trunk4", &"home.tree.north", 0)
	_replace_tree("PaperTree09", "Trunk9", &"home.tree.east", 2)
	forage.empty_interact_requested.connect(_handle_interaction)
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
	prompt.add_theme_color_override("font_color", Color("#ffe0aa"))
	prompt.add_theme_constant_override("outline_size", 6)
	prompt.add_theme_color_override("font_outline_color", Color("#19262e"))
	prompt.add_theme_font_size_override("font_size", 20)
	prompt.hide()

func _replace_tree(model_name: String, collider_name: String, id: StringName, variant: int) -> void:
	var model := parcel.get_node("Plot/Grove/" + model_name) as Node3D
	var legacy := parcel.get_node("PlotTrees/" + collider_name) as CollisionShape3D
	var tree := TreeProp.new()
	tree.name = ("NorthWillow" if variant == 0 else "EastWillow")
	tree.tree_id = id
	tree.variant = variant
	tree.position = to_local(Vector3(legacy.global_position.x, model.global_position.y, legacy.global_position.z))
	model.hide()
	legacy.disabled = true
	add_child(tree)
	trees.append(tree)
	tree.felled.connect(_credit_drop)

func target():
	var best := TreeProp.REACH * TreeProp.REACH
	var nearest = null
	for tree in trees:
		if tree.chopped:
			continue
		var distance := player.global_position.distance_squared_to(tree.global_position)
		if distance <= best and (nearest == null or distance < best):
			nearest = tree
			best = distance
	return nearest

func _physics_process(delta: float) -> void:
	cue_time = maxf(0.0, cue_time - delta)
	var tree = target()
	var drop := _pending_near()
	var busy: bool = craft.panel.visible or craft._is_near() or forage.target_at(player.global_position) != null
	prompt.visible = not busy and (tree != null or drop != &"" or cue_time > 0.0)
	if busy:
		return
	if cue_time > 0.0:
		prompt.text = cue
	elif drop != &"":
		prompt.text = "F · Ramasser le bois au pied de la souche"
	elif tree != null:
		prompt.text = "F · Couper %d/%d" % [tree.hits, TreeProp.CUTS] if craft.recipe.equipped else "Équipe la hache à l’établi"

func _handle_interaction() -> void:
	if craft.panel.visible or craft._is_near() or player.controls_suspended:
		return
	var drop := _pending_near()
	if drop != &"":
		_credit_drop(drop, pending[drop])
		return
	var tree = target()
	if tree == null:
		return
	if not craft.recipe.equipped:
		cue = "Il faut une hache équipée"
		cue_time = 0.72
		return
	if tree.strike(player.global_position, true):
		_animate_swing()

func _credit_drop(id: StringName, count: int) -> void:
	if credited.has(id):
		return
	if not forage.inventory.exchange({}, {&"wood": count}):
		var new_drop := not pending.has(id)
		pending[id] = count
		cue = "Sac plein · Le bois reste à la souche"
		cue_time = 1.55
		if new_drop:
			action_completed.emit()
		return
	pending.erase(id)
	credited[id] = true
	cue = "+%d bois · Arbre abattu" % count
	cue_time = 1.55
	action_completed.emit()

func _pending_near() -> StringName:
	for tree in trees:
		if pending.has(tree.tree_id) and player.global_position.distance_squared_to(tree.global_position) <= TreeProp.REACH * TreeProp.REACH:
			return tree.tree_id
	return &""

func _animate_swing() -> void:
	if swing != null and swing.is_running():
		swing.kill()
	var axe := craft.axe as Node3D
	var neutral := Vector3(-24.0, -16.0, -24.0)
	swing = create_tween().set_trans(Tween.TRANS_SINE)
	swing.tween_property(axe, "rotation_degrees", Vector3(-80, -16, -24), 0.08)
	swing.tween_property(axe, "rotation_degrees", Vector3(23, -16, -10), 0.10)
	swing.tween_property(axe, "rotation_degrees", neutral, 0.17)
func allowed_tree_ids() -> Dictionary:
	var ids := {}
	for tree in trees:
		ids[String(tree.tree_id)] = TreeProp.WOOD
	return ids

func felled_ids() -> Array:
	var ids := []
	for tree in trees:
		if tree.chopped:
			ids.append(String(tree.tree_id))
	return ids

func pending_wood() -> Dictionary:
	var result := {}
	for id in pending:
		result[String(id)] = pending[id]
	return result

func restore_felled(ids: Array, drops: Dictionary) -> void:
	for tree in trees:
		var id := String(tree.tree_id)
		if not id in ids:
			continue
		tree.restore_stump()
		if drops.has(id):
			pending[tree.tree_id] = drops[id]
		else:
			credited[tree.tree_id] = true
