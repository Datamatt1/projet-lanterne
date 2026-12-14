extends Node3D

signal action_completed
## Session-only interaction at the existing Pointe des Roseaux marker.
const Cast := preload("res://levels/home/river/fishing/first_cast.gd")
const REACH := 0.94
const Fight := preload("res://levels/home/river/fishing/line_tension.gd")
var cast := Cast.new()
var fight := Fight.new()
const TensionHud := preload("res://levels/home/river/fishing/tension_hud.gd")
const CatchReveal := preload("res://levels/home/river/fishing/catch_reveal.gd")
const FISH_NAME := "Gardon"
var tension_meter: Control
var catch_card: Control
var fight_number := 0

func has_rod() -> bool:
	return forage.inventory.count(forage.Ledger.Storage.BAG, &"rod") > 0

var transit: Node
var player: LanternePlayer
var forage: LanterneForageSession
var marker: Marker3D
var label: Label
var halo: MeshInstance3D
var float_body: Node3D
var active_rod: Node3D
var line: MeshInstance3D
var cancelled_by_player := false
var pending_catch := false
var rod_selected := false
var full_notice := 0.0
const CATCH := {&"gardon": 1}
var water: Vector3
var timer := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	marker = transit.river.fishing_view
	global_position = marker.global_position
	var bank: Node3D = transit.river
	var landing: Vector3 = bank.water_point(marker.position.z - 0.41, 0.74)
	water = to_local(bank.to_global(landing))
	active_rod = rod(Vector3.ZERO, Vector3.ZERO + Vector3.UP)
	line = piece(self, 0.008, 1.0, Vector3.ZERO, Color("#c7c9bb"))
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	float_body = Node3D.new()
	add_child(float_body)
	piece(float_body, 0.055, 0.087, Vector3.ZERO, Color("#f0ca82"))
	piece(float_body, 0.043, 0.065, Vector3(0, 0.064, 0), Color("#e1684d"))
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.21
	mesh.outer_radius = 0.25
	mesh.rings = 24
	mesh.ring_segments = 8
	halo = MeshInstance3D.new()
	halo.mesh = mesh
	halo.material_override = material(Color("#eacba5"), true)
	add_child(halo)
	halo.position = water + Vector3.UP * 0.028
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	var screen := Control.new()
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label = transit.make_label(screen, "", false)
	label.add_theme_font_size_override("font_size", 17)
	label.offset_left = -310
	label.offset_right = 310
	label.hide()
	tension_meter = TensionHud.new()
	screen.add_child(tension_meter)
	catch_card = CatchReveal.new()
	layer.add_child(catch_card)
	forage.empty_interact_requested.connect(interact)
	cast.catch_awarded.connect(_catch)
	hide()

func material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.88
	if glow:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func piece(parent: Node3D, radius: float, length: float, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.7
	mesh.bottom_radius = radius
	mesh.radial_segments = 9
	mesh.height = length
	var result := MeshInstance3D.new()
	result.mesh = mesh
	result.material_override = material(color)
	parent.add_child(result)
	result.position = at
	return result

func rod(a: Vector3, b: Vector3) -> Node3D:
	var prop := Node3D.new()
	add_child(prop)
	prop.position = a
	prop.quaternion = Quaternion(Vector3.UP, (b-a).normalized())
	piece(prop, 0.036, 0.29, Vector3(0, 0.14, 0), Color("#50392d"))
	piece(prop, 0.022, 1.16, Vector3(0, 0.77, 0), Color("#bc8d57"))
	piece(prop, 0.044, 0.07, Vector3(0, 0.30, 0), Color("#a3ac9a"))
	return prop

func in_range() -> bool:
	var relative := player.global_position - marker.global_position
	return transit.on_bank and not transit.can_cross() and Vector2(relative.x, relative.z).length_squared() <= REACH * REACH and absf(relative.y) < 0.65

func interact() -> void:
	if not in_range() or player.controls_suspended:
		return
	if pending_catch:
		if forage.inventory.exchange({}, CATCH):
			pending_catch = false
			full_notice = 0.0
			action_completed.emit()
		else:
			full_notice = 1.5
		return
	if not has_rod() or cast.phase == Cast.Phase.FIGHT:
		return
	if cast.phase != Cast.Phase.WAITING and cast.phase != Cast.Phase.BITE:
		if not forage.inventory.can_exchange({}, CATCH):
			full_notice = 1.5
			return
		full_notice = 0.0
		rod_selected = true
		catch_card.dismiss()
	cancelled_by_player = cast.phase == Cast.Phase.WAITING
	cast.interact(true, rng.randf_range(1.75, 2.85))
	if cast.phase == Cast.Phase.FIGHT:
		fight_number += 1
		fight.begin(fight_number)

func _catch(_session_catches: int) -> void:
	pending_catch = not forage.inventory.exchange({}, CATCH)
	catch_card.reveal(FISH_NAME, not pending_catch)
	action_completed.emit()

func choose_rod() -> bool:
	if not has_rod():
		return false
	rod_selected = true
	return true

func stow_rod() -> void:
	cast.cancel()
	fight.cancel()
	rod_selected = false

func _physics_process(delta: float) -> void:
	var nearby := in_range()
	if not nearby:
		rod_selected = false
	full_notice = maxf(0.0, full_notice - delta)
	cast.advance(delta, nearby and (has_rod() or pending_catch))
	_advance_fight(delta, Input.is_action_pressed(&"lanterne_interact"))
	var phase := cast.phase
	var working := phase == Cast.Phase.WAITING or phase == Cast.Phase.BITE or phase == Cast.Phase.FIGHT
	var bite := phase == Cast.Phase.BITE
	visible = transit.on_bank
	var fighting := phase == Cast.Phase.FIGHT
	label.visible = nearby and not fighting and not player.controls_suspended
	tension_meter.show_fight(nearby and fighting and not player.controls_suspended, fight, Input.is_action_pressed(&"lanterne_interact"), delta)
	active_rod.visible = working
	float_body.visible = working
	line.visible = working
	halo.visible = working
	if nearby and pending_catch:
		label.text = "Sac plein · Le gardon reste à récupérer" if full_notice > 0.0 else "F · Récupérer le gardon"
	elif nearby and full_notice > 0.0:
		label.text = "Sac plein · Fais de la place avant de lancer"
	elif nearby and not has_rod():
		label.text = "Fabrique une canne à l’établi · bois + fibre"
	elif nearby:
		match phase:
			Cast.Phase.FIGHT:
				label.text = fight.guidance() + "  ·  Garde le repère dans les crochets"
			Cast.Phase.WAITING:
				label.text = "À l’affût…  ·  F pour annuler"
			Cast.Phase.BITE:
				label.text = "Ça mord !  ·  F maintenant"
			Cast.Phase.CAUGHT:
				label.text = "Gardon attrapé !  (%d)  ·  F relancer" % cast.fish_count
			Cast.Phase.ESCAPED:
				label.text = "Ligne rentrée  ·  F pour relancer" if cancelled_by_player else "Poisson échappé  ·  F relancer"
			_:
				label.text = "F · Lancer la canne" if cast.fish_count == 0 else "F · Pêcher  (%d gardon%s)" % [cast.fish_count, "s" if cast.fish_count > 1 else ""]
	if not working:
		timer = 0.0
		return
	timer += delta
	active_rod.position = to_local(player.global_position) + Vector3(-0.25, 0.78, -0.04)
	var direction := (water + Vector3.UP * (0.50 if bite else 0.92) - active_rod.position).normalized()
	active_rod.quaternion = Quaternion(Vector3.UP, direction)
	float_body.position = water + Vector3.UP * (0.071 + sin(timer * (22.0 if bite else 4.0)) * (0.047 if bite else 0.016)) - Vector3.UP * 0.55 * (fight.surge_strength() if fighting else 0.0)
	halo.scale = Vector3.ONE * (1.0 + sin(timer * (18.0 if bite else 3.2)) * (0.52 if bite else 0.22))

	var tip := active_rod.position + direction * 1.35
	var line_vector := float_body.position - tip
	line.position = (tip + float_body.position) / 2.0
	line.quaternion = Quaternion(Vector3.UP, line_vector.normalized())
	line.scale = Vector3(1.0, line_vector.length(), 1.0)

func _advance_fight(delta: float, held: bool) -> void:
	if cast.phase == Cast.Phase.FIGHT and not player.controls_suspended:
		var result := fight.advance(delta, held)
		if result in [Fight.State.WON, Fight.State.LOST]:
			cast.resolve_fight(result == Fight.State.WON)
	elif cast.phase != Cast.Phase.FIGHT:
		fight.cancel()
