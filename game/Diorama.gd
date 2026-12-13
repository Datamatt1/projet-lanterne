extends Node3D
## Une maquette en volume, sans image de décor. Les couleurs, positions et tailles
## sont éditables ci-dessous ; chaque fonction construit de vrais nœuds Godot.
const PAPER: Shader = preload("res://papier.gdshader")
const WATER: Shader = preload("res://Water.gdshader")
const SPAWN := Vector3(-3.8, 0.02, 6.35)
const BORDER_X := 11.35
const BORDER_Z := 8.15
const WATER_MIN := 3.65
const WATER_MAX := 6.22
const CROSS_Z := 1.15
const SPEED := 4.2
var rng := RandomNumberGenerator.new()
var library: Dictionary = {}
var camera := Camera3D.new()
var body := CharacterBody3D.new()
var character := Node3D.new()
var body_mesh := Node3D.new()
var left_leg := Node3D.new()
var right_leg := Node3D.new()
var left_arm := Node3D.new()
var right_arm := Node3D.new()
var hud := CanvasLayer.new()
var t := 0.0
var gait := 0.0
var travel := false
var camera_yaw := -0.36
var yaw_goal := -0.36
var camera_size := 18.4
var zoom_goal := 18.4
var camera_focus := Vector3(0,0.18,0.1)
var mode_test := false
var log_lines: Array[String] = []
var trees: Array[Node3D] = []
var lantern_lights: Array[OmniLight3D] = []
var lantern_intensity: Array[float] = []
var fireflies: Array[MeshInstance3D] = []
var firefly_home: Array[Vector3] = []

func _ready() -> void:
	rng.seed = 225641
	scenery_lighting()
	stage()
	veillee()
	make_avatar()
	make_ui()
	setup_keys()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = camera_size
	add_child(camera)
	aim_camera(1)
	if "--recette-papier" in OS.get_cmdline_user_args():
		mode_test = true
		recipe.call_deferred()

func mat(hex: String) -> Material:
	if library.has(hex):
		return library[hex]
	var m := ShaderMaterial.new()
	m.shader = PAPER
	m.set_shader_parameter("paper",Color(hex))
	library[hex] = m
	return m

func mesh(parent: Node3D, model: Mesh, p: Vector3, albedo: Material) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = model
	inst.material_override = albedo
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		inst.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	parent.add_child(inst)
	inst.position = p
	return inst

func slab(parent: Node3D, p: Vector3, s: Vector3, h: String) -> MeshInstance3D:
	var model := BoxMesh.new()
	model.size = s
	return mesh(parent, model, p, mat(h))

func rock(parent: Node3D, p: Vector3, s: Vector3, h: String, rings: int = 5) -> MeshInstance3D:
	var model := SphereMesh.new()
	model.radial_segments = 12
	model.rings = rings
	var inst := mesh(parent,model,p,mat(h))
	inst.scale = s
	return inst

func disk(parent: Node3D, p: Vector3, r: float, height: float, h: String, steps: int = 48, base_r: float = -1.0) -> MeshInstance3D:
	var model := CylinderMesh.new()
	model.top_radius = r
	model.bottom_radius = r if base_r < 0 else base_r
	model.radial_segments = steps
	model.rings = 2
	model.height = height
	return mesh(parent,model,p,mat(h))

func beam(parent: Node3D, a: Vector3,b: Vector3,w: float, h: String) -> MeshInstance3D:
	var center := (a+b)*0.5
	var inst := slab(parent,center,Vector3(w,a.distance_to(b),w),h)
	var axis := (b-a).normalized()
	var along := Vector3.FORWARD if absf(axis.dot(Vector3.FORWARD)) < 0.93 else Vector3.RIGHT
	var perp := along.cross(axis).normalized()
	inst.basis = Basis(perp, axis, perp.cross(axis))
	return inst

func group(parent: Node3D,p: Vector3) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.position=p
	return n

func collider(s: Vector3, p: Vector3, label: String) -> void:
	var instance := StaticBody3D.new()
	instance.name = label
	add_child(instance)
	instance.position = p
	var geom := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size=s
	geom.shape=shape
	instance.add_child(geom)

func scenery_lighting() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#181a2d")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a69ecf")
	env.ambient_light_energy = 0.38
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.93
	env.ssao_enabled = false
	env.ssao_radius = 1.48
	env.ssao_intensity = 0.87
	env_node.environment = env
	add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-56,-39,0)
	sun.light_color = Color("#b2cbff")
	sun.light_energy = 0.39
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 56
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_blend_splits = true
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-31,118,0)
	fill.light_color = Color("#ada5eb")
	fill.light_energy = 0.13
	add_child(fill)
	night_backdrop()

func path_slab(a: Vector2, b: Vector2, width: float, h: String, y: float = 0.025) -> void:
	var middle := (a+b)*0.5
	var d := b-a
	var fragment := slab(self, Vector3(middle.x,y,middle.y),Vector3(width,0.028,d.length()+0.12),h)
	fragment.rotation.y=atan2(d.x,d.y)
	disk(self,Vector3(a.x,y,a.y),width*0.5,0.027,h,24)
	disk(self,Vector3(b.x,y,b.y),width*0.5,0.027,h,24)

func walkable_route(points: Array[Vector2], width: float) -> void:
	for i in range(points.size()-1):
		var a:=points[i]
		var b:=points[i+1]
		path_slab(a,b,width*1.12,"8d727a",0.018)
	for i in range(points.size()-1):
		path_slab(points[i],points[i+1],width,"ba9b97",0.035)

func stage() -> void:
	slab(self,Vector3(0,-1.39,0),Vector3(24.4,0.19,17.92),"77543e")
	slab(self,Vector3(0,-1.16,0),Vector3(24.18,0.29,17.7),"c19770")
	slab(self,Vector3(0,-0.79,0),Vector3(23.86,0.44,17.45),"a97857")
	slab(self,Vector3(0,-0.49,0),Vector3(23.68,0.22,17.24),"bc8b64")
	var left_center := (-11.81+WATER_MIN)*0.5
	var right_center := (11.81+WATER_MAX)*0.5
	var left_width:=WATER_MIN+11.81
	var right_width:=11.81-WATER_MAX
	for i in [Vector2(left_center,left_width),Vector2(right_center,right_width)]:
		slab(self,Vector3(i.x,-0.21,0),Vector3(i.y,0.38,17.16),"566077")
		slab(self,Vector3(i.x,-0.04,0),Vector3(i.y,0.085,17.16),"5e7977")
	slab(self,Vector3((WATER_MIN+WATER_MAX)/2.0,-0.36,0),Vector3(WATER_MAX-WATER_MIN,0.27,17.17),"797d59")
	var stream := PlaneMesh.new()
	stream.size = Vector2(WATER_MAX-WATER_MIN,17.2)
	var running := ShaderMaterial.new()
	running.shader = WATER
	mesh(self,stream,Vector3((WATER_MIN+WATER_MAX)/2.0,-0.105,0),running)
	collider(Vector3(0.7,1.8,17.1),Vector3(-11.7,0.18,0),"BordOuest")
	collider(Vector3(0.7,1.8,17.1),Vector3(11.7,0.18,0),"BordEst")
	collider(Vector3(23,1.8,0.6),Vector3(0,0.26,-8.35),"BordNord")
	collider(Vector3(23,1.8,0.6),Vector3(0,0.26,8.35),"BordSud")
	collider(Vector3(2.65,1.4,8.72), Vector3(4.93,0.14,-4.04),"RuisseauNord")
	collider(Vector3(2.65,1.4,6.2), Vector3(4.93,0.14,5.25),"RuisseauSud")
	walkable_route([Vector2(-3.9,8.2),Vector2(-3.8,6.4),Vector2(-2.7,4.7),Vector2(-2.35,2.1),Vector2(-2.65,0.8),Vector2(-1.35,0.85),Vector2(1.0,1.3),Vector2(3.76,CROSS_Z)],1.27)
	walkable_route([Vector2(-2.8,0.7),Vector2(-4.6,0.8),Vector2(-6.3,1.45),Vector2(-8.0,0.0)],0.89)
	walkable_route([Vector2(-2.55,0.8),Vector2(-2.25,-0.85),Vector2(-2.12,-2.36)],0.79)
	walkable_route([Vector2(6.10,CROSS_Z),Vector2(7.55,1.05),Vector2(9.55,2.15),Vector2(11.6,3.8)],1.12)
	walkable_route([Vector2(7.5,1.05),Vector2(8.7,0.05),Vector2(8.65,-1.58)],0.8)
	plaza()
	house(Vector3(-7.55,0,-1.9), Vector2(3.00,2.35),"c87057","e8c1a0","6b5149","Terre cuite")
	house(Vector3(-1.96,0,-4.15), Vector2(2.85,2.30),"679480","f3d9ae","72604d","Feuille de thé")
	house(Vector3(8.55,0,-3.12), Vector2(2.73,2.0),"6f81ab","edd4bb","655a60","Myrtille")
	build_bridge()
	fence(-10.2,-6.1,3.3,0)
	fence(-9.45,-6.15,6.15,0)
	fence(7.85,10.55,4.36,0)
	fence(7.38,10.42,-6.06,0)
	for p in [Vector2(-9.8,-5.4),Vector2(-7.1,-5.8),Vector2(-5.1,-6.4),Vector2(-0.2,-6.6),Vector2(1.95,-5.4),Vector2(9.67,-6.29),Vector2(7.76,-5.8),Vector2(-10.0,1.13),Vector2(-8.75,4.7),Vector2(-6.0,5.4),Vector2(-0.5,5.1),Vector2(2.18,5.3),Vector2(7.65,6.35),Vector2(10.43,5.7),Vector2(10.3,0.1),Vector2(1.05,-2.92),Vector2(-5.25,-2.65)]:
		willow(Vector3(p.x,0,p.y),rng.randf_range(0.68,1.22))
	for i in range(43):
		var z:=rng.randf_range(-8.15,8.15)
		if absf(z-CROSS_Z)<1.17:
			continue
		var edge := WATER_MIN if i%2==0 else WATER_MAX
		var direct := -1.0 if i%2==0 else 1.0
		var x := edge + direct * rng.randf_range(0.05,0.34)
		rock(self,Vector3(x,0.005,z),Vector3(rng.randf_range(0.13,0.30),rng.randf_range(0.08,0.21),rng.randf_range(0.17,0.4)),"8b8973",3)
		if i%2==0:
			reeds(Vector3(x,0,z))
	for i in range(155):
		var x:=rng.randf_range(-11.1,11.1)
		var z:=rng.randf_range(-8.05,8.05)
		if (x>2.95 and x<6.95) or Vector2(x+2.55,z-0.8).length()<2.45 or (z>1.0 and absf(x+3.1)<1.5) or absf(z-1.08)<0.74:
			continue
		if i%4==0:
			bloom(Vector3(x,0,z))
		else:
			disk(self,Vector3(x,0.01,z),rng.randf_range(0.055,0.115),0.015,["a2ad72","c2c391","b0b47d"][i%3],6)
	kiosk()
	plaque()

func plaza() -> void:
	var center:=Vector3(-2.7,0.046,0.86)
	disk(self,center,2.26,0.065,"b89c7c",48)
	disk(self,center+Vector3(0,0.035,0),2.16,0.045,"e2c6a9",48)
	var stones := ["c2aa91","dcc0a4","eed5b8","cfb69a","dfc7ab"]
	for row in range(-5,6):
		for column in range(-5,6):
			var x:=column*0.39+0.20*float(row%2)
			var z:=row*0.37
			if Vector2(x,z).length() > 1.97:
				continue
			var tile:=slab(self,center+Vector3(x,0.065,z),Vector3(0.34,0.024,0.31),stones[rng.randi_range(0,4)])
			tile.rotation.y = rng.randf_range(-0.12,0.12)
	var well := group(self,Vector3(-2.96,0.11,0.24))
	disk(well,Vector3(0,0.04,0),0.66,0.08,"b89c7f",16)
	disk(well,Vector3(0,0.23,0),0.51,0.37,"a5a08b",16)
	disk(well,Vector3(0,0.425,0),0.55,0.095,"c1b6a0",16)
	disk(well,Vector3(0,0.481,0),0.382,0.02,"496865",16)
	for i in range(12):
		var a := TAU*float(i)/12.0
		var n:=slab(well,Vector3(cos(a)*0.513,0.43,sin(a)*0.513),Vector3(0.17,0.13,0.19),["cdc6ae","b8b097","a8a38e"][i%3])
		n.rotation.y=-a
	for x in [-0.52,0.52]:
		slab(well,Vector3(x,0.89,0),Vector3(0.12,1.32,0.12),"7f5e49")
		slab(well,Vector3(x,0.86,0.09),Vector3(0.08,0.95,0.018),"a77952")
		beam(well,Vector3(x,1.02,0),Vector3(x,1.42,0.49),0.064,"9b704d")
	var bar:=disk(well,Vector3(0,1.02,0),0.061,1.17,"7b5d46",12)
	bar.rotation.z=PI/2
	beam(well,Vector3(0.12,1.013,0),Vector3(0.12,0.58,0),0.027,"b38c65")
	disk(well,Vector3(0.12,0.58,0),0.112,0.18,"965c48",12,0.09)
	roof_shell(well,0.77,0.57,1.49,0.42,"9c704d","c49863")
	collider(Vector3(1.04,1.5,1.02),Vector3(-2.96,0.73,0.24),"Puits")
	bench(Vector3(-4.45,0.115,1.17),0.53)
	bench(Vector3(-1.12,0.115,0.10),-1.2)

func bench(p: Vector3, angle: float) -> void:
	var n:=group(self,p)
	n.rotation.y=angle
	for x in [-0.38,0.38]:
		slab(n,Vector3(x,0.13,0),Vector3(0.13,0.27,0.36),"715749")
		slab(n,Vector3(x,0.36,-0.16),Vector3(0.066,0.51,0.066),"715749")
	for z in [-0.101,0.02,0.14]:
		slab(n,Vector3(0,0.282,z),Vector3(0.98,0.072,0.095),"ae8156")
	slab(n,Vector3(0,0.57,-0.17),Vector3(0.96,0.1,0.062),"bc936b")

func gable(parent: Node3D,xw: float, low: float, rise: float, zpos: float, h: String) -> void:
	var triangle := SurfaceTool.new()
	triangle.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a:=Vector3(-xw,low,zpos)
	var b:=Vector3(0,low+rise,zpos)
	var c:=Vector3(xw,low,zpos)
	for p in ([a,b,c] if zpos>0.0 else [c,b,a]):
		triangle.add_vertex(p)
	triangle.generate_normals()
	mesh(parent,triangle.commit(),Vector3.ZERO,mat(h))

func roof_shell(n: Node3D, w: float, d: float, low: float, rise: float, h: String, shade: String) -> void:
	var angle := atan2(rise,w)
	var slope := sqrt(w*w+rise*rise)
	var clay := Color(h)
	for s in [-1,1]:
		var chunk := group(n,Vector3(s*w*0.5,low+rise*0.5,0))
		chunk.rotation.z=-s*angle
		slab(chunk,Vector3.ZERO,Vector3(slope+0.12,0.155,d*2.0),h)
		for j in range(5):
			var xx := (float(j)/4.0-0.5)*(slope-0.105)
			var glimmer := (clay.lightened(0.08+float(j%2)*0.06)).to_html(false)
			slab(chunk,Vector3(xx,0.086,0),Vector3(0.029,0.018,d*2.025),glimmer)
			if d<0.7:
				continue
			for i in range(8):
				var z := (float(i)/8.0-0.5)*(d*2.0-0.08)+float(j%2)*0.10
				slab(chunk,Vector3(xx,0.095,z),Vector3(slope/5.5,0.019,0.018),shade)
		for z in [-d,d]:
			slab(chunk,Vector3(0,0.007,z),Vector3(slope+0.18,0.185,0.055),shade)
	slab(n,Vector3(0,low+rise+0.065,0),Vector3(0.17,0.13,d*2.0+0.09),clay.lightened(0.14).to_html(false))

func house(p: Vector3, dim: Vector2, roof: String, wall: String, trim: String, nam: String) -> void:
	var n:=group(self,p)
	n.name=nam.validate_node_name()
	var w:=dim.x
	var d:=dim.y
	var e:=1.52
	slab(n,Vector3(0,0.075,0),Vector3(w+0.11,0.15,d+0.12),"af9a83")
	slab(n,Vector3(0,e*0.5+0.10,0),Vector3(w,e,d),wall)
	var rise:=0.88
	gable(n,w*0.5,e+0.06,rise,d*0.5,wall)
	gable(n,w*0.5,e+0.06,rise,-d*0.5,wall)
	slab(n,Vector3(0,1.48,0),Vector3(w+0.035,0.11,d+0.04),trim)
	slab(n,Vector3(0,0.17,0),Vector3(w+0.028,0.10,d+0.06),trim)
	for sx in [-1,1]:
		for sz in [-1,1]:
			slab(n,Vector3(sx*(w/2.0-0.039),0.81,sz*(d/2.0-0.026)),Vector3(0.095,1.37,0.10),trim)
		var front:=Vector3(sx*(w/2.0-0.66),0.94,d*0.5+0.036)
		window_front(n,front,trim)
	window_front(n,Vector3(0,e+0.24,d*0.5+0.036),trim,0.52)
	for sid in [-1,1]:
		var piece:=group(n,Vector3(sid*(w/2.0+0.035),0.93,0.20))
		piece.rotation.y=sid*PI/2.0
		window_front(piece,Vector3.ZERO,trim,1.13)
	roof_shell(n,w*0.5+0.24,d*0.5+0.23,e+0.03,rise,roof,Color(roof).darkened(0.16).to_html(false))
	slab(n,Vector3(-0.53,2.18,-0.45),Vector3(0.34,0.82,0.35),"a47963")
	slab(n,Vector3(-0.53,2.59,-0.45),Vector3(0.44,0.12,0.44),"d2ab89")
	slab(n,Vector3(-0.53,2.657,-0.45),Vector3(0.23,0.022,0.24),"695c53")
	slab(n,Vector3(0,0.53,d/2.0+0.045),Vector3(0.64,1.01,0.095),trim)
	slab(n,Vector3(0,0.53,d/2.0+0.102),Vector3(0.51,0.94,0.044),"946f57")
	for x in [-0.13,0.0,0.13]:
		slab(n,Vector3(x,0.52,d/2+0.13),Vector3(0.017,0.87,0.013),"bd906a")
	rock(n,Vector3(0.16,0.52,d/2.0+0.154),Vector3(0.078,0.076,0.070),"e4c185")
	slab(n,Vector3(0,0.054,d/2+0.26),Vector3(0.84,0.11,0.34),"bca287")
	slab(n,Vector3(0,0.088,d/2+0.18),Vector3(0.75,0.145,0.25),"d2b89b")
	for x in [-0.84,0.84]:
		slab(n,Vector3(x,0.53,d/2.0+0.13),Vector3(0.48,0.13,0.205),"a47857")
		for c in range(5):
			bloom(p+Vector3(x+float(c-2)*0.073,0.59,d/2.0+0.13),0.73)
	var panel:=slab(n,Vector3(0,1.11,d/2.0+0.079),Vector3(0.74,0.125,0.035),"cfad7f")
	panel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	word(n,nam,Vector3(0,1.094,d*0.5+0.104),0.0025)
	collider(Vector3(w,1.75,d),p+Vector3(0,0.81,0),nam)

func window_front(n: Node3D,p: Vector3,trim: String, factor: float = 1.0) -> void:
	var w:=group(n,p)
	w.scale=Vector3.ONE*factor
	slab(w,Vector3.ZERO,Vector3(0.55,0.49,0.07),trim)
	var pane := BoxMesh.new()
	pane.size = Vector3(0.46,0.39,0.022)
	var glass := mesh(w,pane,Vector3(0,0,0.051),lit_glass(Color("#ffbb68"),0.93))
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	warm_halo(w,Vector3(0,0,0.085),0.97,0.23,Color("#ffb169"))
	slab(w,Vector3(-0.093,0.051,0.067),Vector3(0.145,0.131,0.011),"f8c88f")
	slab(w,Vector3(0.088,-0.074,0.068),Vector3(0.124,0.102,0.009),"e9a365")
	slab(w,Vector3(0.0,0,0.080),Vector3(0.038,0.40,0.015),"b87f65")
	slab(w,Vector3(0.0,0,0.081),Vector3(0.47,0.038,0.015),"b87f65")
	slab(w,Vector3(0.0,-0.254,0.067),Vector3(0.64,0.078,0.17),"9f7550")


func fence(x0: float, x1: float, z: float, style: int = 0) -> void:
	var mid := (x0+x1)*0.5
	var ln := x1-x0
	var h := 0.53 if style==0 else 0.4
	for yy in [h*0.46,h*0.80]:
		slab(self,Vector3(mid,yy,z),Vector3(ln,0.10,0.075),"ad8459")
	var count:=ceili(ln/0.55)+1
	for i in range(count):
		var x := lerpf(x0,x1,float(i)/float(count-1))
		slab(self,Vector3(x,h*0.51,z),Vector3(0.083,h,0.105),"8a6547")
		var hat := disk(self,Vector3(x,h+0.009,z),0.015,0.06,"b08a5d",4,0.07)
		hat.rotation.y=PI/4
	collider(Vector3(ln+0.08,h+0.54,0.15),Vector3(mid,h*0.5,z),"Barrière")

func build_bridge() -> void:
	var x0:=WATER_MIN-0.32
	var x1:=WATER_MAX+0.32
	var center:=(x0+x1)*0.5
	for i in range(24):
		var f:=float(i)/23.0
		var x:=lerpf(x0,x1,f)
		var y:=0.062+sin(f*PI)*0.067
		slab(self,Vector3(x,y,CROSS_Z),Vector3((x1-x0)/24.0+0.018,0.10,1.67),["aa784f","b98c5d","d3a372","c39568"][i%4])
		for z in [-0.62,0.62]:
			rock(self,Vector3(x,y+0.056,CROSS_Z+z),Vector3(0.045,0.023,0.045),"735c4d",3)
	for z in [CROSS_Z-0.84,CROSS_Z+0.84]:
		for side in [0.0,0.25,0.50,0.75,1.0]:
			slab(self,Vector3(lerpf(x0,x1,side),0.44,z),Vector3(0.14,0.74,0.14),"8c684e")
		for i in range(4):
			var a:=float(i)/4.0
			var b:=float(i+1)/4.0
			beam(self,Vector3(lerpf(x0,x1,a),0.76+sin(PI*a)*0.075,z),Vector3(lerpf(x0,x1,b),0.76+sin(PI*b)*0.075,z),0.09,"bd9364")
			beam(self,Vector3(lerpf(x0,x1,a),0.31+sin(PI*a)*0.075,z),Vector3(lerpf(x0,x1,b),0.31+sin(PI*b)*0.075,z),0.07,"9d7657")
		collider(Vector3(x1-x0+0.17,0.99,0.13),Vector3(center,0.60,z),"GardeCorps")
	for x in [x0+0.25,x1-0.25]:
		for z in [CROSS_Z-0.71,CROSS_Z+0.71]:
			slab(self,Vector3(x,-0.13,z),Vector3(0.22,0.68,0.24),"755a48")

func reeds(p: Vector3) -> void:
	for i in range(4):
		var a:=p+Vector3(rng.randf_range(-0.15,0.15),0,rng.randf_range(-0.11,0.11))
		var b:=a+Vector3(rng.randf_range(-0.13,0.13),rng.randf_range(0.22,0.62),rng.randf_range(-0.13,0.13))
		beam(self,a,b,0.023,["66845a","859865","a5a16b"][i%3])
		if i==1:
			rock(self,b,Vector3(0.057,0.147,0.056),"9d7450",3)

func bloom(p: Vector3, factor: float = 1.0) -> void:
	var color_list := ["e8ad92","fadcab","e5c4ba","fff0c4","deb0ab"]
	var h:=rng.randf_range(0.10,0.23)*factor
	beam(self,p,p+Vector3(0,h,0),0.019*factor,"678057")
	var bell: String = color_list[rng.randi_range(0,color_list.size()-1)]
	for i in range(3):
		var angle := TAU*float(i)/3.0
		rock(self,p+Vector3(cos(angle)*0.052,h,sin(angle)*0.052)*Vector3(factor,1,factor),Vector3(0.083,0.044,0.078)*factor,bell,3)
	rock(self,p+Vector3(0,h+0.009,0),Vector3(0.07,0.039,0.070)*factor,"d9ab57",3)

func willow(p: Vector3, factor: float) -> void:
	var n:=group(self,p)
	n.scale=Vector3.ONE*factor
	var wood:="7e624e"
	beam(n,Vector3(0,-0.015,0),Vector3(0.15,1.74,0.03),0.245,wood)
	beam(n,Vector3(0.04,0.61,0.025),Vector3(-0.44,1.57,-0.18),0.117,wood)
	beam(n,Vector3(0.08,0.98,0.02),Vector3(0.68,1.46,0.31),0.107,wood)
	for a in [0.27,1.9,3.8,5.15]:
		beam(n,Vector3(0,0.13,0),Vector3(cos(a)*0.48,0.02,sin(a)*0.39),0.076,"8c7053")
	var crown := group(n,Vector3(0,1.40,0))
	trees.append(crown)
	var greens := ["748f69","aabc83","92a977","829a70","bbc48f","9eb47e"]
	for i in range(15):
		var a:=TAU*float(i)/15.0
		var r:=rng.randf_range(0.32,0.89)
		var y:=rng.randf_range(-0.05,0.65)
		var p2:=Vector3(cos(a)*r,y,sin(a)*r*0.80)
		var o:=rock(crown,p2,Vector3(rng.randf_range(0.66,1.08),rng.randf_range(0.57,0.94),rng.randf_range(0.67,1.04)),greens[i%6],5)
		o.rotation.y=a
		if i%2==0:
			var leaf := rock(crown,p2+Vector3(cos(a)*0.13,-0.27,sin(a)*0.13),Vector3(0.36,0.68+0.18*sin(a),0.36),greens[(i+2)%6],4)
			leaf.rotation.z = cos(a)*0.26
	rock(crown,Vector3(0,0.51,0),Vector3(1.34,1.04,1.13),"aebb88",6)
	collider(Vector3(0.37,1.22,0.36)*factor,p+Vector3(0,0.47,0),"Tronc")

func kiosk() -> void:
	var r:=group(self,Vector3(-5.4,0,6.91))
	r.rotation.y=0.36
	slab(r,Vector3(-0.58,0.60,0),Vector3(0.12,1.22,0.13),"8f6e54")
	slab(r,Vector3(0.58,0.60,0),Vector3(0.12,1.22,0.13),"8f6e54")
	var post:=slab(r,Vector3(0,1.01,0),Vector3(1.38,0.41,0.11),"cfad7e")
	post.rotation.z=0.028
	word(r,"LES SAULES",Vector3(0,0.994,0.067),0.0040)
	for x in [-0.75,0.76]:
		rock(r,Vector3(x,0.14,0),Vector3(0.46,0.28,0.33),"8f8c79")
	for i in range(7):
		bloom(Vector3(-5.7+float(i)*0.10,0,7.15),1.16)

func plaque() -> void:
	var tag := word(self,"N° 04   /   COLLECTION DES SAULES",Vector3(-2.6,-1.17,8.856),0.0046)
	tag.rotation_degrees.x=-4
	for x in [-7.3,2.1]:
		var pin := rock(self,Vector3(x,-1.13,8.866),Vector3(0.08,0.08,0.06),"efc894",5)
		pin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func make_avatar() -> void:
	body.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
	body.floor_snap_length=0
	add_child(body)
	body.position=SPAWN
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius=0.237
	shape.height=0.90
	cs.shape=shape
	body.add_child(cs)
	cs.position.y=0.43
	body.add_child(character)
	character.add_child(body_mesh)
	var dark := "5b5658"
	var fabric := "b55747"
	var leather := "936b55"
	var skin := "e2ad87"
	rock(body_mesh,Vector3(0,0.61,0),Vector3(0.47,0.54,0.30),fabric,8)
	rock(body_mesh,Vector3(0,0.943,-0.025),Vector3(0.39,0.391,0.38),skin,8)
	rock(body_mesh,Vector3(0,1.050,0.025),Vector3(0.448,0.275,0.402),"736255",8)
	var brim := rock(body_mesh,Vector3(0,1.027,-0.065),Vector3(0.54,0.070,0.50),"cfab6e",8)
	brim.rotation.x=0.15
	rock(body_mesh,Vector3(0,1.099,0.01),Vector3(0.414,0.19,0.371),"d8b178",7)
	for x in [-0.08,0.08]:
		rock(body_mesh,Vector3(x,0.955,-0.202),Vector3(0.036,0.052,0.032),dark,5)
		rock(body_mesh,Vector3(x*1.72,0.913,-0.153),Vector3(0.073,0.056,0.027),"d9957b",5)
	rock(body_mesh,Vector3(0,0.887,-0.204),Vector3(0.06,0.023,0.019),"925e59",5)
	rock(body_mesh,Vector3(0,0.795,-0.013),Vector3(0.44,0.092,0.333),"edcb92",8)
	var tail:=slab(body_mesh,Vector3(.126,0.683,0.176),Vector3(0.117,0.27,0.039),"e0b576")
	tail.rotation.z=0.19
	rock(body_mesh,Vector3(0.02,0.572,0.206),Vector3(0.31,0.35,0.273),leather,7)
	rock(body_mesh,Vector3(0.02,0.657,0.260),Vector3(0.30,0.143,0.20),"b88b68",6)
	rock(body_mesh,Vector3(0.02,0.622,0.358),Vector3(0.043,0.044,0.031),"edbd73",5)
	for dir in [-1,1]:
		var leg:=left_leg if dir==-1 else right_leg
		character.add_child(leg)
		leg.position=Vector3(dir*0.108,0.418,0)
		rock(leg,Vector3(0,-0.142,0),Vector3(0.143,0.346,0.155),"6b7a70",6)
		rock(leg,Vector3(0,-0.335,-0.047),Vector3(0.183,0.144,0.268),dark,7)
		var arm:=left_arm if dir==-1 else right_arm
		body_mesh.add_child(arm)
		arm.position=Vector3(dir*0.195,0.731,0.001)
		arm.rotation.z=dir*0.18
		rock(arm,Vector3(dir*0.026,-0.111,0),Vector3(0.159,0.285,0.156),"c57558",5)
		rock(arm,Vector3(dir*0.052,-0.256,0),Vector3(0.123,0.141,0.127),skin,5)
	var shadow_shader := StandardMaterial3D.new()
	shadow_shader.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_shader.albedo_color=Color(0.27,0.23,0.18,0.17)
	shadow_shader.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var shadow := CylinderMesh.new()
	shadow.top_radius=0.31
	shadow.bottom_radius=0.31
	shadow.height=0.016
	var soft := mesh(body,shadow,Vector3(0,0.015,0),shadow_shader)
	soft.scale.z=0.72
	soft.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func make_ui() -> void:
	add_child(hud)
	var top := VBoxContainer.new()
	top.position=Vector2(35,28)
	top.add_theme_constant_override("separation",1)
	hud.add_child(top)
	var stamp:=Label.new()
	stamp.text="  LE VILLAGE DES SAULES  /  ÉDITION NOCTURNE"
	stamp.add_theme_font_size_override("font_size",13)
	stamp.add_theme_color_override("font_color",Color("#e59d7e"))
	top.add_child(stamp)
	var title:=Label.new()
	title.text="La Veillée de Papier"
	title.add_theme_font_size_override("font_size",35)
	title.add_theme_color_override("font_color",Color("#ffe3c3"))
	top.add_child(title)
	var rule := ColorRect.new()
	rule.custom_minimum_size=Vector2(120,1)
	rule.color=Color("#c98563")
	rule.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	top.add_child(rule)
	var bottom := PanelContainer.new()
	hud.add_child(bottom)
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bottom.offset_left = 34
	bottom.offset_bottom = -27
	bottom.offset_top = -76
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#242339ed")
	style.border_color=Color("#866484")
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left=15
	style.content_margin_right=15
	style.content_margin_top=8
	style.content_margin_bottom=8
	bottom.add_theme_stylebox_override("panel",style)
	var help:=Label.new()
	help.text="ZQSD / WASD / flèches   Marcher     ·     E / R   Pivoter     ·     Molette   Zoom     ·     Tab   Masquer l'interface"
	help.add_theme_color_override("font_color",Color("#e8c7b5"))
	help.add_theme_font_size_override("font_size",16)
	bottom.add_child(help)

func setup_keys() -> void:
	var keys: Dictionary={
		&"west":[KEY_Q,KEY_A,KEY_LEFT],&"east":[KEY_D,KEY_RIGHT],
		&"north":[KEY_Z,KEY_W,KEY_UP],&"south":[KEY_S,KEY_DOWN],
		&"orbit_l":[KEY_E],&"orbit_r":[KEY_R]}
	for a in keys:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		for k in keys[a]:
			var e:=InputEventKey.new()
			e.keycode=k
			InputMap.action_add_event(a,e)

func move_step() -> void:
	var d:=Input.get_vector(&"west",&"east",&"north",&"south")
	var move := Vector3(d.x,0,d.y).rotated(Vector3.UP,camera_yaw)
	body.velocity=move*SPEED
	var start:=body.position
	body.move_and_slide()
	travel=start.distance_to(body.position)>0.001
	if move.length_squared()>0.0:
		var goal := atan2(-move.x,-move.z)
		character.rotation.y = lerp_angle(character.rotation.y,goal,0.23)
	var on_deck := body.position.x>WATER_MIN-0.34 and body.position.x<WATER_MAX+0.34 and absf(body.position.z-CROSS_Z)<0.89
	character.position.y=lerpf(character.position.y,0.17 if on_deck else 0.0,0.18)

func _physics_process(_dt: float) -> void:
	if not mode_test:
		move_step()

func aim_camera(delta: float) -> void:
	camera_yaw=lerp_angle(camera_yaw,yaw_goal,minf(delta*5.2,1.0))
	camera_size=lerpf(camera_size,zoom_goal,minf(delta*5.6,1.0))
	camera.size=camera_size
	var p:=body.position
	var anchor := Vector3(p.x*0.25,0.24,(p.z-1.6)*0.21)
	camera_focus = camera_focus.lerp(anchor,minf(delta*3.2,1.0))
	var eye := Vector3(0,16.0,20.0).rotated(Vector3.UP,camera_yaw)
	camera.position=camera_focus+eye
	camera.look_at(camera_focus)

func _process(delta: float) -> void:
	t+=delta
	veillee_tick()
	for i in range(trees.size()):
		trees[i].rotation.z=sin(t*1.3+float(i)*1.24)*0.026
		trees[i].rotation.x=cos(t*0.85+float(i))*0.021
	if travel:
		gait+=delta*11.7
	var wave := sin(gait)*0.68 if travel else 0.0
	left_leg.rotation.x=lerpf(left_leg.rotation.x,wave,minf(delta*20.0,1.0))
	right_leg.rotation.x=-left_leg.rotation.x
	left_arm.rotation.x=-left_leg.rotation.x*0.68
	right_arm.rotation.x=left_leg.rotation.x*0.68
	var bob := absf(cos(gait))*0.053 if travel else sin(t*2.7)*0.018
	body_mesh.position.y=lerpf(body_mesh.position.y,bob,minf(delta*21.0,1.0))
	if not mode_test:
		aim_camera(delta)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"orbit_l"):
		yaw_goal-=PI/4.0
	if event.is_action_pressed(&"orbit_r"):
		yaw_goal+=PI/4.0
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
		if event.keycode == KEY_TAB:
			hud.visible=not hud.visible
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:
			zoom_goal=maxf(8.7,zoom_goal-1.15)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			zoom_goal=minf(22.0,zoom_goal+1.15)

func check(label: String, result: bool) -> void:
	var line := ("OK " if result else "ECHEC ") + label
	log_lines.append(line)
	print("SAULES_PAPIER ",line)

func key_event(k: Key,on: bool) -> void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=on
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func simulate(k: Key,n: int) -> void:
	key_event(k,true)
	for j in range(n):
		await get_tree().physics_frame
		move_step()
	key_event(k,false)

func place(p: Vector3) -> void:
	body.position=p
	body.velocity=Vector3.ZERO
	character.position.y = 0
	await get_tree().physics_frame
	await get_tree().physics_frame

func recipe() -> void:
	var y := 0.02
	await get_tree().physics_frame
	check("démarrage à l’entrée",body.position.distance_to(SPAWN)<0.04)
	camera_yaw=0
	await simulate(KEY_Z,8)
	check("ZQSD : la touche Z avance",body.position.z < SPAWN.z - 0.42)
	await place(SPAWN)
	await simulate(KEY_W,8)
	check("WASD : la touche W avance",body.position.z < SPAWN.z - 0.42)
	await place(SPAWN)
	await simulate(KEY_LEFT,8)
	check("la flèche gauche déplace",body.position.x < SPAWN.x - 0.42)
	await place(Vector3(-7.55,y,0.7))
	await simulate(KEY_UP,50)
	check("façade maison : arrêt en z="+str(snappedf(body.position.z,0.01)),body.position.z > -0.62 and body.position.z < -0.25 and body.get_slide_collision_count()>0)
	await place(Vector3(2.7,y,-1.45))
	await simulate(KEY_RIGHT,42)
	check("ruisseau hors pont : arrêt en x="+str(snappedf(body.position.x,0.01)),body.position.x < 3.46 and body.position.x > 3.12)
	await place(Vector3(2.7,y,CROSS_Z))
	await simulate(KEY_RIGHT,71)
	check("pont traversé : arrivée en x="+str(snappedf(body.position.x,0.01)),body.position.x >6.48 and absf(body.position.z-CROSS_Z)<0.05)
	check("affichage orthographique",camera.projection==Camera3D.PROJECTION_ORTHOGONAL)
	check("huit lanternes éclairent le parcours",lantern_lights.size()==8 and lantern_lights[0].omni_range>3.0)
	check("lucioles animées",fireflies.size()==34 and fireflies[0].position.distance_to(firefly_home[0])>0.01)
	var before := yaw_goal
	key_event(KEY_R,true)
	key_event(KEY_R,false)
	check("R pivote la caméra",absf(yaw_goal-before)>0.70)
	await place(Vector3(-0.24,y,2.39))
	yaw_goal=-0.34
	zoom_goal=18.45
	aim_camera(1)
	character.rotation.y=0.61
	travel=false
	hud.hide()
	if DisplayServer.get_name() != "headless":
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img:=get_viewport().get_texture().get_image()
		check("capture du vrai rendu 1280 × 720, "+RenderingServer.get_current_rendering_method(),not img.is_empty() and img.get_size()==Vector2i(1280,720) and img.save_png(OS.get_environment("SAULES_CAPTURE"))==OK)
	var out:=OS.get_environment("SAULES_LOG")
	if not out.is_empty():
		var f:=FileAccess.open(out,FileAccess.WRITE)
		if f:
			f.store_string("Godot "+Engine.get_version_info().string+"\n"+"\n".join(log_lines)+"\n")
	get_tree().quit(1 if log_lines.any(func(s:String)->bool:return s.begins_with("ECHEC")) else 0)

func word(parent: Node3D,value: String,p: Vector3,pixel: float) -> MeshInstance3D:
	var letters := TextMesh.new()
	letters.font = ThemeDB.get_fallback_font()
	letters.text = value
	letters.font_size = 38
	letters.pixel_size = pixel
	letters.depth = 0.006
	var m:=mesh(parent,letters,p,mat("543e37"))
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

func night_backdrop() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(180,180)
	var backing := ShaderMaterial.new()
	backing.shader = preload("res://fond_nuit.gdshader")
	mesh(self,plane,Vector3(0,-1.45,-0.5),backing)

func lit_glass(tint: Color, strength: float) -> StandardMaterial3D:
	var glass := StandardMaterial3D.new()
	glass.albedo_color = tint
	glass.emission_enabled = true
	glass.emission = tint
	glass.emission_energy_multiplier = strength
	glass.roughness = 0.65
	return glass

func warm_halo(parent: Node3D, p: Vector3, size: float, strength: float, tint: Color, flat: bool = false) -> MeshInstance3D:
	var plane := QuadMesh.new()
	plane.size = Vector2.ONE * size
	var halo := ShaderMaterial.new()
	halo.shader = preload("res://halo_nuit.gdshader")
	halo.set_shader_parameter("tint",tint)
	halo.set_shader_parameter("strength",strength)
	halo.set_shader_parameter("face_camera",not flat)
	var n := mesh(parent,plane,p,halo)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if flat:
		n.rotation.x = -PI*0.5
	return n

func amber_light(parent: Node3D,p: Vector3,r: float,e: float,pulse: bool = false) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.light_color = Color("#ffc276")
	lamp.light_energy = e
	lamp.omni_range = r
	lamp.omni_attenuation = 1.19
	parent.add_child(lamp)
	lamp.position = p
	if pulse:
		lantern_lights.append(lamp)
		lantern_intensity.append(e)
	return lamp

func paper_lantern(p: Vector3,height: float) -> void:
	var post := group(self,p)
	post.name="Lanterne de papier"
	disk(post, Vector3(0,0.08,0),0.20,0.15,"68586b",8)
	slab(post,Vector3(0,height*0.49,0),Vector3(0.082,height,0.082),"533e52")
	var y := height + 0.10
	var glass := BoxMesh.new()
	glass.size = Vector3(0.202,0.255,0.202)
	var panes := mesh(post,glass,Vector3(0,y,0),lit_glass(Color("#ffd694"),1.15))
	panes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in [-1,1]:
		for j in [-1,1]:
			slab(post,Vector3(i*0.106,y,j*0.106),Vector3(0.021,0.28,0.021),"5f424f")
	slab(post,Vector3(0,y-0.146,0),Vector3(0.32,0.042,0.32),"8c5650")
	var cap := CylinderMesh.new()
	cap.radial_segments=4
	cap.top_radius=0.105
	cap.bottom_radius=0.235
	cap.height=0.125
	var roof := mesh(post,cap,Vector3(0,y+0.17,0),mat("875556"))
	roof.rotation.y = PI*0.25
	warm_halo(post,Vector3(0,y,0),1.58,0.60,Color("#ffaf66"))
	warm_halo(post,Vector3(0,0.045,0),4.1,0.24,Color("#ffa55b"),true)
	amber_light(post,Vector3(0,y+0.025,0),3.12,1.55,true)

func veillee() -> void:
	for p in [Vector3(-4.37,0.02,6.11),Vector3(-1.88,0.02,3.55),
		Vector3(-4.38,0.13,0.90),Vector3(-0.74,0.12,1.90),Vector3(3.21,0.02,0.47),
		Vector3(6.51,0.02,1.93),Vector3(9.49,0.02,3.01),Vector3(-7.23,0.02,0.36)]:
		paper_lantern(p,1.04 if p.x < 3.0 else 0.87)
	# De légers bassins de lumière accompagnent les façades, sans interaction.
	for p in [Vector3(-7.55,0.90,-0.37),Vector3(-1.96,0.93,-2.61),Vector3(8.55,0.88,-1.76)]:
		amber_light(self,p,2.4,0.92)
		warm_halo(self,Vector3(p.x,0.065,p.z+0.21),3.4,0.13,Color("#ffad6e"),true)
	var flecks := RandomNumberGenerator.new()
	flecks.seed=465088
	for i in range(34):
		var anchor := Vector3(flecks.randf_range(-10.8,11.0),flecks.randf_range(0.38,1.28),flecks.randf_range(-6.9,7.4))
		if i<10:
			anchor.x=flecks.randf_range(2.40,7.36)
			anchor.z=flecks.randf_range(-3.82,5.75)
		var firefly := warm_halo(self,anchor,flecks.randf_range(0.19,0.32),0.9,Color("#ffe6a1"))
		fireflies.append(firefly)
		firefly_home.append(anchor)

func veillee_tick() -> void:
	for i in range(lantern_lights.size()):
		lantern_lights[i].light_energy = lantern_intensity[i] * (1.0+0.034*sin(t*4.4+i*1.7)+0.021*sin(t*9.5+i*3.2))
	for i in range(fireflies.size()):
		var tick := t*0.55 + i*2.318
		var point := fireflies[i]
		point.position = firefly_home[i]+Vector3(cos(tick)*0.39,sin(tick*1.4)*0.16,sin(tick)*0.29)
		var halo := point.material_override as ShaderMaterial
		halo.set_shader_parameter("strength",0.26+0.97*pow(0.5+0.5*sin(tick*2.4),2.0))
