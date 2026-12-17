extends CanvasLayer
## Adaptateur du prototype. La scène injecte le joueur, les acteurs et un itinéraire par paire de repères.
const Residents := preload("res://levels/village/residents/habitants.gd")
const Pli := preload("res://levels/village/residents/pli_transaction.gd")
const PLI_OBJECTIVE := "Le pli du soir · Remettre le pli à Mina"
const MINA_LANDMARKS := {"bibliotheque": "la bibliothèque", "place": "la place"}
const REACH := 2.0
const MINUTES_PER_REAL_SECOND := 1.7
var rules := Residents.new()
var pli := Pli.new()
var _commit: Callable
var _close_button: Button
var roster := rules.roster()
var player: Node3D
var markers := {}
var actors := {}
var routes := {}
var minute := 664.0
var paths: RefCounted
var motion := {}
var route_cache := {}
var failure_detail := ""
var portraits := {}
var portrait: TextureRect
var owns_control_lock := false
var focused_id := ""
var speaker_id := ""
var offered := ""
var hint: Label
var panel: PanelContainer
var title_label: Label
var body: Label
var accept: Button
var journal: Label

func bind(walker: Node3D, named_markers: Dictionary, named_actors: Dictionary, named_routes: Dictionary) -> void:
	player = walker
	markers = named_markers
	actors = named_actors
	routes = named_routes

func bind_village(walker: Node3D, named_actors: Dictionary, graph: RefCounted) -> void:
	player = walker
	actors = named_actors
	paths = graph
	for id: String in actors:
		var record: Dictionary = roster[id]
		var status := rules.whereabouts(record, minute)
		var actor: Node3D = actors[id]
		actor.global_position = _target(id, status)
		var animator := actor.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if animator != null:
			for clip in [&"Idle", &"Walk", &"Run"]:
				if animator.has_animation(clip):
					animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
			animator.animation_finished.connect(_finished.bind(id))
			motion[id] = animator
			_play(id, &"Idle")
			animator.seek(fposmod(float((record.offset * 31) % 147) / 100.0, animator.current_animation_length), true)

const Places := preload("res://levels/village/residents/places_habitants.gd")

func place_for(id: String, stop: String) -> Vector3:
	var at: Vector3 = paths.spot(stop)
	var lane := Places.offset(stop,id)
	var offset: Vector3 = paths.village.global_basis * Vector3(lane.x,0,lane.y)
	return at + offset

func _target(id: String, status: Dictionary) -> Vector3:
	var t: float = status.travel
	var f: String = status.from
	var d: String = status.to
	var destination := place_for(id,d)
	if t >= 1.0 or f == d:
		return destination
	var key := "%s:%s>%s" % [id,f,d]
	if not route_cache.has(key):
		var route: PackedVector3Array = paths.itinerary(f,d)
		if route.is_empty():
			return place_for(id,f)
		route.insert(0,place_for(id,f))
		route.append(destination)
		route_cache[key] = route
	return rules.at_path(route_cache[key],t)

func _play(id: String, clip: StringName) -> void:
	var a: AnimationPlayer = motion.get(id)
	if a != null and a.has_animation(clip) and a.current_animation != clip:
		a.play(clip, 0.18)

func _finished(clip: StringName, id: String) -> void:
	if clip == &"Wave":
		_play(id, &"Idle")

func bind_progress(commit: Callable, saved: Dictionary = {}) -> bool:
	if not commit.is_valid() or (not saved.is_empty() and not pli.restore(saved)):
		return false
	_commit = commit
	if is_instance_valid(journal):
		_refresh_journal()
	return true

func _ready() -> void:
	hint = Label.new()
	hint.position = Vector2(26, 88)
	hint.add_theme_font_size_override("font_size", 18)
	add_child(hint)
	journal = Label.new()
	journal.add_theme_font_size_override("font_size", 19)
	journal.add_theme_constant_override("outline_size", 6)
	journal.add_theme_color_override("font_outline_color", Color("#19282c"))
	journal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(journal)
	journal.set_anchors_preset(Control.PRESET_TOP_WIDE)
	journal.offset_left = 26
	journal.offset_right = -26
	journal.offset_top = 112
	journal.offset_bottom = 112
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -300
	panel.offset_right = 300
	panel.offset_top = -216
	panel.offset_bottom = -36
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("#19282c")
	paper.border_color = Color("#82735b")
	paper.set_border_width_all(1)
	paper.set_corner_radius_all(12)
	paper.content_margin_left = 16
	paper.content_margin_right = 16
	paper.content_margin_top = 12
	paper.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", paper)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 15)
	panel.add_child(columns)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(102, 120)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columns.add_child(portrait)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 10)
	columns.add_child(rows)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 20)
	title_label.modulate = Color("#f1cb8b")
	body = Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = 310
	accept = Button.new()
	accept.pressed.connect(_choose)
	_close_button = Button.new()
	var close := _close_button
	close.text = "Fermer · Échap"
	close.pressed.connect(_close)
	for control in [title_label, body, accept, close]:
		rows.add_child(control)
	add_child(panel)
	panel.hide()
	_refresh_journal()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	if not panel.visible:
		minute = fposmod(minute + delta * MINUTES_PER_REAL_SECOND, 1440)
	for id: String in actors:
		if id == speaker_id or not roster.has(id):
			continue
		var actor: Node3D = actors[id]
		var status := rules.whereabouts(roster[id], minute)
		if paths != null:
			var next := _target(id, status)
			var direction := next - actor.global_position
			direction.y = 0.0
			if direction.length_squared() > 0.0000005:
				actor.rotation.y = lerp_angle(actor.rotation.y, atan2(direction.x,direction.z), minf(delta*9.0,1.0))
				_play(id, &"Walk")
			else:
				_play(id, &"Idle")
			actor.global_position = next
			continue
		if not markers.has(status.to):
			continue
		var target: Vector3 = markers[status.to].global_position
		if status.travel < 1.0 and markers.has(status.from) and status.from != status.to:
			var key := "%s>%s" % [status.from, status.to]
			# Si la carte ne fournit pas encore le chemin, attendre au repère de départ.
			var path: PackedVector3Array = routes.get(key, PackedVector3Array())
			target = markers[status.from].global_position if path.is_empty() else rules.at_path(path, status.travel)
		var heading := target - actor.global_position
		heading.y = 0.0
		if heading.length_squared() > 0.00001:
			actor.rotation.y = atan2(heading.x, heading.z)
		actor.global_position = target
	if not speaker_id.is_empty() and not _near(speaker_id):
		_close()
	focused_id = "" if paths != null and player.controls_suspended and not panel.visible else _nearest()
	hint.text = "" if focused_id.is_empty() or panel.visible else "F · Parler à %s" % roster[focused_id].name

	if pli.state() == "confie":
		_refresh_journal()

func _near(id: String) -> bool:
	return is_instance_valid(player) and actors.has(id) and player.global_position.distance_squared_to(actors[id].global_position) <= REACH * REACH

func _nearest() -> String:
	var distance := REACH * REACH
	var found := ""
	for id: String in actors:
		if not roster.has(id):
			continue
		var d := player.global_position.distance_squared_to(actors[id].global_position)
		if d < distance:
			distance = d
			found = id
	return found

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and panel.visible:
		_close()
	else:
		return
	get_viewport().set_input_as_handled()

func try_talk() -> bool:
	if panel.visible:
		return true
	var id := _nearest()
	if id.is_empty() or not _near(id):
		return false
	_open(id)
	return true

func _open(id: String) -> void:
	if not _near(id):
		return
	speaker_id = id
	if paths != null:
		var actor: Node3D = actors[id]
		var direction := player.global_position - actor.global_position
		if Vector2(direction.x,direction.z).length_squared() > 0.01:
			actor.rotation.y = atan2(direction.x,direction.z)
		_play(id, &"Wave")
		if not player.controls_suspended:
			player.controls_suspended = true
			owns_control_lock = true
	_show_dialogue()
	panel.show()
	(accept if accept.visible else _close_button).grab_focus()

func _show_dialogue() -> void:
	var record: Dictionary = roster[speaker_id]
	var answer := rules.speak(speaker_id, record, pli.state())
	portrait.texture = portraits.get(speaker_id)
	portrait.visible = portrait.texture != null
	title_label.text = "%s · %s" % [record.name, record.job]
	body.text = answer.text
	offered = answer.action
	accept.visible = _commit.is_valid() and not offered.is_empty()
	_close_button.text = "Pas maintenant · Échap" if accept.visible else "Fermer · Échap"
	accept.text = "Accepter le pli" if offered == "accepter_pli" else "Remettre le pli"

func _choose() -> void:
	if not panel.visible or not _near(speaker_id) or offered.is_empty():
		return
	failure_detail = ""
	if not pli.attempt(speaker_id, offered, _commit):
		body.text = "Le pli n’a pas pu être enregistré. Tu peux réessayer." if failure_detail.is_empty() else failure_detail
		return
	_refresh_journal()
	_show_dialogue()
	if not accept.visible:
		_close_button.grab_focus()

func _refresh_journal() -> void:
	match pli.state():
		"confie":
			var subtitle := _mina_landmark()
			var text := PLI_OBJECTIVE if subtitle.is_empty() else PLI_OBJECTIVE + "\n" + subtitle
			if journal.text != text:
				journal.text = text
		"livre":
			var retour := "Retour : prends le chemin de la Berge, au sud du village.\n" if paths != null else ""
			journal.text = "Le pli du soir · Terminé\n" + retour + "Balise : regarde près de la porte du foyer."
		_:
			journal.text = ""

func _mina_landmark() -> String:
	if not is_instance_valid(actors.get("mina")) or not roster.has("mina"):
		return ""
	var status := rules.whereabouts(roster["mina"], minute)
	var dest: String = MINA_LANDMARKS.get(status.to, "")
	if dest.is_empty():
		return ""
	if paths != null:
		if not paths.ids.has(status.to):
			return ""
	elif not markers.has(status.to):
		return ""
	if status.travel < 1.0 and status.from != status.to:
		# Ne pas annoncer un trajet si le déplacement suit son repli au départ.
		if paths != null:
			if not route_cache.has("mina:%s>%s" % [status.from, status.to]):
				return ""
		elif routes.get("%s>%s" % [status.from, status.to], PackedVector3Array()).is_empty():
			return ""
		return "Mina se dirige vers %s." % dest
	return "Mina est près de la bibliothèque." if status.to == "bibliotheque" else "Mina est sur la place."

func _close() -> void:
	if owns_control_lock and is_instance_valid(player):
		player.controls_suspended = false
	owns_control_lock = false
	speaker_id = ""
	offered = ""
	panel.hide()
