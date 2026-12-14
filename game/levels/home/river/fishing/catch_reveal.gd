extends Control
## Ajoutez ce Control à un CanvasLayer ; toute la surface traverse les entrées.
const FISH := preload("gardon_illustration.svg")
const PANEL_SIZE := Vector2(452, 268)
const HOLD_TIME := 3.8
const CREAM := Color("#f5e1b5")
const GOLD := Color("#cba368")
const FAINT := Color("#9da890")
var _motion: Tween
var _lift := 0.0:
	set(value):
		_lift = value
		queue_redraw()
var _unveil := 1.0:
	set(value):
		_unveil = value
		queue_redraw()
var _fish_name := ""
var _in_bag := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	hide()

func reveal(fish_name: String, stowed: bool) -> void:
	if _motion != null and _motion.is_valid():
		_motion.kill()
	_fish_name = fish_name.strip_edges()
	if _fish_name.is_empty():
		_fish_name = "Poisson"
	_in_bag = stowed
	_lift = 22.0
	_unveil = 0.0
	modulate.a = 0.0
	show()
	queue_redraw()
	_motion = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_motion.set_parallel(true)
	_motion.tween_property(self, "modulate:a", 1.0, 0.28)
	_motion.tween_property(self, "_lift", 0.0, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion.tween_property(self, "_unveil", 1.0, 0.68).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_motion.set_parallel(false)
	_motion.tween_interval(HOLD_TIME)
	_motion.tween_property(self, "modulate:a", 0.0, 0.33)
	_motion.tween_callback(hide)

func dismiss() -> void:
	if _motion != null and _motion.is_valid():
		_motion.kill()
	hide()

func _draw() -> void:
	if _fish_name.is_empty():
		return
	var actual := Vector2(minf(size.x - 26.0, PANEL_SIZE.x), PANEL_SIZE.y)
	if actual.x <= 0.0:
		return
	var pos := Vector2((size.x - actual.x) * .5, clampf(size.y * .10, 26.0, 76.0) + _lift)
	var rect := Rect2(pos, actual)
	var shadow := StyleBoxFlat.new()
	shadow.bg_color = Color(.035, .06, .07, .52)
	shadow.set_corner_radius_all(14)
	draw_style_box(shadow, Rect2(pos + Vector2(0,7), actual))
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("#192931")
	paper.border_color = Color("#a17b51")
	paper.set_border_width_all(1)
	paper.set_corner_radius_all(13)
	draw_style_box(paper, rect)
	var mid := rect.get_center().x
	draw_rect(Rect2(pos + Vector2(13, 13), actual - Vector2(26, 26)), Color("#384840"), false, 1)
	draw_line(pos + Vector2(24, 53), Vector2(rect.end.x - 24, pos.y + 53), Color("#5d6651"), 1)
	draw_line(pos + Vector2(24, 211), Vector2(rect.end.x - 24, pos.y + 211), Color("#5d6651"), 1)
	for i in range(7):
		var x := lerpf(pos.x + 35, rect.end.x - 35, float(i) / 6.0)
		draw_line(Vector2(x,pos.y+204), Vector2(x,pos.y+208), Color("#738477"),1)
	draw_string(ThemeDB.fallback_font, Vector2(pos.x + 26, pos.y + 36), "L A N T E R N E    /    C A R N E T   D E   P Ê C H E", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, GOLD)
	var n := "%s" % _fish_name
	if n.length() > 19:
		n = n.left(18) + "…"
	_center(n, mid, pos.y + 91, 29, CREAM)
	var fish_w := minf(314.0, actual.x - 56.0) * lerpf(.76, 1.0, _unveil)
	var fish_h := 117.0 * lerpf(.81, 1.0, _unveil)
	var fish_center := Vector2(mid, pos.y + 149.0 + 14.0 * (1.0 - _unveil))
	draw_texture_rect(FISH, Rect2(fish_center - Vector2(fish_w, fish_h) * .5, Vector2(fish_w, fish_h)), false, Color(1., 1., 1., _unveil))
	for i in range(7):
		var angle := -PI + .43 + float(i) * .38
		var point := fish_center + Vector2(cos(angle) * fish_w * .47, sin(angle) * 47.) * (.75 + _unveil * .3)
		var spark := Color(GOLD, sin(_unveil * PI) * .85)
		draw_line(point - Vector2(4, 0), point + Vector2(4, 0), spark, 1.4, true)
		draw_line(point - Vector2(0, 4), point + Vector2(0, 4), spark, 1.4, true)
	_center("Bravo, vous avez pêché !" if _in_bag else "Bravo !  ·  À récupérer sur la berge", mid, pos.y + 238, 16, CREAM)
	if _in_bag:
		_center("+1 au sac", mid, pos.y + 254, 11, FAINT)

func _center(line: String, x: float, y: float, px: int, tint: Color) -> void:
	var type := ThemeDB.fallback_font
	var w := type.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(type, Vector2(x - w * .5, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)
