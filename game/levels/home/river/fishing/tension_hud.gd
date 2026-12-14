extends Control
## Interface de tension. Le cadran suit les règles, sans créer de seconde simulation.
const PAPER := Color("#f1e4c9")
const INK := Color("#101b21")
const TRACK := Color("#23343a")
const MOSS := Color("#82c9a7")
const GOLD := Color("#ebba76")
const CLAY := Color("#f19a81")
const MUTED := Color("#bad0cb")
const DIM := Color("#63817d")
const WIDTH := 444.0
const HEIGHT := 140.0
const GAUGE := Rect2(24, 47, 396, 18)
var marker := .5
var progress := 0.0
var danger := 0.0
var left := 0.34
var right := 0.66
var held := false
var surge := 0.0
var near_surge := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -196
	offset_bottom = -56
	hide()

func show_fight(active: bool, fight: RefCounted, pressing: bool, delta: float) -> void:
	var entering := active and not visible
	visible = active
	if not active:
		return
	marker = fight.tension if entering else lerpf(marker, fight.tension, 1.0 - exp(-27.0 * delta))
	progress = fight.progress / fight.TARGET
	danger = fight.danger / fight.DANGER_LIMIT
	left = fight.low()
	right = fight.high()
	held = pressing
	surge = fight.surge_strength()
	near_surge = fight.surge_warning()
	queue_redraw()

func _box(rect: Rect2, bg: Color, radius: int, border: Color = Color.TRANSPARENT) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(radius)
	style.set_border_width_all(0 if border.a <= 0.0 else 1)
	style.border_color = border
	draw_style_box(style, rect)

func _word(value: String, at: Vector2, height: int, col: Color) -> void:
	draw_string(get_theme_default_font(), at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, height, col)

func _right(value: String, x: float, y: float, height: int, col: Color) -> void:
	var span := get_theme_default_font().get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, height).x
	_word(value, Vector2(x - span, y), height, col)

func _draw() -> void:
	var k := minf(1., (size.x - 20.) / WIDTH)
	if k <= 0.0:
		return
	draw_set_transform(Vector2((size.x - WIDTH * k) * .5, size.y - HEIGHT * k), 0.0, Vector2.ONE * k)
	_box(Rect2(1, 5, WIDTH, HEIGHT - 1), Color("#0a1014bd"), 14)
	_box(Rect2(0, 0, WIDTH, HEIGHT - 1), Color("#101b21f4"), 14, DIM)
	draw_line(Vector2(24, 37), Vector2(420, 37), DIM.darkened(.3))
	_word("PÊCHE  /  TENSION DU FIL", Vector2(24, 27), 15, PAPER)
	_right("%d %%" % floori(progress * 100.0), 420., 27., 17, MOSS)
	_box(GAUGE, TRACK, 7)
	var a := GAUGE.position.x + GAUGE.size.x * left
	var b := GAUGE.position.x + GAUGE.size.x * right
	_box(Rect2(a, GAUGE.position.y, b - a, GAUGE.size.y), Color("#28564c"), 2)
	draw_line(Vector2(a, 45), Vector2(a, 68), MOSS, 2., true)
	draw_line(Vector2(b, 45), Vector2(b, 68), MOSS, 2., true)
	for i in range(1, 24):
		var x := GAUGE.position.x + GAUGE.size.x * i / 24.
		draw_line(Vector2(x, 58), Vector2(x, 63), DIM, 1., true)
	var x := lerpf(GAUGE.position.x, GAUGE.end.x, marker)
	var pin := MOSS if marker >= left and marker <= right else (CLAY if danger > .02 else GOLD)
	draw_line(Vector2(x, 44), Vector2(x, 69), pin, 2., true)
	draw_colored_polygon(PackedVector2Array([Vector2(x, 49), Vector2(x+6, 55), Vector2(x, 61), Vector2(x-6, 55)]), PAPER)
	_word("DÉTENDU", Vector2(24, 83), 11, MUTED)
	_word("ZONE STABLE", Vector2(188, 83), 11, MOSS)
	_right("TROP TENDU", 420., 83., 11, MUTED)
	_box(Rect2(24, 91, 396, 4), TRACK, 2)
	if progress > 0.0:
		_box(Rect2(24, 91, 396 * progress, 4), MOSS, 2)
	_box(Rect2(24, 105, 25, 22), GOLD if held else TRACK, 4, DIM)
	_word("F", Vector2(32, 121), 14, INK if held else PAPER)
	var help := "Maintiens" if marker < (left + right) * .5 - .07 else ("Relâche" if marker > (left + right) * .5 + .07 else "Dose la pression")
	_word(help, Vector2(59, 121), 14, PAPER)
	if danger > .02:
		_right("FIL EN DANGER", 420., 121., 13, CLAY)
	elif surge > .07:
		_right("LE POISSON TIRE !", 420., 121., 13, GOLD)
	elif near_surge:
		_right("À-COUP IMMINENT", 420., 121., 13, GOLD)
	else:
		_right("RAMÈNE LA PRISE", 420., 121., 12, MUTED)
