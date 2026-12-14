extends "res://levels/village/village_art.gd"
## Village, utilisable aussi comme scène autonome de recette.
const AREAS := {
	"Marché aux Lanternes": Rect2(-8,-5,18,13),
	"Ruelle des Artisans": Rect2(-26,-13,15,28),
	"Clos du Clocher": Rect2(-10,-19,23,11),
	"Jardins du Moulin": Rect2(20,-19,13,39),
}
@export var embedded := false
const PlayerScene := preload("res://actors/player.tscn")
var markers: Node3D
var player: CharacterBody3D
var cam: Camera3D
var hud: CanvasLayer
var hint: Label
var wheel: Node3D
var readout: Label
var overview := false
var previous_area := ""
var buildings := 0
var batches := 0
var source_surfaces := 0
var route_index := 0
const Landmarks := preload("res://levels/village/village_landmarks.gd")
const Sol := preload("res://levels/village/village_sol.gd")
var roads := Sol.new()
var ground_pieces: Array[MeshInstance3D] = []

func _ready() -> void:
	rng.seed = 71149
	if not embedded:
		_lighting()
	_build()

func _lighting() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#19293c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#bac8ec")
	env.ambient_light_energy = 0.44
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-48,-35,0)
	moon.light_color = Color("#d2d8fa")
	moon.light_energy = .70
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 56
	add_child(moon)

func _build() -> void:
	_ground()
	_market()
	_artisans()
	_civic()
	_mill_and_gardens()
	_south()
	_gardens_extra()
	_parcel_edges()
	_landscape_depth()
	var pigment := roads.paint()
	for tile in ground_pieces:
		tile.material_override=pigment
	_bake()

	markers = Node3D.new()
	markers.name = "Markers"
	add_child(markers)
	var catalog := {
		"Arrival": Vector3(2,.12,18), "Exit": Vector3(2,.12,20),
		"Square": Vector3(0,.12,3), "Mailbox": Vector3(4,.12,2),
		"Library": Vector3(7,.12,-13.1), "Bakery": Vector3(-7,.12,1.3),
		"West": Vector3(-16,.12,3), "BridgeNorthWest": Vector3(14,.12,-8),
		"BridgeNorthEast": Vector3(21,.12,-8), "BridgeSouthEast": Vector3(21,.12,10),
		"BridgeSouthWest": Vector3(14,.12,10), "Mill": Vector3(25,.12,-9.6),
		"Gardens": Vector3(26,.12,9), "Inn": Vector3(9,.12,14),
	}
	for key: String in catalog:
		marker(key,catalog[key])
	if embedded:
		return
	player = PlayerScene.instantiate()
	player.position = markers.get_node("Arrival").position
	add_child(player)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.current = true
	cam.size = 18
	add_child(cam)
	_camera(1)
	player.steering_camera = cam
	make_hud()
	readout = Label.new()
	readout.position = Vector2(26,86)
	readout.add_theme_color_override("font_color", Color("#ffd299"))
	hud.add_child(readout)
	var heading: Label = hud.get_child(0)
	heading.text = "LES SAULES  /  QUATRE QUARTIERS"

func _process(delta: float) -> void:
	if is_instance_valid(wheel):
		wheel.rotate_z(delta * .34)
	if not is_instance_valid(cam):
		return
	_camera(1.0-exp(-5.0*delta))
	var loc := ward(player.position)
	if previous_area != loc:
		readout.text = loc
		previous_area = loc

func _camera(weight: float) -> void:
	var focus := Vector3(3,0,0) if overview else player.position
	var goal := focus + Vector3(14,20,25)
	cam.position = cam.position.lerp(goal,weight)
	cam.look_at(cam.position - Vector3(14,20,25))
	cam.size = lerpf(cam.size,62.0 if overview else 18.0,weight)

func _unhandled_key_input(event: InputEvent) -> void:
	if embedded:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V:
		overview = not overview
		get_viewport().set_input_as_handled()

func marker(label: String, p: Vector3) -> void:
	var m := Marker3D.new()
	m.name = label
	m.position = p
	markers.add_child(m)

func make_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var heading := Label.new()
	heading.position = Vector2(26,22)
	heading.add_theme_color_override("font_color", Color("#ffe1a3"))
	heading.add_theme_font_size_override("font_size",24)
	hud.add_child(heading)
	hint = Label.new()
	hint.position = Vector2(26,58)
	hint.text = "ZQSD / flèches · V : vue d’ensemble"
	hud.add_child(hint)

func ward(position_on_map: Vector3) -> String:
	for name_: String in AREAS:
		if AREAS[name_].has_point(Vector2(position_on_map.x,position_on_map.z)):
			return name_
	return "Chemin de la Berge"

func _ground() -> void:
	box(Vector3(3,-.92,0), Vector3(61,1.45,42), "#283748")
	var river := ShaderMaterial.new()
	river.shader = preload("res://levels/village/village_quartiers_eau.gdshader")
	ground_pieces.append(box(Vector3(-6.5,-.17,0),Vector3(42,.34,42),"#536b5f",true))
	ground_pieces.append(box(Vector3(26,-.17,0),Vector3(15,.34,42),"#62765b",true))
	for i in 12:
		var rz := i * 3.5 - 19.25
		box(Vector3(16.50,-.143,rz),Vector3(4.0,.025,3.55),"#416e79").material_override=river
		for j in 3:
			var p := Vector3(15.14+j*1.26+rng.randf_range(-.24,.24),-.126,rz+rng.randf_range(-1.3,1.3))
			box(p,Vector3(.026,.012,rng.randf_range(.32,.85)),"#7799a0")
	for z in [-21.12,21.12]:
		barrier(Vector3(3,0.65,z),Vector3(61,1.5,.3))
	for x in [-27.62,33.62]:
		barrier(Vector3(x,0.65,0),Vector3(.3,1.5,42))
	for x in [14.48,18.55]:
		for strip in [[-15.15,11.7],[1.0,14.4],[16.4,9.2]]:
			barrier(Vector3(x,.48,strip[0]),Vector3(.12,1.35,strip[1]))
		_reeds(x-.24 if x < 17.0 else x+.24)
	for z in [-8.0,10.0]:
		_bridge(z)
	for route in [
		[Vector3(2,.0,18),Vector3(2,0,2),3.0],
		[Vector3(-20,0,4),Vector3(13,0,4),2.6],
		[Vector3(-16,0,12),Vector3(-16,0,-13),2.15],
		[Vector3(2,0,3),Vector3(2,0,-16),2.8],
		[Vector3(-17,0,-8),Vector3(15,0,-8),2.30],
		[Vector3(10,0,-8),Vector3(10,0,10),2.25],
		[Vector3(10,0,10),Vector3(15,0,10),2.2],
		[Vector3(19,0,-8),Vector3(27,0,-8),2.3],
		[Vector3(22,0,-8),Vector3(22,0,10),2.2],
		[Vector3(19,0,10),Vector3(30,0,10),2.1],
	]:
		_path(route[0],route[1],route[2])

func _path(a: Vector3,b: Vector3,w: float) -> void:
	route_index += 1
	var length:=a.distance_to(b)
	var delta: Vector3=(b-a).normalized()
	var side:=Vector3(-delta.z,0,delta.x)
	var count:=maxi(3,ceili(length/1.35))
	var last:=a
	for i in range(1,count+1):
		var t:=float(i)/count
		var point:=a.lerp(b,t)+side*sin(t*TAU+route_index)*sin(t*PI)*.64
		var width: float=w*(.94+.10*sin(i*.88+route_index))
		roads.segment(Vector2(last.x,last.z),Vector2(point.x,point.z),width)
		last=point
	var scatter:=RandomNumberGenerator.new()
	scatter.seed=791+route_index*112
	for i in roundi(length*2.1):
		var t:=scatter.randf_range(.046,.954)
		var center:=a.lerp(b,t)+side*sin(t*TAU+route_index)*sin(t*PI)*.64
		var r:=scatter.randf_range(.035,.096)
		var on_edge:=scatter.randf_range(w*.28,w*.45)*(1.0 if i%2==0 else -1.0)
		var q:=center+side*on_edge
		q.y=.012
		var stone:=cylinder(q,r,r*.44,6,["#98816f","#c4ac92","#aca198"][i%3])
		stone.rotation.y=scatter.randf_range(0,TAU)

func _bridge(z: float) -> void:
	box(Vector3(16.6,-.10,z),Vector3(5.8,.22,2.38),"#624c45",true)
	for i in 24:
		box(Vector3(13.78+i*.246,.034,z),Vector3(.225,.067,2.35),["#9a735b","#b18466","#a97a58"][i%3])
	for off in [-1.17,1.17]:
		var edge: float = z+off
		box(Vector3(16.6,.59,edge),Vector3(5.9,.12,.12),"#855f50",true)
		for x in [14.,15.4,16.9,18.2,19.5]:
			box(Vector3(x,.35,edge),Vector3(.15,.80,.15),"#7e5747")
	for x in [13.65,19.48]:
		lamppost(Vector3(x,0,z+1.29))

func _reeds(x: float) -> void:
	for i in 38:
		var z := rng.randf_range(-20,20)
		if absf(z+8) < 1.6 or absf(z-10) < 1.6:
			continue
		var p := Vector3(x+rng.randf_range(-.35,.35), .24,z)
		var leaf := cylinder(p,.04,.48,5,["#899d69","#a5aa70","#677f5e"][i%3])
		leaf.rotation.x = rng.randf_range(-.38,.38)
		if i % 4 == 0:
			cylinder(p+Vector3.UP*.21,.054,.14,6,"#815942")

func _market() -> void:
	# La place partage exactement la même peinture que les rues et les embranchements.
	roads.clearing(Vector2(-.25,1.7),Vector2(8.15,4.35))
	roads.clearing(Vector2(-2.2,-11.4),Vector2(6.65,2.60))
	roads.segment(Vector2(-7.12,-10.98),Vector2(-6.60,-8.13),1.65)
	roads.segment(Vector2(-2.13,-10.50),Vector2(-1.23,-8.19),2.02)
	roads.clearing(Vector2(-16.1,4.2),Vector2(3.2,2.15))
	roads.segment(Vector2(24.1,-8.02),Vector2(25.0,-10.51),1.83)
	roads.segment(Vector2(22.0,-1.7),Vector2(27.1,-1.15),1.2)
	roads.segment(Vector2(10.0,10.0),Vector2(8.55,14.2),1.43)
	for i in 145:
		var angle := rng.randf_range(0,TAU)
		var distance := sqrt(rng.randf())*.95
		var q:=Vector3(cos(angle)*distance*7.75-.25,.016,sin(angle)*distance*3.98+1.7)
		var is_paving:=Vector2(q.x+2,q.z-2.6).length()<2.12 and i%2==0
		var r:=rng.randf_range(.18,.30) if is_paving else rng.randf_range(.038,.107)
		var stone:=cylinder(q,r,.046 if is_paving else .024,7,["#a48777","#b79d83","#96908b","#bea890"][i%4])
		stone.rotation.y=angle
		if is_paving:
			stone.scale.z=rng.randf_range(.7,1.26)
	_facade(Vector3(-6.9,0,-.8), "#cc946d", "#8d5967", "BOULANGERIE",.86,0.)
	_facade(Vector3(7.5,0,-.5), "#c18f90", "#795f77", "FLEURISTE",.82,0.)
	_stall(Vector3(-3.9,0,-.7),"#a45d49","#e9bc83",false)
	_stall(Vector3(1.8,0,-.9),"#557b71","#d5cb8e",true)
	_stall(Vector3(5.55,0,3.4),"#727397","#e2ad93",true)
	Landmarks.fountain(self,Vector3(-2,0,2.6),.80)
	barrier(Vector3(-2,.38,2.6),Vector3(1.58,.65,1.58))
	_boxpost(Vector3(4,0,1.58))
	for p in [Vector3(-7.2,0,4.7),Vector3(7.15,0,5.1),Vector3(-5.55,0,-2.8),Vector3(6,0,-2.8)]:
		lamppost(p)
	var prior := Vector3(-6.9,3.10,-3.22)
	for i in 19:
		var x := -6.9 + (i+1)*.70
		var point := Vector3(x,2.38+.71*pow((float(i+1)-9.5)/9.5,2),-3.22)
		_branch(prior,point,.014,"#8c7268")
		if i<18:
			var flag := box(prior.lerp(point,.51)+Vector3.DOWN*.11,Vector3(.34,.24,.024),["#cf9774","#a17388","#d3b36a","#92a797"][i%4])
			flag.rotation.z = .13*sin(i*2.7)
		prior=point
	for x in [-6.9,6.4]:
		cylinder(Vector3(x,1.55,-3.22),.069,3.13,8,"#8b6d59")

func _artisans() -> void:
	for lot in [
		[Vector3(-20,0,-6.8),"#b98678","#825f73","POTERIE",.84,-.16],
		[Vector3(-12.2,0,-5.1),"#aeaaa0","#576c78","MENUISERIE",.91,.16],
		[Vector3(-21.0,0,4.5),"#a1a578","#795f57","COUTURE",.91,1.31],
		[Vector3(-20.0,0,10),"#ad8d74","#795e6f","HORLOGER",.74,1.25],
		[Vector3(-12.0,0,9.2),"#9ea88a","#76606a","HERBORISTERIE",.84,-.19],
	]:
		_facade(lot[0],lot[1],lot[2],lot[3],lot[4],lot[5])
	for p in [Vector3(-18.65,0,1.7),Vector3(-17.8,0,-4),Vector3(-13.6,0,6.35)]:
		lamppost(p)
	for j in 10:
		var p := Vector3(-20.5+j*.29,.17,-4.73)
		cylinder(p,.10+.035*(j%3),.28+.07*(j%3),9,["#bf7b61","#b39876","#767c89"][j%3])
	for j in 5:
		box(Vector3(-12.25,.14+j*.047,-3.35),Vector3(1.75,.066,.19),"#b08059")
	for j in 6:
		_flower(Vector3(-11.5+j*.27,0,10.9),j)

func _civic() -> void:
	_facade(Vector3(7,0,-15.0),"#9fb5ad","#486d78","BIBLIOTHÈQUE",1.14,.0)
	_facade(Vector3(-1,0,-16.3),"#b8aa96","#6b6379","MAIRIE",1.12,-.08)
	_facade(Vector3(-8.1,0,-12.2),"#bb9f7d","#586979","ÉCOLE",.93,.16)
	_facade(Vector3(12.1,0,-16.8),"#9a9f91","#585971","MAISON HAUTE",.86,-.16)
	Landmarks.fountain(self,Vector3(-3.7,0,-12.1),.64,1)
	barrier(Vector3(-3.7,.28,-12.1),Vector3(.88,.52,.88))
	for i in 4:
		box(Vector3(-5.5+i*1.0,.22,-10.65),Vector3(.76,.38,.27),"#8b7967")
	for p in [Vector3(-4.8,0,-13),Vector3(4.05,0,-13),Vector3(10.3,0,-12.3)]:
		lamppost(p)
	for i in 12:
		var p := Vector3(4.8+i%6*.55,0,-11.9+float(i/6)*.57)
		_flower(p,i+1)

func _mill_and_gardens() -> void:
	_facade(Vector3(25,0,-12.1),"#ac8f71","#715d60","MOULIN",1.06,0.)
	_greenhouse(Vector3(28.6,0,-1.7))
	_facade(Vector3(27.5,0,14.3),"#c9a477","#80766a","MAISON DES RUCHES",.84,PI)
	wheel = Node3D.new()
	wheel.position = Vector3(25.05,2.8,-10.43)
	add_child(wheel)
	for i in 4:
		var paddle := MeshInstance3D.new()
		var blade := BoxMesh.new()
		blade.size=Vector3(.46,2.35,.092)
		paddle.mesh=blade
		paddle.material_override=material("#d1baa0")
		var angle := i*TAU/4
		paddle.rotation.z = angle
		paddle.position = Vector3(-sin(angle),cos(angle),0)*1.12
		wheel.add_child(paddle)
	for col in 3:
		for row in 2:
			var p := Vector3(24.2+col*2.5,0,2.2+row*2.3)
			box(p+Vector3.UP*.084,Vector3(1.83,.16,1.62),"#745941")
			for i in 3:
				for j in 3:
					_flower(p+Vector3(i*.43-.43,0,j*.42-.42), row*2+col+i)
	for i in 5:
		var p := Vector3(24+i*1.55,0,17.3)
		for j in 4:
			box(p+Vector3.UP*(.16+j*.13),Vector3(.61-j*.075,.13,.56-j*.065),"#bb9253")
	for i in 6:
		tree(Vector3(30.9 if i%2==0 else 32.2,0,-17.5+i*3.1))
	for p in [Vector3(24,0,-6.95),Vector3(21.3,0,2.2),Vector3(24.2,0,11.6)]:
		lamppost(p)

func _south() -> void:
	_facade(Vector3(8.9,0,16.2),"#b58262","#7e505b","AUBERGE",1.13,PI)
	_facade(Vector3(-5.0,0,14.35),"#a7a291","#5f737c","LOGIS DU PONT",.98,.20)
	for i in 11:
		var p := Vector3(-24.6+i%4*2.5,0,-18.5+float(i/4)*34.5)
		if p.z < 20.25: tree(p)
	for p in [Vector3(-3.0,0,12),Vector3(12.2,0,16.1),Vector3(6.7,0,19.0),Vector3(-4.8,0,18.1)]:
		tree(p)
	for p in [Vector3(3.9,0,17.9),Vector3(.1,0,13.3),Vector3(7,0,10.9)]:
		lamppost(p)
	for i in 7:
		var p := Vector3(6.4+i*.52,.24,13.87)
		cylinder(p,.22,.46,9,"#93684f")

func _greenhouse(p: Vector3) -> void:
	buildings += 1
	box(p+Vector3.UP*.15,Vector3(3.55,.29,2.38),"#978977",true)
	box(p+Vector3.UP*.85,Vector3(3.40,1.35,2.2),"#769e89",true,.15)
	for i in 7:
		var x := -.0+(i-3)*.51
		box(p+Vector3(x,.91,1.12),Vector3(.09,1.42,.09),"#567769")
		for side in [-1,1]:
			var pane := box(p+Vector3(x,1.71,side*.54),Vector3(.49,.065,1.26),["#8bab93","#a4ba9e","#9bb39c"][i%3],false,.19)
			pane.rotation.x=side*.51
			var bar := box(p+Vector3(x-.24,1.77,side*.54),Vector3(.055,.058,1.31),"#5d7d71")
			bar.rotation.x=side*.51
	box(p+Vector3(0,1.50,1.15),Vector3(3.48,.075,.11),"#5d7d71")
	box(p+Vector3(0,.70,1.16),Vector3(.62,1.03,.115),"#6b7366")
	_flower(p+Vector3(.86,0,1.56),2)
	_flower(p+Vector3(-.86,0,1.56),3)

func _gardens_extra() -> void:
	for spec in [
		[Vector3(-8.9,0,5.8),1.6,5], [Vector3(-10.0,0,2.1),1.42,4],
		[Vector3(-7.8,0,-6.0),1.45,3], [Vector3(-2.2,0,-11),1.4,8],
		[Vector3(-10.0,0,16.3),2.88,14], [Vector3(-18.9,0,15.4),2.20,13],
		[Vector3(7,0,8),1.95,10], [Vector3(11.9,0,-2.5),1.24,5],
		[Vector3(31.3,0,14.7),2.0,10], [Vector3(26.9,0,6.9),1.6,10],
	]:
		var center: Vector3=spec[0]
		var radius: float=spec[1]
		var number: int=spec[2]
		for i in number:
			var a := i*2.39
			var q := center+Vector3(cos(a),0,sin(a))*radius*rng.randf_range(.31,.77)
			var petal := cylinder(q+Vector3.UP*.15,.10,.27,5,["#89996d","#71886d","#acaa7f"][i%3])
			petal.rotation.z=.45*sin(a)
			if i%2==0:
				_flower(q+Vector3(.13,0,.13),i)
	for at in [Vector3(-9.8,0,16.7),Vector3(-15,0,15.4),Vector3(7.6,0,8.52),Vector3(12.3,0,-2.3),Vector3(4.15,0,-4.75)]:
		tree(at)
	for row in 2:
		for col in 4:
			var p := Vector3(-23.3+col*1.45,0,13.7+row*2.05)
			box(p+Vector3.UP*.19,Vector3(.95,.12,.36),"#9c7c53")
			for x in [-.35,.35]:
				box(p+Vector3(x,.10,0),Vector3(.14,.20,.30),"#755f4e")
			for j in 3:
				_flower(p+Vector3(j*.22-.22,.23,0),row+col+j)

func _parcel_edges() -> void:
	var meadow := PaperLeaf.new()
	var hues := [Color("#48604d"),Color("#5d7358"),Color("#708156"),Color("#405f58")]
	var local := RandomNumberGenerator.new()
	local.seed=201907
	for at: Vector3 in [Vector3(-9.7,0,6.6),Vector3(-11,0,1.2),Vector3(-5.3,0,-4),Vector3(4.7,0,-4.4),Vector3(12.4,0,5.5),Vector3(12.1,0,7.3),Vector3(7.6,0,9),Vector3(-5.1,0,9.7),Vector3(-6.7,0,14.4),Vector3(5.2,0,13.4),Vector3(11.9,0,13.4),Vector3(24.1,0,-4.1),Vector3(20.3,0,2.1),Vector3(26.4,0,7.1),Vector3(-17,0,-14.5),Vector3(8.7,0,-11.2)]:
		for i in 24:
			var a:=local.randf_range(0,TAU)
			var n:=sqrt(local.randf())*1.03
			var root:=at+Vector3(cos(a)*n,.004,sin(a)*n)
			for j in 3:
				var spread:=Vector3(cos(a+j*1.7),0,sin(a+j*1.7))
				var end:=root+Vector3.UP*local.randf_range(.10,.30)+spread*local.randf_range(.08,.31)
				meadow.leaf(root,end,local.randf_range(.017,.036),hues[(i+j)%4],float(j))
		for i in 2:
			var angle:=local.randf_range(0,TAU)
			var rock:=cylinder(at+Vector3(cos(angle)*.76,.10,sin(angle)*.76),local.randf_range(.17,.33),.16,7,"#5a6674")
			rock.rotation.y=angle
			rock.scale.z=.75
	var foliage := MeshInstance3D.new()
	foliage.mesh=meadow.mesh()
	if paper_leaves: foliage.material_override=paper_leaves
	add_child(foliage)
	for edge in [
		[Vector3(-9,0,11.8),Vector3(-3.8,0,11.8)],
		[Vector3(-24.6,0,-2.5),Vector3(-24.6,0,5.8)],
		[Vector3(-8.8,0,-14.2),Vector3(-4.3,0,-14.45)],
		[Vector3(23.2,0,.7),Vector3(29.6,0,.7)],
		[Vector3(24.0,0,13.2),Vector3(31.3,0,13.2)],
	]:
		_fence(edge[0],edge[1])

func _fence(a: Vector3,b: Vector3) -> void:
	var length:=a.distance_to(b)
	var count:=ceili(length/1.3)
	for i in range(count+1):
		var point:=a.lerp(b,float(i)/count)
		box(point+Vector3.UP*.268,Vector3(.101,.54,.105),"#7e5149").material_override=wood("#8b6158",true)
		if i==count: break
		var next:=a.lerp(b,float(i+1)/count)
		for y in [.18,.37]:
			var rail:=box(point.lerp(next,.5)+Vector3.UP*y,Vector3(point.distance_to(next),.066,.054),"#8a6158")
			rail.rotation.y=atan2(point.z-next.z,next.x-point.x)
			rail.material_override=wood("#9a6857")

func _facade(p: Vector3,walls: String,tiles: String,name_: String,s: float,angle: float) -> void:
	buildings += 1
	var before := get_child_count()
	cottage(Vector3.ZERO,walls,tiles,name_)
	_facade_details(name_,walls,tiles)
	Landmarks.decorate_house(self,name_,walls,tiles)
	var pieces := get_children().slice(before)
	var house := Node3D.new()
	add_child(house)
	for piece: Node3D in pieces:
		piece.reparent(house,false)
	house.scale=Vector3.ONE*s
	house.rotation.y=angle
	house.position=p

func _stall(p: Vector3,a: String,b: String,greens: bool) -> void:
	for x in [-.9,.9]:
		for z in [-.49,.49]:
			box(p+Vector3(x,.91,z),Vector3(.105,1.82,.095),"#77584b")
	box(p+Vector3(0,.82,0),Vector3(1.84,.13,.96),"#ae7e5c",true)
	for i in 9:
		var x := -.9+i*.222
		var roof_panel := box(p+Vector3(x,1.84,0),Vector3(.22,.072,1.25),a if i%2==0 else b)
		roof_panel.rotation.x = .18
		box(p+Vector3(x,1.67,.63),Vector3(.216,.24,.055),a if i%2==0 else b)
	for i in 4:
		for j in 3:
			var v := p+Vector3(i*.36-.54,.98,j*.23-.23)
			cylinder(v,.095,.15,8, ["#91a469","#b0aa68","#7e9476"][j] if greens else ["#ae6a4b","#d09258","#b78651"][i%3])

func _flower(p: Vector3,i: int) -> void:
	var height := .25+sin(i*1.75)*.1
	cylinder(p+Vector3.UP*height*.52,.025,height,5,"#5b7d59")
	cylinder(p+Vector3.UP*height,.080,.063,7,["#d59186","#e0b56d","#b6a5bf","#e1cf9d"][i%4])

func _boxpost(p: Vector3) -> void:
	box(p+Vector3.UP*.49,Vector3(.16,.98,.18),"#604d45")
	box(p+Vector3.UP*.99,Vector3(.57,.34,.36),"#ba674f",true)
	box(p+Vector3(0,1.02,.185),Vector3(.33,.046,.017),"#422e2d")

func _bake() -> void:
	# Batching par matériau pour garder les tuiles, pavés, étals et plates-bandes sans milliers d’appels.
	var draw := {}
	var old: Array[MeshInstance3D] = []
	for n in find_children("*","MeshInstance3D",true,false):
		if wheel.is_ancestor_of(n) or n.name in [&"Rameaux",&"FeuillesPliees"]:
			continue
		var visual := n as MeshInstance3D
		if not visual.mesh or not visual.material_override:
			continue
		var m: Material = visual.material_override
		if not draw.has(m):
			var surface := SurfaceTool.new()
			surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			draw[m] = surface
		draw[m].append_from(visual.mesh,0,global_transform.affine_inverse()*visual.global_transform)
		old.append(visual)
	source_surfaces=old.size()
	for m in draw:
		var visual := MeshInstance3D.new()
		visual.mesh=draw[m].commit()
		visual.material_override=m
		add_child(visual)
		batches+=1
	for visual in old:
		visual.queue_free()

func _facade_details(kind: String, walls: String, tiles: String) -> void:
	match kind:
		"BOULANGERIE":
			for i in 12:
				var x := -1.32 + i*.24
				var cloth := box(Vector3(x,1.77,1.71),Vector3(.235,.062,.64),"#b56c54" if i%2==0 else "#e2b78a")
				cloth.rotation.x=.22
			box(Vector3(-1.32,.82,1.43),Vector3(.9,.10,.27),"#835848")
			for i in 5:
				var loaf := cylinder(Vector3(-1.62+i*.15,.95,1.52),.081,.21,8,"#d1a063")
				loaf.rotation.z=.31*i-.62
		"POTERIE", "FLEURISTE", "HERBORISTERIE":
			var tint := "#65505b" if kind=="POTERIE" else "#647e67"
			for x in [-1.23,1.23]:
				box(Vector3(x,.91,1.48),Vector3(.90,.20,.28),tint)
				for i in 4:
					var f := Vector3(x-.31+i*.18,1.02,1.52)
					if kind=="POTERIE": cylinder(f,.074,.21+i*.027,10,"#c28b71")
					else: _flower(f, i)
		"MENUISERIE":
			box(Vector3(1.26,.62,1.50),Vector3(1.10,.11,.46),"#bb946b")
			for x in [.9,1.62]:
				box(Vector3(x,.35,1.55),Vector3(.098,.58,.11),"#716057")
			for i in 4:
				box(Vector3(1.24,.72+i*.052,1.57),Vector3(.82,.041,.14),"#c6a37a")
		"BIBLIOTHÈQUE":
			for x in [-1.47,-1.00,1.00,1.47]:
				box(Vector3(x,1.46,1.454),Vector3(.058,.54,.060),"#675858")
			box(Vector3(0,.15,1.53),Vector3(1.48,.20,.50),"#827e7b")
			var seal := cylinder(Vector3(0,2.38,1.372),.22,.065,12,"#d1ae77")
			seal.rotation.x=PI*.5
		"MAIRIE", "ÉCOLE":
			for x in [-1.45,1.45]:
				box(Vector3(x,1.55,1.48),Vector3(.075,1.56,.075),"#927350")
				box(Vector3(x+.18,1.76,1.48),Vector3(.34,.55,.055),"#806a85" if kind=="MAIRIE" else "#6d8e82")
			box(Vector3(0,.14,1.55),Vector3(1.45,.22,.46),"#9b9091")
		"AUBERGE":
			box(Vector3(0,2.0,1.81),Vector3(3.2,.15,1.06),tiles)
			for x in [-1.44,1.44]:
				box(Vector3(x,.95,2.13),Vector3(.105,1.9,.105),"#7e5748")
				cylinder(Vector3(x,.33,1.64),.25,.67,12,"#865d48")
		"HORLOGER":
			var dial := cylinder(Vector3(0,2.26,1.46),.29,.085,18,"#d7c6a6")
			dial.rotation.x=PI*.5
			box(Vector3(-.052,2.27,1.513),Vector3(.14,.022,.021),"#5d4854")
			box(Vector3(0,2.34,1.518),Vector3(.021,.16,.022),"#5d4854")
		_:
			for x in [-1.65,1.65]:
				box(Vector3(x,.32,1.32),Vector3(.25,.65,.14),walls)

func _landscape_depth() -> void:
	# La silhouette du terrain se prolonge au-delà des limites jouables.
	# Les colliders du sol, du canal et des rues restent strictement inchangés.
	_rim_landscape()
	for at in [Vector3(-24.4,0,-13.1),Vector3(-20.9,0,-17.2),Vector3(-14.8,0,-17.5),Vector3(-5.4,0,-18.9),Vector3(10.2,0,-18.8),Vector3(31.3,0,-16.3),Vector3(32.4,0,13.4),Vector3(-7.3,0,17.1)]:
		_hedge(at)
	var r:=RandomNumberGenerator.new()
	r.seed=157191
	for y in range(25):
		var z:=r.randf_range(-20.4,20.4)
		if absf(z+8.0)<1.50 or absf(z-10.0)<1.50:
			continue
		var x:=14.53 if y%2==0 else 18.51
		var outside:= -1.0 if y%2==0 else 1.0
		var clay := cylinder(Vector3(x+.08*outside,-.034,z),r.randf_range(.13,.31),.12,7,["#5e716b","#839087","#717d76"][y%3])
		clay.scale.z=r.randf_range(.77,1.31)
		clay.rotation.y=r.randf_range(0,TAU)
		if y%3==0:
			var pad := cylinder(Vector3(x-.34*outside,-.115,z+.15),.17,.029,9,"#527c66")
			pad.rotation.y=r.randf_range(0,TAU)
			if y%6==0:
				_flower(Vector3(x-.34*outside,-.21,z+.15),y)
	for i in 8:
		var p := Vector3(30.9+cos(i*2.39)*.58,.0,2.8+i*.70)
		_hedge(p)

func _rim_landscape() -> void:
	var land:=SurfaceTool.new()
	land.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Quatre bandes d'une grille continue : ni bosses superposées, ni volumes en conflit.
	for band in [
		[Vector2(-35.5,-29),Vector2(41.5,-21)],
		[Vector2(-35.5,21),Vector2(41.5,27)],
		[Vector2(-35.5,-21),Vector2(-27.5,21)],
		[Vector2(33.5,-21),Vector2(41.5,21)]
	]:
		var lo: Vector2=band[0]
		var hi: Vector2=band[1]
		for row in roundi(hi.y-lo.y):
			for column in roundi(hi.x-lo.x):
				var corner:=lo+Vector2(column,row)
				for offset in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
					var at: Vector2=corner+offset
					var land_border:=maxf(maxf(-27.5-at.x,at.x-33.5),absf(at.y)-21.0)
					var rise:=smoothstep(.15,3.8,land_border)
					var ridge:=sin(at.x*.41+at.y*.33)*.51+sin(at.y*.83-at.x*.21)*.28
					var fall:=smoothstep(5.5,8.0,land_border)
					land.add_vertex(Vector3(at.x,-.039+rise*(.72+ridge)-fall*.95,at.y))
	land.generate_normals()
	var terrain:=MeshInstance3D.new()
	terrain.mesh=land.commit()
	terrain.material_override=paper(Color("#3a5452"),Color("#627557"))
	add_child(terrain)

func _hedge(at: Vector3) -> void:
	var shrub:=PaperLeaf.new()
	var ink: Array[Color]=[Color("#385e52"),Color("#567462"),Color("#738669"),Color("#a29e73")]
	for i in 51:
		var a:=i*2.39996
		var radius:=sqrt(float(i+1)/51.0)*.62
		var spoke:=Vector3(cos(a),0,sin(a))
		var core:=at+spoke*radius+Vector3.UP*(.40-.26*radius+.071*sin(i*1.25))
		var end:=core+spoke*.23+Vector3.UP*(.10+.08*cos(i))
		shrub.leaf(core,end,.065,ink[i%4],float(i)*.67)
	var brush:=MeshInstance3D.new()
	brush.mesh=shrub.mesh()
	if paper_leaves: brush.material_override=paper_leaves
	add_child(brush)
