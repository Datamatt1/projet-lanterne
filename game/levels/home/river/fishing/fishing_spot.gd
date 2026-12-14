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
const Gesture := preload("res://levels/home/river/fishing/fishing_gesture.gd")
const VICTORY := preload("res://levels/home/river/fishing/prise_victoire.wav")
var gesture := Gesture.new()
var reel_fish: Node3D
var victory_sound: AudioStreamPlayer
var victory_play_count := 0
var right_hand: Node3D
var left_hand: Node3D
var hand_base_r: Vector3
var hand_base_l: Vector3
var pending_reveal := false
var reveal_stowed := false
var look_active := false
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
	# Positionner l’accessoire après l’animation du personnage, avant le rendu.
	process_priority = 10
	marker = transit.river.fishing_view
	global_position = marker.global_position
	var bank: Node3D = transit.river
	var landing: Vector3 = bank.water_point(marker.position.z - 0.41, 0.74)
	water = to_local(bank.to_global(landing))
	active_rod = rod(Vector3.ZERO, Vector3.ZERO + Vector3.UP)
	right_hand = player.silhouette.get_node("RHand")
	left_hand = player.silhouette.get_node("LHand")
	hand_base_r = right_hand.position
	hand_base_l = left_hand.position
	reel_fish = _make_reel_fish()
	victory_sound = AudioStreamPlayer.new()
	victory_sound.stream = VICTORY
	victory_sound.volume_db = -12.0
	add_child(victory_sound)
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
	# Do not transfer a waiting catch before its outcome card has been presented.
	if gesture.reeling or pending_reveal:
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
		pending_reveal = false
		gesture.start_cast()
		timer = 0.0
	cancelled_by_player = cast.phase == Cast.Phase.WAITING
	cast.interact(true, rng.randf_range(1.75, 2.85))
	if cast.phase == Cast.Phase.FIGHT:
		fight_number += 1
		fight.begin(fight_number)

func _catch(_session_catches: int) -> void:
	pending_catch = not forage.inventory.exchange({}, CATCH)
	reveal_stowed = not pending_catch
	if in_range():
		gesture.start_reel()
		pending_reveal = true
		if DisplayServer.get_name() != "headless":
			victory_sound.play()
		victory_play_count += 1
	else:
		catch_card.reveal(FISH_NAME, reveal_stowed)
	action_completed.emit()

func choose_rod() -> bool:
	if not has_rod():
		return false
	rod_selected = true
	return true

func stow_rod() -> void:
	cast.cancel()
	fight.cancel()
	gesture.clear()
	if pending_reveal:
		_show_reveal()
	rod_selected = false

func _physics_process(delta: float) -> void:
	var nearby := in_range()
	if not nearby:
		rod_selected = false
	full_notice = maxf(0.0, full_notice - delta)
	cast.advance(delta, nearby and (has_rod() or pending_catch))
	_advance_fight(delta, Input.is_action_pressed(&"lanterne_interact"))
	var phase := cast.phase
	if gesture.advance(delta) and pending_reveal:
		_show_reveal()
	var working := phase == Cast.Phase.WAITING or phase == Cast.Phase.BITE or phase == Cast.Phase.FIGHT or gesture.reeling
	var bite := phase == Cast.Phase.BITE
	visible = transit.on_bank
	var fighting := phase == Cast.Phase.FIGHT
	label.visible = nearby and not fighting and not player.controls_suspended
	tension_meter.show_fight(nearby and fighting and not player.controls_suspended, fight, Input.is_action_pressed(&"lanterne_interact"), delta)
	active_rod.visible = working
	float_body.visible = working
	line.visible = working
	halo.visible = working and not gesture.reeling and gesture.launch >= Gesture.CAST_LENGTH
	reel_fish.hide()
	if nearby and gesture.reeling:
		label.text = "Ramène le gardon…"
	elif nearby and pending_catch:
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
				label.text = "Lancer en cours…" if gesture.launch < Gesture.CAST_LENGTH else "À l’affût…  ·  F pour annuler"
			Cast.Phase.BITE:
				label.text = "Ça mord !  ·  F maintenant"
			Cast.Phase.CAUGHT:
				label.text = "Ramène le gardon…" if gesture.reeling else "Gardon attrapé !  (%d)  ·  F relancer" % cast.fish_count
			Cast.Phase.ESCAPED:
				label.text = "Ligne rentrée  ·  F pour relancer" if cancelled_by_player else "Poisson échappé  ·  F relancer"
			_:
				label.text = "F · Lancer la canne" if cast.fish_count == 0 else "F · Pêcher  (%d gardon%s)" % [cast.fish_count, "s" if cast.fish_count > 1 else ""]
	if not working:
		timer = 0.0
		_pose(delta, 0.0, 0.0, false)
		return
	timer += delta
	var flat := water - to_local(player.global_position)
	flat.y = 0.0
	flat = flat.normalized()
	var grip := to_local(player.global_position) + Vector3.UP * .72 + flat * .31
	var landing := water + Vector3.UP * .071
	var casting := gesture.launch < Gesture.CAST_LENGTH and phase == Cast.Phase.WAITING
	var tug := fight.surge_strength() if fighting else 0.0
	var direction := (flat * .88 + Vector3.UP * (.55 + sin(timer * (11.0 if fighting else 2.8)) * (.10 if fighting else .022))).normalized()
	var flex := tug * 2.2
	float_body.position = landing + Vector3.UP * sin(timer * (22.0 if bite else 4.0)) * (.047 if bite else .016) - Vector3.UP * .55 * tug
	float_body.position += Vector3(-flat.z, 0.0, flat.x) * sin(timer * 7.0) * tug
	if gesture.reeling:
		var pull := gesture.reel_sample(grip, flat, landing)
		direction = pull.rod
		float_body.position = pull.bob
		flex = .25 * sin(pull.travel * PI)
		reel_fish.position = float_body.position - Vector3.UP * .09
		reel_fish.rotation_degrees = Vector3(12.0 + 34.0 * sin(timer * 28.0), rad_to_deg(atan2(-flat.z, flat.x)), 28.0 * sin(timer * 22.0))
		reel_fish.visible = pull.fish
		_pose(delta, .22 + pull.travel * .20, -.23, true)
	elif casting:
		var motion := gesture.cast_sample(grip, flat, landing)
		direction = motion.rod
		float_body.position = motion.bob
		flex = .16 * motion.flick
		_pose(delta, .29 * motion.wind + .15, -.17 * motion.wind + .22 * motion.flick, true)
	else:
		_pose(delta, .08 + .18 * float(fighting), -.08 * float(fighting) + tug, true)
	# Au sommet, décale la hampe vers l’extérieur du visage sans modifier le lancer.
	if player.silhouette.has_method(&"right_tool_grip_world"):
		var side := global_basis.inverse() * player.silhouette.global_basis.x
		direction = (direction + side * (.48 * smoothstep(.68, .99, direction.y))).normalized()
	active_rod.quaternion = Quaternion(Vector3.UP, direction)
	var upper := active_rod.get_child(1) as Node3D
	upper.rotation.z = flex
	halo.scale = Vector3.ONE * (1.0 + sin(timer * (18.0 if bite else 3.2)) * (0.52 if bite else 0.22))
	if phase == Cast.Phase.WAITING and timer >= Gesture.CAST_LENGTH and timer < Gesture.CAST_LENGTH + .38:
		var splash := clampf((timer - Gesture.CAST_LENGTH) / .38, 0.0, 1.0)
		halo.scale *= lerpf(1.75, 1.0, splash)
	_sync_rod_line()

func _process(_delta: float) -> void:
	if active_rod.visible:
		_sync_rod_line()

func _sync_rod_line() -> void:
	var direction := active_rod.basis.y
	var grip := to_local(right_hand.global_position)
	if player.silhouette.has_method(&"right_tool_grip_world"):
		grip = to_local(player.silhouette.call(&"right_tool_grip_world") as Vector3)
		# La poignée va de 0 à 0,29 m : sa partie centrale traverse la paume.
		grip -= direction * .14
	active_rod.position = grip
	var tip := active_rod.position + direction * 1.35
	var upper := active_rod.get_child(1) as Node3D
	tip += (active_rod.basis.x * -upper.rotation.z) * .45
	var line_vector := float_body.position - tip
	line.position = (tip + float_body.position) / 2.0
	if line_vector.length_squared() > .00001:
		line.quaternion = Quaternion(Vector3.UP, line_vector.normalized())
	line.scale = Vector3(1.0, maxf(.001, line_vector.length()), 1.0)

func _show_reveal() -> void:
	pending_reveal = false
	catch_card.reveal(FISH_NAME, reveal_stowed)

func _pose(delta: float, lift: float, lean: float, active: bool) -> void:
	if not active and not look_active:
		return
	var alpha := 1.0 - exp(-18.0 * delta)
	var facing := water - to_local(player.global_position)
	if active and player.velocity.length_squared() < .08:
		player.silhouette.rotation.y = lerp_angle(player.silhouette.rotation.y, atan2(-facing.x,-facing.z), alpha)
	player.silhouette.rotation.x = lerpf(player.silhouette.rotation.x, lean, alpha)
	right_hand.position = right_hand.position.lerp(hand_base_r + Vector3(-lift * .18, lift, -lift * .62), alpha)
	left_hand.position = left_hand.position.lerp(hand_base_l + Vector3(lift * .45, lift * .67, -lift * .56), alpha)
	look_active = active or right_hand.position.distance_squared_to(hand_base_r) > .00001
	if not look_active:
		right_hand.position = hand_base_r
		left_hand.position = hand_base_l
		player.silhouette.rotation.x = 0.0

func _make_reel_fish() -> Node3D:
	var prop := Node3D.new()
	add_child(prop)
	prop.scale = Vector3.ONE * 1.38
	var body := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radial_segments = 10
	shape.rings = 5
	body.mesh = shape
	body.scale = Vector3(.24,.090,.061)
	body.material_override = material(Color("#b8cdbb"))
	prop.add_child(body)
	var tail := piece(prop,.065,.09,Vector3(-.14,0,0),Color("#bd7758"))
	tail.rotation.z = -PI * .5
	tail.scale.z = .38
	for side: int in [-1,1]:
		var eye := MeshInstance3D.new()
		var bead := SphereMesh.new()
		bead.radius = .009
		bead.height = .018
		bead.radial_segments = 8
		bead.rings = 4
		eye.mesh = bead
		eye.position = Vector3(.077,.013,float(side) * .025)
		eye.material_override = material(Color("#242829"))
		prop.add_child(eye)
	prop.hide()
	return prop

func _advance_fight(delta: float, held: bool) -> void:
	if cast.phase == Cast.Phase.FIGHT and not player.controls_suspended:
		var result := fight.advance(delta, held)
		if result in [Fight.State.WON, Fight.State.LOST]:
			cast.resolve_fight(result == Fight.State.WON)
	elif cast.phase != Cast.Phase.FIGHT:
		fight.cancel()
