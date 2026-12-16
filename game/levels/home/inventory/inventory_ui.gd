extends CanvasLayer

signal action_completed
## Session bag, equipment shortcuts, and the existing chest inside the cottage.
const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
const BAG := Ledger.Storage.BAG
const CHEST := Ledger.Storage.CHEST
const ICONS := {
	&"wood": preload("res://levels/home/inventory/icons/bois.svg"),
	&"stone": preload("res://levels/home/inventory/icons/silex.svg"),
	&"axe": preload("res://levels/home/inventory/icons/hache.svg"),
	&"fibre": preload("res://levels/home/inventory/icons/fibre.svg"),
	&"rod": preload("res://levels/home/inventory/icons/canne.svg"),
	&"gardon": preload("res://levels/home/inventory/icons/gardon.svg"),
	&"lantern": preload("res://levels/home/inventory/icons/lanterne.svg"),
}
const NAMES := {&"fibre":"Fibre de roseau", &"wood":"Bois", &"stone":"Silex", &"axe":"Hache", &"rod":"Canne", &"gardon":"Gardon", &"lantern":"Lanterne"}
const REACH := 1.28

class Slot extends Button:
	var owner_ui: Node
	var box: int
	var index: int
	var entry: Variant
	var quantity: Label
	func _get_drag_data(_where: Vector2) -> Variant:
		if entry == null:
			return null
		var art := TextureRect.new()
		art.texture = icon
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.size = Vector2(42, 42)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_drag_preview(art)
		return {"box": box, "index": index, "item": entry.item}
	func _can_drop_data(_where: Vector2, data: Variant) -> bool:
		return owner_ui.accepts_drop(self, data)
	func _drop_data(_where: Vector2, data: Variant) -> void:
		owner_ui.move_from(data.box, data.index, box, index)

var player: LanternePlayer
var forage: LanterneForageSession
var cabin: Node
var craft: Node
var fishing: Node
var screen: Control
var overlay: ColorRect
var panel: PanelContainer
var title: Label
var hints: Label
var context_hint: Label
var chest_group: VBoxContainer
var hot_axe: Button
var hot_rod: Button
var close_button: Button
var bag_buttons: Array[Slot] = []
var chest_buttons: Array[Slot] = []
var source_box := -1
var source_index := -1
var last_move := ""

func _ready() -> void:
	layer = 6
	_build()
	forage.interaction_override = open_chest
	forage.inventory.changed.connect(refresh)
	refresh()

func near_chest() -> bool:
	if not cabin.inside or cabin._can_cross():
		return false
	var chest: Node3D = cabin.room.chest
	var delta := player.global_position - chest.global_position
	return Vector2(delta.x, delta.z).length_squared() <= REACH * REACH and absf(delta.y) <= 0.8

func open_chest() -> bool:
	if not near_chest() or not open_bag(true):
		return false
	return true

func open_bag(with_chest: bool = false) -> bool:
	if panel.visible or player.controls_suspended:
		return false
	chest_group.visible = with_chest
	title.text = "Sac & coffre" if with_chest else "Sac de voyage"
	last_move = ""
	_update_focus_cycle(with_chest)
	overlay.show()
	panel.show()
	player.controls_suspended = true
	refresh()
	bag_buttons.front().grab_focus()
	return true

func close_bag() -> void:
	if not panel.visible:
		return
	panel.hide()
	overlay.hide()
	player.controls_suspended = false
	source_box = -1
	source_index = -1
	last_move = ""
	refresh()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"lanterne_inventory") or (panel.visible and event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		if panel.visible:
			close_bag()
		else:
			open_bag()
	elif not craft.panel.visible and event.is_action_pressed(&"lanterne_tool_axe"):
		get_viewport().set_input_as_handled()
		select_axe()
	elif not craft.panel.visible and event.is_action_pressed(&"lanterne_tool_rod"):
		get_viewport().set_input_as_handled()
		select_rod()

func _physics_process(_dt: float) -> void:
	context_hint.visible = not panel.visible and not player.controls_suspended and near_chest()
	if fishing.rod_selected:
		craft.axe.hide()
	elif craft.axe.visible != craft.recipe.equipped:
		craft.axe.visible = craft.recipe.equipped
	_hotbar()

func select_axe() -> void:
	if forage.inventory.count(BAG, &"axe") < 1:
		return
	var current := forage.inventory.selected_tool() if not fishing.rod_selected else &""
	fishing.stow_rod()
	var before := forage.inventory.selected_tool()
	forage.inventory.select_tool(&"" if current == &"axe" else &"axe")
	_hotbar()
	if before != forage.inventory.selected_tool():
		action_completed.emit()

func select_rod() -> void:
	if fishing.rod_selected:
		fishing.stow_rod()
	elif not fishing.choose_rod():
		return
	_hotbar()

func accepts_drop(target: Slot, data: Variant) -> bool:
	if not panel.visible or not data is Dictionary or not data.has_all(["box", "index", "item"]):
		return false
	if data.box == target.box and data.index == target.index:
		return false
	if (data.box == CHEST or target.box == CHEST) and not chest_group.visible:
		return false
	var from_slots: Array = forage.inventory.snapshot(data.box)
	if data.index < 0 or data.index >= from_slots.size() or from_slots[data.index] == null or from_slots[data.index].item != data.item:
		return false
	return target.entry == null or (target.entry.item == data.item and target.entry.count < int(Ledger.LIMITS[data.item]))

func move_from(from_box: int, from_slot: int, to_box: int, to_slot: int) -> void:
	if not panel.visible or ((from_box == CHEST or to_box == CHEST) and not chest_group.visible):
		return
	source_box = -1
	source_index = -1
	var amount := forage.inventory.transfer(from_box, from_slot, to_box, to_slot)
	last_move = ("%d déplacé(s)." % amount) if amount > 0 else "Déplacement impossible."
	refresh()
	if amount > 0:
		action_completed.emit()

func _clicked(slot: Slot) -> void:
	last_move = ""
	if source_box == slot.box and source_index == slot.index:
		source_box = -1
		source_index = -1
		refresh()
		return
	if source_box != -1:
		move_from(source_box, source_index, slot.box, slot.index)
	elif slot.entry != null:
		source_box = slot.box
		source_index = slot.index
		refresh()

func refresh() -> void:
	var bag: Array = forage.inventory.snapshot(BAG)
	var chest: Array = forage.inventory.snapshot(CHEST)
	for i: int in bag_buttons.size():
		_show_slot(bag_buttons[i], bag[i])
	for i: int in chest_buttons.size():
		_show_slot(chest_buttons[i], chest[i])
	_hotbar()
	_update_slot_hint()

func _show_slot(button: Slot, entry: Variant) -> void:
	button.entry = entry
	button.icon = null if entry == null else ICONS[entry.item]
	button.quantity.visible = entry != null and not Ledger.UNIQUE.has(entry.item)
	button.quantity.text = "" if entry == null else str(entry.count)
	button.tooltip_text = "Case vide" if entry == null else "%s · %d" % [NAMES[entry.item], entry.count]
	button.set_pressed_no_signal(button.box == source_box and button.index == source_index)

func _update_focus_cycle(with_chest: bool) -> void:
	var order: Array[Control] = []
	order.assign(bag_buttons)
	if with_chest:
		order.append_array(chest_buttons)
	order.append(close_button)
	for i: int in order.size():
		var button := order[i]
		button.focus_next = button.get_path_to(order[(i + 1) % order.size()])
		button.focus_previous = button.get_path_to(order[posmod(i - 1, order.size())])

func _update_slot_hint() -> void:
	if not panel.visible:
		return
	var current := get_viewport().gui_get_focus_owner() as Slot
	if current == null or not panel.is_ancestor_of(current):
		hints.text = last_move if not last_move.is_empty() else "Glisse un objet ou sélectionne deux cases. Échap / I : fermer."
		return
	var location := "Sac" if current.box == BAG else "Coffre"
	var item := "case vide" if current.entry == null else "%s × %d" % [NAMES[current.entry.item], current.entry.count]
	var status := "%s %d : %s" % [location, current.index + 1, item]
	if source_box != -1:
		var source: Slot = bag_buttons[source_index] if source_box == BAG else chest_buttons[source_index]
		if source.entry != null:
			status += "   ·   À déplacer : " + str(NAMES[source.entry.item])
	elif not last_move.is_empty():
		status += "   ·   " + last_move
	hints.text = status

func _hotbar() -> void:
	var available := forage.inventory.count(BAG, &"axe") > 0
	var rod_available: bool = forage.inventory.count(Ledger.Storage.BAG, &"rod") > 0
	var has_axe: bool = craft.recipe.equipped and not fishing.rod_selected
	var has_rod: bool = fishing.rod_selected
	if hot_axe.disabled != not available:
		hot_axe.disabled = not available
	if hot_rod.disabled != not rod_available:
		hot_rod.disabled = not rod_available
	hot_axe.set_pressed_no_signal(has_axe)
	hot_rod.set_pressed_no_signal(has_rod)

func _build() -> void:
	screen = Control.new()
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hot := HBoxContainer.new()
	screen.add_child(hot)
	hot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	hot.offset_left = -256
	hot.offset_top = -63
	hot.offset_right = -20
	hot.offset_bottom = -18
	hot.add_theme_constant_override("separation", 6)
	var bag_button := _button(hot, "I  Sac", 0)
	bag_button.focus_mode = Control.FOCUS_NONE
	bag_button.pressed.connect(func(): open_bag())
	hot_axe = _button(hot, "", 33)
	_badge(hot_axe, "1", false)
	hot_axe.icon = ICONS[&"axe"]
	hot_axe.tooltip_text = "Hache : 1 pour équiper/ranger"
	hot_axe.toggle_mode = true
	hot_axe.focus_mode = Control.FOCUS_NONE
	hot_axe.pressed.connect(select_axe)
	hot_rod = _button(hot, "", 33)
	_badge(hot_rod, "2", false)
	hot_rod.icon = ICONS[&"rod"]
	hot_rod.tooltip_text = "Canne fabriquée : à utiliser sur la berge"
	hot_rod.toggle_mode = true
	hot_rod.focus_mode = Control.FOCUS_NONE
	hot_rod.pressed.connect(select_rod)
	context_hint = _label(screen, "F · Ouvrir le coffre", 20, Color("#ffe4b2"))
	context_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	context_hint.offset_left = -185
	context_hint.offset_right = 185
	context_hint.offset_top = -76
	context_hint.offset_bottom = -43
	context_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	context_hint.add_theme_color_override("font_outline_color", Color("#19262e"))
	context_hint.add_theme_constant_override("outline_size", 6)
	context_hint.hide()
	overlay = ColorRect.new()
	screen.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color("#07151bbe")
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	center.add_child(panel)
	var frame := _style(Color("#203640"), Color("#debb83"), 12)
	frame.content_margin_left = 24
	frame.content_margin_right = 24
	frame.content_margin_top = 18
	frame.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", frame)
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	rows.add_theme_constant_override("separation", 11)
	var masthead := HBoxContainer.new()
	rows.add_child(masthead)
	title = _label(masthead, "Sac de voyage", 27, Color("#ffe4b2"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button = _button(masthead, "Fermer", 0)
	close_button.pressed.connect(close_bag)
	close_button.focus_entered.connect(_update_slot_hint)
	_label(masthead, "Tab · Entrée", 13, Color("#d4e4df"))
	var columns := HBoxContainer.new()
	rows.add_child(columns)
	columns.add_theme_constant_override("separation", 24)
	_make_group(columns, BAG, "SUR TOI", bag_buttons)
	chest_group = _make_group(columns, CHEST, "COFFRE DU FOYER", chest_buttons)
	hints = _label(rows, "", 13, Color("#d4e4df"))
	overlay.hide()
	panel.hide()

func _make_group(parent: Control, box: int, name: String, output: Array[Slot]) -> VBoxContainer:
	var group := VBoxContainer.new()
	parent.add_child(group)
	_label(group, name, 13, Color("#dfbc8a"))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("v_separation", 5)
	grid.add_theme_constant_override("h_separation", 5)
	group.add_child(grid)
	for n: int in forage.inventory.snapshot(box).size():
		var b := Slot.new()
		b.owner_ui = self
		b.box = box
		b.index = n
		b.custom_minimum_size = Vector2(66, 53)
		b.toggle_mode = true
		grid.add_child(b)
		_decorate(b, 37)
		b.quantity = _badge(b, "", true)
		b.pressed.connect(func(): _clicked(b))
		b.focus_entered.connect(_update_slot_hint)
		output.append(b)
	return group

func _button(parent: Control, message: String, icon_width: int) -> Button:
	var b := Button.new()
	b.text = message
	b.custom_minimum_size = Vector2(70, 37)
	parent.add_child(b)
	_decorate(b, icon_width)
	return b

func _badge(parent: Control, message: String, bottom_right: bool) -> Label:
	var badge := _label(parent, message, 12, Color("#fff1cc"))
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_color_override("font_outline_color", Color("#102229"))
	badge.add_theme_constant_override("outline_size", 4)
	if bottom_right:
		badge.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		badge.offset_left = -24
		badge.offset_top = -19
		badge.offset_right = -5
		badge.offset_bottom = -2
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	else:
		badge.position = Vector2(6, 3)
	return badge

func _decorate(b: Button, icon_width: int) -> void:
	b.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, Color("#ffc98d"), 6))
	b.add_theme_stylebox_override("normal", _style(Color("#152a34"), Color("#527178"), 6))
	b.add_theme_stylebox_override("pressed", _style(Color("#3a5557"), Color("#e6bc7e"), 6))
	b.add_theme_stylebox_override("hover", _style(Color("#2e4a50"), Color("#a5c1b6"), 6))
	b.add_theme_stylebox_override("disabled", _style(Color("#18272c"), Color("#40535a"), 6))
	b.add_theme_color_override("font_color", Color("#fff1cc"))
	b.add_theme_color_override("font_pressed_color", Color("#fff1cc"))
	b.add_theme_constant_override("icon_max_width", icon_width)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.expand_icon = icon_width > 0

func _style(bg: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func _label(parent: Control, message: String, pixels: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = message
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", tint)
	parent.add_child(label)
	return label
