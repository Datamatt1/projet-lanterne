extends Node

signal action_completed
## Etabli de la première soirée et retour visuel d'équipement.
const Recipe = preload("res://levels/home/craft/axe_recipe.gd")
const Prop = preload("res://levels/home/craft/axe_prop.gd")
const Lantern = preload("res://levels/home/decoration/first_lantern_transaction.gd")
const Shelter = preload("res://levels/home/appentis/appentis_session.gd")
const REACH := 1.28
const AXE_COST := {&"wood": Recipe.WOOD_COST, &"stone": Recipe.STONE_COST}
const AXE_GAIN := {&"axe": 1}
const ROD_COST := {&"wood": 1, &"fibre": 1}
const ROD_GAIN := {&"rod": 1}
var rod_button: Button
var lantern_button: Button
var decoration: Node
var expansion: Node
var expansion_button: Button
var recipe := Recipe.new()
var player: LanternePlayer
var forage: LanterneForageSession
var bench: Node3D
var prompt: Label
var panel: PanelContainer
var stock: Label
var guidance: Label
var craft_button: Button
var equip_button: Button
var close_button: Button
var axe: Node3D
var rod_status: Label
var lantern_status: Label
var expansion_status: Label

func _ready() -> void:
	forage.empty_interact_requested.connect(_open_if_near)
	axe = Prop.new()
	axe.name = "EquippedStoneAxe"
	axe.position = Vector3(0.35, 0.39, -0.07)
	axe.rotation_degrees = Vector3(-24.0, -16.0, -24.0)
	player.silhouette.add_child(axe)
	axe.hide()
	_build_ui()
	forage.inventory.changed.connect(_sync_tools)
	_sync_tools()

func _is_near() -> bool:
	return player.global_position.distance_squared_to(bench.global_position) <= REACH * REACH

func _physics_process(_delta: float) -> void:
	prompt.visible = not player.controls_suspended and not panel.visible and _is_near() and forage.target_at(player.global_position) == null

func _input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event.is_action_pressed(&"ui_focus_next") or event.is_action_pressed(&"ui_focus_prev"):
		var selected := _next_button(get_viewport().gui_get_focus_owner(), -1 if event.is_action_pressed(&"ui_focus_prev") else 1)
		selected.grab_focus()
		get_viewport().set_input_as_handled()

func _next_button(previous: Control, direction: int) -> Button:
	var options: Array[Button] = [craft_button, equip_button, rod_button, lantern_button, expansion_button, close_button]
	var start := options.find(previous)
	if start < 0 and direction < 0:
		start = 0
	for offset in range(1, options.size() + 1):
		var candidate := options[posmod(start + direction * offset, options.size())]
		if not candidate.disabled:
			return candidate
	return close_button

func _unhandled_input(event: InputEvent) -> void:
	if panel.visible and event.is_action_pressed(&"ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()

func _open_if_near() -> void:
	if _is_near() and not panel.visible and not player.controls_suspended:
		player.controls_suspended = true
		prompt.hide()
		panel.show()
		_refresh()
		_next_button(null, 1).grab_focus()

func _close() -> void:
	panel.hide()
	player.controls_suspended = false

func _craft() -> void:
	if not panel.visible or not forage.inventory.exchange(AXE_COST, AXE_GAIN):
		return
	_refresh()
	equip_button.grab_focus()
	action_completed.emit()

func _craft_rod() -> void:
	if panel.visible and forage.inventory.exchange(ROD_COST, ROD_GAIN):
		_refresh()
		guidance.text = "Canne dans le sac. La berge est au bout du chemin de l’Est."
		action_completed.emit()

func _craft_lantern() -> void:
	if panel.visible and decoration != null and decoration.craft_lantern():
		_refresh()
		guidance.text = "Lanterne dans le sac. Ferme l’établi, puis appuie sur G pour la poser."

func _build_expansion() -> void:
	if panel.visible and expansion != null and expansion.build():
		_refresh()
		guidance.text = "Abri construit, derrière l’établi."

func _equip() -> void:
	if not panel.visible:
		return
	var picked := &"" if recipe.equipped else &"axe"
	var before := forage.inventory.selected_tool()
	forage.inventory.select_tool(picked)
	if forage.inventory.selected_tool() != before:
		action_completed.emit()

func _sync_tools() -> void:
	var bag := forage.inventory.count(forage.Ledger.Storage.BAG, &"axe")
	var stored := forage.inventory.count(forage.Ledger.Storage.CHEST, &"axe")
	recipe.crafted = bag + stored > 0
	recipe.equipped = forage.inventory.selected_tool() == &"axe"
	axe.visible = recipe.equipped
	if panel.visible:
		_refresh()

func _recipe_status(cost: Dictionary, enabled: bool, unavailable: String) -> String:
	if enabled:
		return "Disponible"
	var item_names := {&"wood": "bois", &"stone": "pierre", &"fibre": "fibre"}
	var missing: PackedStringArray = []
	for item: StringName in cost:
		var count := forage.inventory.count(forage.Ledger.Storage.BAG, item)
		if count < int(cost[item]):
			missing.append("%d %s" % [int(cost[item]) - count, item_names[item]])
	return "Il manque : " + " et ".join(missing) + "." if not missing.is_empty() else unavailable

func _refresh() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	var fibres := forage.inventory.count(forage.Ledger.Storage.BAG, &"fibre")
	stock.text = "Dans le sac :  %d bois   ·   %d pierre   ·   %d fibre" % [forage.wood, forage.stone, fibres]
	lantern_button.disabled = decoration == null or not decoration.can_craft()
	expansion_button.disabled = expansion == null or not expansion.can_build()
	expansion_button.text = "Appentis déjà construit" if expansion != null and expansion.built else "Construire l’appentis · 5 bois"
	rod_button.disabled = not forage.inventory.can_exchange(ROD_COST, ROD_GAIN)
	craft_button.disabled = not forage.inventory.can_exchange(AXE_COST, AXE_GAIN)
	if forage.inventory.count(forage.Ledger.Storage.BAG, &"rod") > 0:
		rod_status.text = "Canne déjà dans le sac."
	elif forage.inventory.count(forage.Ledger.Storage.CHEST, &"rod") > 0:
		rod_status.text = "Canne dans le coffre du foyer."
	else:
		rod_status.text = _recipe_status(ROD_COST, not rod_button.disabled, "Pas de place dans le sac.")
	if decoration == null:
		lantern_status.text = "Recette indisponible."
	elif decoration.incompatible_placement or decoration.pending_restore != null or decoration.transaction.pose.current != null:
		lantern_status.text = "Une lanterne est déjà posée ou en cours de reprise."
	else:
		lantern_status.text = _recipe_status(Lantern.COST, not lantern_button.disabled, "Lanterne déjà possédée ou sac plein.")
	if expansion != null and expansion.built:
		expansion_status.text = "Déjà construit derrière l’établi."
	elif expansion == null or expansion.blocked:
		expansion_status.text = "L’emplacement n’est pas disponible."
	else:
		expansion_status.text = _recipe_status(Shelter.BUILD_COST, not expansion_button.disabled, "Construction indisponible.")
	equip_button.disabled = forage.inventory.count(forage.Ledger.Storage.BAG, &"axe") == 0
	equip_button.text = "Ranger" if recipe.equipped else "Équiper"
	if recipe.crafted and equip_button.disabled:
		guidance.text = "La hache est dans le coffre du foyer."
	elif recipe.crafted:
		guidance.text = "Hache équipée." if recipe.equipped else "Hache fabriquée. Tu peux l’équiper."
	else:
		var missing: PackedStringArray = []
		if forage.wood < Recipe.WOOD_COST:
			missing.append("%d bois" % (Recipe.WOOD_COST - forage.wood))
		if forage.stone < Recipe.STONE_COST:
			missing.append("%d pierre" % (Recipe.STONE_COST - forage.stone))
		guidance.text = "Il manque : " + " et ".join(missing) + "." if not missing.is_empty() else ("Pas de place dans le sac." if craft_button.disabled else "Les ingrédients sont prêts.")

	if focused is Button and panel.is_ancestor_of(focused) and focused.disabled:
		_next_button(focused, 1).grab_focus()

func _build_ui() -> void:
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
	prompt.offset_left = -155
	prompt.offset_right = 155
	prompt.offset_top = -76
	prompt.offset_bottom = -42
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.text = "F · Utiliser l’établi"
	prompt.add_theme_color_override("font_color", Color("#ffe0aa"))
	prompt.add_theme_constant_override("outline_size", 6)
	prompt.add_theme_color_override("font_outline_color", Color("#19262e"))
	prompt.add_theme_font_size_override("font_size", 20)
	prompt.hide()
	var center := CenterContainer.new()
	screen.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(394, 0)
	center.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#192731")
	style.border_color = Color("#d4a970")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	panel.add_child(rows)
	_caption(rows, "PARCELLE DES SAULES  /  ÉTABLI", 12, Color("#d4a970"))
	_caption(rows, "Fabriquer au foyer", 26, Color("#fff0cf"))
	stock = _caption(rows, "", 15, Color("#e6edf1"))
	_caption(rows, "Hache de silex · 2 bois + 1 pierre", 17, Color("#e8bf83"))
	guidance = _caption(rows, "", 15, Color("#c0d2df"))
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	rows.add_child(buttons)
	craft_button = _button(buttons, "Fabriquer", _craft)
	equip_button = _button(buttons, "Équiper", _equip)
	rod_button = _button(rows, "Fabriquer la canne · 1 bois + 1 fibre", _craft_rod)
	rod_status = _caption(rows, "", 14, Color("#c0d2df"))
	lantern_button = _button(rows, "Fabriquer la lanterne · 1 bois + 1 pierre", _craft_lantern)
	lantern_status = _caption(rows, "", 14, Color("#c0d2df"))
	expansion_button = _button(rows, "Construire l’appentis · 5 bois", _build_expansion)
	expansion_status = _caption(rows, "", 14, Color("#c0d2df"))
	var footer := HBoxContainer.new()
	rows.add_child(footer)
	var help := Label.new()
	help.text = "Tab : choisir   ·   Entrée : valider"
	help.add_theme_color_override("font_color", Color("#c0d2df"))
	help.add_theme_font_size_override("font_size", 13)
	help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(help)
	close_button = _button(footer, "Fermer · Échap", _close)
	panel.hide()

func _caption(row: VBoxContainer, title: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	row.add_child(label)
	label.text = title
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", tint)
	return label

func _button(row: Container, title: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 37
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(button)
	var outline := StyleBoxFlat.new()
	outline.bg_color = Color.TRANSPARENT
	outline.border_color = Color("#ffc98d")
	outline.set_border_width_all(2)
	outline.set_corner_radius_all(4)
	button.add_theme_stylebox_override("focus", outline)
	button.pressed.connect(callback)
	return button
