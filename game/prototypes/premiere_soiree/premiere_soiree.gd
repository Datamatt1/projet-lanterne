extends Node3D
## Prototype isolé de la boucle, ne remplace ni F5 ni la parcelle de B1.
const State = preload("res://prototypes/premiere_soiree/foyer_state.gd")
const SITES := [
	{"id":&"wood1","kind":&"wood","p":Vector3(-4.3,0,2.4),"label":"Ramasser 2 bois","amount":2},
	{"id":&"wood2","kind":&"wood","p":Vector3(-4.45,0,0.0),"label":"Ramasser 2 bois","amount":2},
	{"id":&"wood3","kind":&"wood","p":Vector3(-4.0,0,-2.5),"label":"Ramasser 2 bois","amount":2},
	{"id":&"rock","kind":&"stone","p":Vector3(-2.2,0,-3.45),"label":"Ramasser 2 pierres","amount":2},
	{"id":&"bench","kind":&"craft","p":Vector3(-0.15,0,-0.45),"label":"Fabriquer (2 bois + 1 pierre)"},
	{"id":&"spot","kind":&"place","p":Vector3(2.0,0,0.7),"label":"Poser la lanterne"},
	{"id":&"annexe","kind":&"extend","p":Vector3(4.05,0,0.2),"label":"Agrandir (3 bois + 1 pierre)"}
]
var state := State.new()
var props: Dictionary = {}
var flags: Dictionary = {}
var checks: Array[String] = []
@onready var player: LanternePlayer = $Player
@onready var rig: LanterneOrbitCamera = $OrbitCamera
var stock: Label
var cue: Label
var message: Label

func _ready() -> void:
	stage()
	lighting()
	ui()
	for row in SITES:
		add_site(row)
	player.interact_requested.connect(interact)
	refresh()
	if "--recette-foyer" in OS.get_cmdline_user_args():
		recipe.call_deferred()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event is InputEventKey and event.keycode == KEY_ESCAPE:
		get_tree().quit()

func block(parent: Node3D,p: Vector3,s: Vector3,h: String,solid: bool=false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size=s
	var mat := StandardMaterial3D.new()
	mat.albedo_color=Color(h)
	mat.roughness=0.88
	mesh.material=mat
	var v:=MeshInstance3D.new()
	v.mesh=mesh
	parent.add_child(v)
	v.position=p
	if solid:
		var b:=StaticBody3D.new()
		v.add_child(b)
		var c:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=s
		c.shape=shape
		b.add_child(c)
	return v

func group(p: Vector3) -> Node3D:
	var n:=Node3D.new()
	add_child(n)
	n.position=p
	return n

func stage() -> void:
	block(self,Vector3(0,-0.63,0),Vector3(13.45,0.23,9.85),"#936876")
	block(self,Vector3(0,-0.41,0),Vector3(13.28,0.22,9.67),"#bd907a")
	block(self,Vector3(0,-0.15,0),Vector3(13.0,0.30,9.40),"#526c71",true)
	for s in [-1,1]:
		block(self,Vector3(s*6.49,0.12,0),Vector3(0.10,0.24,9.45),"#819089",true)
		block(self,Vector3(0,0.12,s*4.68),Vector3(13,0.24,0.10),"#819089",true)
	block(self,Vector3(0,-0.83,0),Vector3(110,0.10,110),"#34344d")
	for i in range(-4,7):
		block(self,Vector3(float(i)*0.45,0.027,1.66+cos(float(i)*0.35)*0.35),Vector3(0.41,0.053,1.1),"#b9a2a3")
	house(Vector3(1.88,0,-2.15),Vector3(2.77,1.50,1.98),"#825e79")
	for p in [Vector3(-5.4,0,-3.6),Vector3(-5.5,0,1.9),Vector3(-2.9,0,3.8),Vector3(5.52,0,-3.80)]:
		var tree:=group(p)
		block(tree,Vector3(0,0.45,0),Vector3(0.21,0.90,0.21),"#86626c")
		for i in range(3):
			block(tree,Vector3(sin(i*2.7)*0.33,1.08+i*0.19,cos(i*2.7)*0.24),Vector3(1.05-i*0.13,0.46,0.86-i*0.14),"#638784").rotation.y=i*0.83

func house(p: Vector3,s: Vector3,roof: String) -> void:
	var n:=group(p)
	block(n,Vector3(0,s.y/2,0),s,"#c4a49a",true)
	for side in [-1,1]:
		block(n,Vector3(side*s.x*0.25,s.y+0.29,0),Vector3(s.x*0.61,0.13,s.z+0.34),roof).rotation.z=-side*0.42
	block(n,Vector3(0,s.y*0.31,s.z*0.51),Vector3(0.42,s.y*0.62,0.09),"#876377")
	var glow:=block(n,Vector3(-s.x*0.26,s.y*0.63,s.z*0.515),Vector3(0.34,0.27,0.07),"#ffd69e")
	var m:=glow.mesh.material as StandardMaterial3D
	m.emission_enabled=true
	m.emission=Color("#ffbc78")

func lamp(pos: Vector3) -> void:
	var n:=group(pos)
	block(n,Vector3(0,0.38,0),Vector3(0.075,0.76,0.075),"#86556c")
	var pane:=block(n,Vector3(0,0.85,0),Vector3(0.20,0.23,0.20),"#ffd38e")
	var m:=pane.mesh.material as StandardMaterial3D
	m.emission_enabled=true
	m.emission=Color("#ffd38e")
	m.emission_energy_multiplier=1.3
	block(n,Vector3(0,1.0,0),Vector3(0.34,0.06,0.34),"#ac7778")
	var o:=OmniLight3D.new()
	n.add_child(o)
	o.position=Vector3.UP*0.87
	o.light_color=Color("#ffbe75")
	o.light_energy=2.2
	o.omni_range=3.5

func add_site(row: Dictionary) -> void:
	var n:=group(row.p)
	props[row.id]=n
	match row.kind:
		&"wood":
			for j in range(3):
				block(n,Vector3((j-1)*0.14,0.12,0),Vector3(0.11,0.17,0.59),"#bf987f").rotation.y=0.25+j*0.19
		&"stone":
			for j in range(3):
				block(n,Vector3((j-1)*0.15,0.11,0),Vector3(0.23,0.16,0.23),"#adb3c7").rotation.y=0.33+j*0.49
		&"craft":
			for sx in [-1,1]:
				block(n,Vector3(sx*0.38,0.29,0),Vector3(0.115,0.57,0.36),"#9c746c")
			block(n,Vector3(0,0.6,0),Vector3(1.05,0.13,0.53),"#c29579")
			block(n,Vector3(0.22,0.69,0),Vector3(0.24,0.065,0.30),"#bec0d1")
		&"place":
			block(n,Vector3(0,0.024,0),Vector3(0.59,0.045,0.59),"#e4b889")
		&"extend":
			for j in [-1,1]:
				block(n,Vector3(j*0.3,0.20,0),Vector3(0.08,0.44,0.08),"#dab08c")
			block(n,Vector3(0,0.36,0),Vector3(0.68,0.10,0.10),"#e1b58b")
	var nameplate:=Label3D.new()
	nameplate.text=({"wood":"Bois","stone":"Pierre","craft":"Établi","place":"Lanterne","extend":"Appentis"}).get(String(row.kind),"")
	nameplate.font_size=24
	nameplate.pixel_size=0.0085
	nameplate.outline_size=5
	nameplate.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	n.add_child(nameplate)
	nameplate.position=Vector3(0,0.65 if row.kind!=&"craft" else 0.98,0)

func lighting() -> void:
	var world := WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#1c1c31")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#b1acd4")
	env.ambient_light_energy=0.48
	world.environment=env
	add_child(world)
	var moon:=DirectionalLight3D.new()
	add_child(moon)
	moon.rotation_degrees=Vector3(-56,-39,0)
	moon.light_color=Color("#bcc9fd")
	moon.light_energy=0.55
	moon.shadow_enabled=true
	lamp(Vector3(-0.6,0,3.35))

func label(n: Control,s: String,i: int,c: String) -> Label:
	var l:=Label.new()
	l.text=s
	l.add_theme_font_size_override("font_size",i)
	l.add_theme_color_override("font_color",Color(c))
	l.add_theme_color_override("font_shadow_color",Color("#161529"))
	l.add_theme_constant_override("shadow_offset_x",1)
	l.add_theme_constant_override("shadow_offset_y",2)
	n.add_child(l)
	return l

func ui() -> void:
	var h:=VBoxContainer.new()
	h.position=Vector2(28,21)
	$Interface.add_child(h)
	label(h,"PROJET LANTERNE / PROTOTYPE LOCAL",14,"#d4a19a")
	label(h,"Première soirée",30,"#ffe4cd")
	stock=label(h,"",17,"#e8d4af")
	cue=label(h,"",16,"#ffe3bd")
	message=label(h,"Approche-toi d’un élément et appuie sur F.",15,"#d2cadf")

func refresh() -> void:
	stock.text="Bois %d  ·  Pierre %d  ·  Lanternes %d  ·  Maison %s" % [state.wood,state.stone,state.lanterns,"agrandie" if state.extended else "de départ"]

func nearest() -> Dictionary:
	var best:=1.48
	var select: Dictionary={}
	for row in SITES:
		if state.harvested.has(row.id):
			continue
		var distance:=Vector2(player.position.x-row.p.x,player.position.z-row.p.z).length()
		if distance<best:
			best=distance
			select=row
	return select

func _process(_dt: float) -> void:
	if !is_instance_valid(cue):
		return
	var row:=nearest()
	cue.text=("F · "+row.label) if not row.is_empty() else "ZQSD / WASD / flèches · E/R pivot · molette zoom"

func interact(_actor: LanternePlayer) -> void:
	var row:=nearest()
	if row.is_empty():
		message.text="Rien à utiliser ici."
		return
	match row.kind:
		&"wood",&"stone":
			if state.harvest(row.id,row.kind,row.amount):
				props[row.id].hide()
				message.text="Ressource ajoutée."
		&"craft":
			message.text="Lanterne fabriquée." if state.craft() else "Il faut 2 bois et 1 pierre, et aucune lanterne déjà fabriquée."
		&"place":
			if state.place_lantern():
				lamp(row.p)
				flags[&"light"]=true
				message.text="Ton entrée est éclairée."
			else:
				message.text="Ta lanterne est déjà allumée." if state.lantern_placed else "Fabrique d’abord une lanterne."
		&"extend":
			if state.extend_house():
				house(Vector3(4.0,0,-2.38),Vector3(1.42,1.07,1.46),"#9f777d")
				flags[&"annexe"]=true
				props[row.id].hide()
				message.text="Ton appentis est construit."
			else:
				message.text="Ton appentis est déjà construit." if state.extended else "Pose la lanterne, puis apporte 3 bois et 1 pierre."
	refresh()

func press_f(down: bool) -> void:
	var e:=InputEventKey.new()
	e.keycode=KEY_F
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func act(index: int) -> void:
	player.position=SITES[index].p+Vector3(0,0.025,0.48)
	player.velocity=Vector3.ZERO
	await get_tree().physics_frame
	press_f(true)
	await get_tree().physics_frame
	await get_tree().physics_frame
	press_f(false)
	await get_tree().physics_frame

func check(tag: String,ok: bool) -> void:
	var s:=("OK " if ok else "ECHEC ")+tag
	print("LANTERNE_FOYER ",s)
	checks.append(s)

func recipe() -> void:
	await act(4)
	check("craft refusé sans dépense à vide",state.wood==0 and state.stone==0 and state.lanterns==0)
	await act(0)
	await act(0)
	check("branche récoltée une seule fois",state.wood==2)
	await act(1)
	await act(2)
	await act(3)
	check("récolte bois et pierre",state.wood==6 and state.stone==2)
	await act(4)
	check("fabrication décompte exact",state.wood==4 and state.stone==1 and state.lanterns==1)
	await act(5)
	check("placement allume la lanterne et consomme un objet",state.lanterns==0 and state.lantern_placed and flags.has(&"light"))
	await act(6)
	await act(6)
	check("agrandissement visible et payé une fois",state.extended and state.wood==1 and state.stone==0 and flags.has(&"annexe"))
	player.position=Vector3(1.0,0.02,2.1)
	rig.snap_to_target(-0.27)
	if DisplayServer.get_name()!="headless":
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var pic:=get_viewport().get_texture().get_image()
		check("capture de la vraie scène",pic!=null and not pic.is_empty() and pic.save_png(OS.get_environment("LANTERNE_FOYER_CAPTURE"))==OK)
	var out:=OS.get_environment("LANTERNE_FOYER_LOG")
	if not out.is_empty():
		var f:=FileAccess.open(out,FileAccess.WRITE)
		if f:
			f.store_string("\n".join(checks)+"\n")
	get_tree().quit(1 if checks.any(func(v:String)->bool:return v.begins_with("ECHEC")) else 0)
