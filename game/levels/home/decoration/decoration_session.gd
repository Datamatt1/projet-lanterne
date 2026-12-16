extends Node3D
## Une lampe décorative par foyer, dans le sac/coffre ou sur le terrain.
signal action_completed
signal restore_finished(accepted: bool)
const Siting = preload("res://levels/home/decoration/parcel_siting.gd")
const Transact = preload("res://levels/home/decoration/first_lantern_transaction.gd")
const Rules = preload("res://levels/home/decoration/pose_preview.gd")
const Prop = preload("res://levels/home/decoration/lanterne_posee.gd")
const FacadeBalise = preload("res://props/balise_saules/balise_foyer.gd")
const STORE_GRID := 0.25
const VALID := Color("#67c891")
const INVALID := Color("#eb876c")
var home: Node3D
var player: LanternePlayer
var siting: Siting
var transaction: Transact
var placed: StaticBody3D
var cursor: MeshInstance3D
var outline: MeshInstance3D
var badge: Label
var layer: CanvasLayer
var previewing := false
var site := Vector3.ZERO
var rotated := false
var requested := false
var pending_restore: Variant
var incompatible_placement := false
var facade_balise: FacadeBalise
var _material := StandardMaterial3D.new()

func _ready() -> void:
	facade_balise = FacadeBalise.new()
	facade_balise.name = "BaliseFacade"
	home.get_node("Plot/House").add_child(facade_balise)
	siting = Siting.new(home)
	transaction = Transact.new(home.get_node("Forage").inventory)
	transaction.pose = siting.rules
	cursor = MeshInstance3D.new()
	cursor.name = "Emprise de pose"
	var flat := BoxMesh.new()
	flat.size = Vector3(siting.rules.feet.x, 0.026, siting.rules.feet.y)
	cursor.mesh = flat
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cursor.material_override = _material
	cursor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cursor)
	# Tall locator remains visible over grass without revealing it through walls.
	outline = MeshInstance3D.new()
	var locator := CylinderMesh.new()
	locator.top_radius = 0.045
	locator.bottom_radius = 0.078
	locator.height = 0.48
	locator.radial_segments = 8
	outline.mesh = locator
	outline.position.y = 0.28
	outline.material_override = _material
	outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cursor.add_child(outline)
	cursor.hide()
	layer = CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	badge = Label.new()
	layer.add_child(badge)
	badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	badge.grow_horizontal = Control.GROW_DIRECTION_BOTH
	badge.offset_top = 18
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_constant_override("outline_size", 7)
	badge.add_theme_color_override("font_outline_color", Color("#19262e"))
	badge.add_theme_font_size_override("font_size", 18)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.hide()

func on_parcel() -> bool:
	return not home.get_node("CottageTransit").inside and not home.get_node("RiverTransit").on_bank

func can_craft() -> bool:
	return not incompatible_placement and pending_restore == null and transaction.pose.current == null and transaction.ledger.can_exchange(Transact.COST, {Transact.ITEM: 1})

func craft_lantern() -> bool:
	if not can_craft() or not transaction.craft():
		return false
	action_completed.emit()
	return true

func begin_placement() -> bool:
	if incompatible_placement or previewing or player.controls_suspended or pending_restore != null or not on_parcel():
		return false
	var moving := placed != null
	if moving and placed.global_position.distance_squared_to(player.global_position) > 2.25:
		return false
	if not moving and transaction.ledger.count(transaction.Ledger.Storage.BAG, Transact.ITEM) == 0:
		return false
	previewing = true
	player.controls_suspended = true
	rotated = moving and bool(transaction.pose.current.rotated)
	site = placed.global_position if moving else player.global_position + Vector3(0, 0, -0.75)
	siting.replaced_body = placed.get_rid() if moving else RID()
	return true

func cancel_placement() -> void:
	if not previewing:
		return
	transaction.cancel()
	_end_placement()

func _end_placement() -> void:
	previewing = false
	requested = false
	player.controls_suspended = false
	cursor.hide()
	siting.replaced_body = RID()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_G:
			if previewing:
				cancel_placement()
				get_viewport().set_input_as_handled()
			elif begin_placement():
				get_viewport().set_input_as_handled()
			return
		if not previewing:
			return
		match event.keycode:
			KEY_ESCAPE: cancel_placement()
			KEY_T: rotated = not rotated
			KEY_ENTER, KEY_KP_ENTER: requested = true
			KEY_LEFT: site.x -= STORE_GRID
			KEY_RIGHT: site.x += STORE_GRID
			KEY_UP: site.z -= STORE_GRID
			KEY_DOWN: site.z += STORE_GRID
		get_viewport().set_input_as_handled()
	elif previewing and event is InputEventMouseMotion:
		var camera := get_viewport().get_camera_3d()
		if camera != null:
			var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(
				camera.project_ray_origin(event.position), camera.project_ray_normal(event.position))
			if hit != null:
				site = hit
	elif previewing and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		requested = true
		get_viewport().set_input_as_handled()

func queue_restore(saved: Dictionary) -> void:
	pending_restore = saved.duplicate()

func save_position() -> Variant:
	if pending_restore != null:
		return pending_restore.duplicate()
	var state: Variant = transaction.pose.current
	if state == null:
		return null
	var center: Vector2 = state.center
	return {"gx":roundi(center.x / STORE_GRID),"gz":roundi(center.y / STORE_GRID),"turn":int(state.rotated)}

func _physics_process(_dt: float) -> void:
	facade_balise.synchroniser(home.get_node_or_null("HomeProfile"), on_parcel())
	if pending_restore != null:
		var saved: Dictionary = pending_restore
		pending_restore = null
		var point := Vector3(saved.gx * STORE_GRID, 0, saved.gz * STORE_GRID)
		var fits := siting.inspect(point, saved.turn == 1) == Rules.Result.OK
		if fits and transaction.pose.accept():
			_sync_model()
			restore_finished.emit(true)
		else:
			transaction.pose.cancel()
			incompatible_placement = true
			restore_finished.emit(false)
	if previewing:
		var verdict := siting.inspect(site, rotated)
		var center: Vector2 = transaction.pose.preview.center
		cursor.position = Vector3(center.x, 0.095, center.y)
		cursor.rotation.y = PI / 2.0 if rotated else 0.0
		_material.albedo_color = Color(VALID if verdict == Rules.Result.OK else INVALID, 0.72)
		cursor.show()
		badge.show()
		badge.text = "Lanterne · %s\nClic / Entrée : poser   Flèches : déplacer   T : pivoter   Échap : annuler" % [
			["Pose possible","Hors de la parcelle","Laisse le passage libre","Emplacement occupé","Emplacement occupé","Ramasse d’abord la ressource"][verdict]]
		if requested:
			requested = false
			if transaction.confirm():
				_sync_model()
				_end_placement()
				action_completed.emit()
	else:
		var carried := transaction.ledger.count(transaction.Ledger.Storage.BAG, Transact.ITEM) > 0
		var nearby := placed != null and placed.global_position.distance_squared_to(player.global_position) <= 2.25
		badge.visible = on_parcel() and not player.controls_suspended and (carried or nearby)
		badge.text = "G · Déplacer la lanterne" if nearby else "G · Poser la lanterne"

func _sync_model() -> void:
	var state: Dictionary = transaction.pose.current
	if placed == null:
		placed = StaticBody3D.new()
		placed.name = "Lanterne du foyer"
		var collision := CollisionShape3D.new()
		var shell := BoxShape3D.new()
		shell.size = Vector3(siting.rules.feet.x, 0.72, siting.rules.feet.y)
		collision.shape = shell
		collision.position.y = 0.36
		placed.add_child(collision)
		placed.add_child(Prop.new())
		add_child(placed)
	var center: Vector2 = state.center
	placed.position = Vector3(center.x, 0, center.y)
	placed.rotation.y = PI / 2.0 if state.rotated else 0.0
	placed.reset_physics_interpolation()
