extends "res://Diorama.gd"
## Extension d'essai non intégrée à F5 : garde les volumes et la lumière de la référence.
const Foyer = preload("res://prototypes/premiere_soiree/foyer_state.gd")
const Save = preload("res://prototypes/hameau/foyer_save.gd")
const HOME := Vector3(-11.15,0.02,8.40)
const NORTH_BRIDGE := -9.9
const PLACES := [
	{"id":&"branche_1","kind":&"wood","p":Vector3(-12.2,0,3.98),"label":"Ramasser des branches","count":2},
	{"id":&"branche_2","kind":&"wood","p":Vector3(-13.1,0,-0.98),"label":"Ramasser des branches","count":2},
	{"id":&"branche_3","kind":&"wood","p":Vector3(-12.9,0,-6.7),"label":"Ramasser des branches","count":2},
	{"id":&"pierre","kind":&"stone","p":Vector3(-9.85,0,-7.95),"label":"Prendre les pierres","count":2},
	{"id":&"etabli","kind":&"craft","p":Vector3(-8.14,0,9.58),"label":"Fabriquer une lanterne · 2 bois, 1 pierre"},
	{"id":&"entree","kind":&"place","p":Vector3(-11.7,0,7.3),"label":"Installer la lanterne"},
	{"id":&"appentis","kind":&"extend","p":Vector3(-14.65,0,8.36),"label":"Construire l’appentis · 3 bois, 1 pierre"}
]
var foyer := Foyer.new()
var world_props: Dictionary = {}
var action_hint: Label
var pocket: Label
var outcome: Label
var save_info: Label
var save_store: RefCounted
var save_state := "new"
var save_mode := ""
var left_lantern := false
var annexe_built := false

func _ready() -> void:
	camera_size=16.5
	zoom_goal=16.5
	super._ready()
	body.position=HOME
	aim_camera(1)
	if "--recette-hameau" in OS.get_cmdline_user_args():
		mode_test=true
		run_world_check.call_deferred()
	else:
		var user_args := OS.get_cmdline_user_args()
		for value in user_args:
			if value.begins_with("--recette-foyer-save="):
				save_mode=value.get_slice("=",1)
		var filename := "user://Hameau_Prototype/foyer_v1.json"
		if not save_mode.is_empty():
			filename=OS.get_environment("HAMEAU_SAVE_TEST_PATH")
			if filename.is_empty() or not filename.is_absolute_path() or filename.begins_with("user://"):
				push_error("La recette sauvegarde requiert un emplacement temporaire isolé.")
				get_tree().quit(4)
				return
		save_store=Save.new(filename)
		save_state=save_store.load_into(foyer)
		restore_visuals()
		match save_state:
			"main": save_info.text="Foyer retrouvé · sauvegarde automatique"
			"backup": save_info.text="Copie de secours reprise"
			"staged": save_info.text="Écriture interrompue : reprise du dernier état complet"
			"invalid": save_info.text="Fichier illisible conservé · sauvegarde désactivée"
			_: save_info.text="Nouvelle partie · sauvegarde automatique"
		if not save_mode.is_empty():
			mode_test=true
			run_save_check.call_deferred()

func aim_camera(delta: float) -> void:
	camera_yaw=lerp_angle(camera_yaw,yaw_goal,minf(delta*5.2,1.0))
	camera_size=lerpf(camera_size,zoom_goal,minf(delta*5.6,1.0))
	camera.size=camera_size
	camera_focus=camera_focus.lerp(body.position+Vector3.UP*0.35,minf(delta*4.8,1.0))
	camera.position=camera_focus+Vector3(0,16.0,20.0).rotated(Vector3.UP,camera_yaw)
	camera.look_at(camera_focus)

func stage() -> void:
	# La couche extérieure prolonge chaque rive sous la surface du village.
	var west := (-18.8+WATER_MIN)*0.5
	var east := (18.8+WATER_MAX)*0.5
	slab(self,Vector3(0,-1.23,0),Vector3(38.1,0.20,27.9),"634c59")
	slab(self,Vector3(0,-0.98,0),Vector3(37.8,0.34,27.6),"aa7a67")
	slab(self,Vector3(0,-0.58,0),Vector3(37.6,0.42,27.4),"886072")
	slab(self,Vector3(west,-0.197,-0.05),Vector3(WATER_MIN+18.8,0.382,27.38),"5e7977")
	slab(self,Vector3(east,-0.197,-0.05),Vector3(18.8-WATER_MAX,0.382,27.38),"5e7977")
	for p in [Vector3(4.935,-0.102,-11.06),Vector3(4.935,-0.102,11.06)]:
		var water := PlaneMesh.new()
		water.size=Vector2(WATER_MAX-WATER_MIN,5.13)
		var m:=ShaderMaterial.new()
		m.shader=WATER
		mesh(self,water,p,m)
	super.stage()
	for name_old in ["BordOuest","BordEst","BordNord","BordSud"]:
		var stop:=get_node_or_null(name_old)
		if stop:
			remove_child(stop)
			stop.queue_free()
	collider(Vector3(0.55,1.8,27.5),Vector3(-18.68,0.25,0),"LimiteBois")
	collider(Vector3(0.55,1.8,27.5),Vector3(18.68,0.25,0),"LimiteVerger")
	for z in [-13.48,13.48]:
		collider(Vector3(37.5,1.8,0.48),Vector3(0,0.25,z),"LimiteSentier")
	collider(Vector3(2.62,1.5,2.93),Vector3(4.94,0.23,-12.20),"RiveNord")
	collider(Vector3(2.62,1.5,0.62),Vector3(4.94,0.23,-8.72),"RaccordNord")
	collider(Vector3(2.62,1.5,5.45),Vector3(4.94,0.23,10.94),"RiveSud")
	# Deux circuits se rejoignent : par la place ou par le bois et le pont nord.
	walkable_route([Vector2(-12.0,8.04),Vector2(-10.2,8.87),Vector2(-7.3,9.27),Vector2(-5.3,8.83),Vector2(-3.9,8.10)],1.35)
	walkable_route([Vector2(-11.0,8.50),Vector2(-12.55,6.1),Vector2(-13.6,3.8),Vector2(-13.54,0.8),Vector2(-14.67,-3.95),Vector2(-12.34,-7.07),Vector2(-8.55,-9.60),Vector2(-4.42,-9.92),Vector2(0.36,-10.25),Vector2(3.55,NORTH_BRIDGE)],1.21)
	walkable_route([Vector2(-4.42,-9.92),Vector2(-3.4,-7.92),Vector2(-3.34,-6.24)],0.94)
	walkable_route([Vector2(6.26,NORTH_BRIDGE),Vector2(9.26,-9.75),Vector2(12.9,-8.75),Vector2(14.55,-5.45),Vector2(14.46,-1.9),Vector2(12.68,0.79),Vector2(9.63,2.34)],1.14)
	walkable_route([Vector2(12.68,0.79),Vector2(15.27,3.14),Vector2(16.05,6.5),Vector2(14.34,9.15)],0.98)
	second_bridge()
	house(Vector3(-12.55,0,10.42),Vector2(3.25,2.44),"ad7868","e4bb9e","705246","Le Foyer")
	house(Vector3(12.82,0,-5.75),Vector2(2.84,2.16),"697e9d","d7bda6","665864","Le Verger")
	fence(-16.45,-13.6,11.75)
	fence(-11.15,-7.5,11.75)
	fence(13.45,17.4,8.95)
	for p in [Vector2(-16.6,10.98),Vector2(-16.25,7.35),Vector2(-17.22,4.0),Vector2(-15.08,4.7),Vector2(-16.28,1.26),Vector2(-11.9,0.53),Vector2(-16.88,-2.62),Vector2(-12.23,-3.94),Vector2(-16.0,-6.06),Vector2(-14.6,-8.6),Vector2(-11.0,-10.83),Vector2(-11.05,-12.35),Vector2(-5.52,-12.05),Vector2(-1.32,-12.37),Vector2(1.7,-8.7),Vector2(8.92,-12.13),Vector2(12.46,-11.24),Vector2(16.54,-8.92),Vector2(16.47,-5.43),Vector2(17.2,-1.0),Vector2(14.16,-0.97),Vector2(16.68,3.7),Vector2(17.0,7.35),Vector2(13.38,7.25),Vector2(15.54,10.8),Vector2(8.62,10.6),Vector2(2.5,11.48),Vector2(-2.04,11.12),Vector2(-6.48,11.42)]:
		willow(Vector3(p.x,0,p.y),rng.randf_range(0.79,1.17))
	for i in range(90):
		var p := Vector3(rng.randf_range(-18,18),0.018,rng.randf_range(-13.1,13.1))
		if (absf(p.x)<11.8 and absf(p.z)<8.6) or (p.x>3.5 and p.x<6.35):
			continue
		if i%2==0:
			bloom(p,rng.randf_range(0.65,1.15))
		else:
			rock(self,p,Vector3(rng.randf_range(0.095,0.27),0.07,0.15),"707482",3)
	for p in [Vector3(-9.84,0.02,8.4),Vector3(-13.53,0.02,6.09),Vector3(-14.46,0.02,-4.4),Vector3(-7.64,0.02,-9.23),Vector3(3.02,0.02,-9.44),Vector3(6.75,0.02,-10.51),Vector3(14.0,0.02,2.62),Vector3(15.92,0.02,6.83)]:
		paper_lantern(p,0.9)
	for row in PLACES:
		site_mesh(row)

func second_bridge() -> void:
	for i in range(16):
		slab(self,Vector3(3.42+i*0.207,0.08,NORTH_BRIDGE),Vector3(0.198,0.11,1.62),["9c6a5a","ad7863","c18867"][i%3])
	for z in [NORTH_BRIDGE-0.77,NORTH_BRIDGE+0.77]:
		for x in [3.36,4.23,5.63,6.63]:
			slab(self,Vector3(x,0.37,z),Vector3(0.10,0.62,0.10),"91685a")
		for y in [0.35,0.57]:
			slab(self,Vector3(5.0,y,z),Vector3(3.45,0.075,0.083),"b47a61")
		collider(Vector3(3.42,0.6,0.11),Vector3(5.0,0.32,z),"RambardeDuBois")

func site_mesh(row: Dictionary) -> void:
	var n:=group(self,row.p)
	world_props[row.id]=n
	match row.kind:
		&"wood":
			for i in range(3):
				beam(n,Vector3((i-1)*0.12,0.10,-0.24),Vector3((i-1)*0.16,0.17,0.27),0.10,["a2735c","bd8b69","895f53"][i])
		&"stone":
			for i in range(3):
				rock(n,Vector3(i*0.14-0.13,0.08,0),Vector3(0.25,0.20,0.24),"b7a598",5)
		&"craft":
			for x in [-0.38,0.38]:
				slab(n,Vector3(x,0.29,0),Vector3(0.13,0.57,0.36),"77594e")
			slab(n,Vector3(0,0.58,0),Vector3(1.08,0.11,0.51),"b18a6c")
			slab(n,Vector3(0.22,0.65,0.06),Vector3(0.25,0.07,0.27),"b0abad")
		&"place":
			disk(n,Vector3(0,0.04,0),0.26,0.08,"b4a083",10)
		&"extend":
			bench(row.p+Vector3(-0.43,0,0.27),0.1)

func make_ui() -> void:
	add_child(hud)
	var column:=VBoxContainer.new()
	column.position=Vector2(31,24)
	hud.add_child(column)
	line(column,"PROJET LANTERNE  /  APERÇU LOCAL",13,"#efaa8c")
	line(column,"Le Hameau des Lanternes",29,"#ffe5cc")
	pocket=line(column,"",16,"#f2dfc5")
	action_hint=line(column,"",16,"#f5d5ab")
	outcome=line(column,"Le foyer est au sud-ouest. Suis les lanternes vers le bois ou le bourg.",14,"#d8cbde")
	save_info=line(column,"",14,"#d4bea1")
	update_stock()

func line(column: VBoxContainer,text: String,size: int,color: String) -> Label:
	var x:=Label.new()
	x.text=text
	x.add_theme_font_size_override("font_size",size)
	x.add_theme_color_override("font_color",Color(color))
	x.add_theme_color_override("font_shadow_color",Color("#131320"))
	x.add_theme_constant_override("shadow_offset_x",1)
	x.add_theme_constant_override("shadow_offset_y",2)
	column.add_child(x)
	return x

func update_stock() -> void:
	pocket.text="Bois %d  ·  Pierre %d  ·  Lanternes %d" % [foyer.wood,foyer.stone,foyer.lanterns]

func near_site() -> Dictionary:
	var max_dist:=1.52
	var current: Dictionary={}
	for row in PLACES:
		if foyer.harvested.has(row.id):
			continue
		var distance:=body.position.distance_to(row.p)
		if distance<max_dist:
			max_dist=distance
			current=row
	return current

func _process(delta: float) -> void:
	super._process(delta)
	if !is_instance_valid(action_hint):
		return
	var row:=near_site()
	action_hint.text="F · "+row.label if not row.is_empty() else "ZQSD / WASD / flèches · E/R pivot · molette zoom"

func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if event is InputEventKey and event.keycode==KEY_F and event.pressed and not event.echo:
		use_site()

func use_site() -> void:
	var row:=near_site()
	if row.is_empty():
		return
	var changed := false
	match row.kind:
		&"wood",&"stone":
			if foyer.harvest(row.id,row.kind,row.count):
				changed=true
				outcome.text="Une ressource de plus pour le foyer."
		&"craft":
			changed=foyer.craft()
			outcome.text="Lanterne fabriquée : apporte-la à la porte." if changed else "Il faut 2 bois et 1 pierre pour fabriquer une lanterne."
		&"place":
			if foyer.place_lantern():
				changed=true
				outcome.text="Ta porte te sert de repère dans la nuit."
		&"extend":
			if foyer.extend_house():
				changed=true
				outcome.text="Le premier appentis est construit."
			elif !foyer.extended:
				outcome.text="Pose la lanterne puis ramène 3 bois et 1 pierre."
	if changed:
		restore_visuals()
		if is_instance_valid(save_store) and save_state!="invalid":
			var err: Error=save_store.write(foyer)
			save_info.text="Foyer sauvegardé" if err==OK else "Sauvegarde impossible · la dernière copie reste protégée"
	update_stock()

func test_site(index: int) -> void:
	await place(PLACES[index].p+Vector3(0,0.02,0.40))
	key_event(KEY_F,true)
	await get_tree().process_frame
	key_event(KEY_F,false)

func run_world_check() -> void:
	await get_tree().physics_frame
	camera_yaw=0.0
	await place(Vector3(-12.5,0.02,7.35))
	await simulate(KEY_UP,27)
	check("zone au-delà de l’ancienne bordure : marche",body.position.z<6.0 and body.position.x < -11.8)
	await place(Vector3(2.75,0.02,NORTH_BRIDGE))
	await simulate(KEY_RIGHT,72)
	check("deuxième pont traversé sans chargement",body.position.x>6.70 and absf(body.position.z-NORTH_BRIDGE)<0.12)
	await place(Vector3(2.7,0.02,-12.2))
	await simulate(KEY_RIGHT,46)
	check("la rive nord bloque hors pont",body.position.x<3.60)
	await test_site(4)
	check("aucun coût au refus",foyer.wood==0 and foyer.lanterns==0)
	for i in range(4):
		await test_site(i)
	await test_site(4)
	check("récolte et coût de fabrication",foyer.wood==4 and foyer.stone==1 and foyer.lanterns==1)
	await test_site(5)
	check("lanterne allumée",foyer.lantern_placed and foyer.lanterns==0)
	await test_site(6)
	check("appentis visible et stock cohérent",foyer.extended and foyer.wood==1 and foyer.stone==0)
	await place(Vector3(-10.45,0.02,6.7))
	yaw_goal=-0.42
	zoom_goal=20.0
	aim_camera(1)
	hud.hide()
	if DisplayServer.get_name()!="headless":
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var pic:=get_viewport().get_texture().get_image()
		check("capture nocturne du foyer",pic!=null and not pic.is_empty() and pic.save_png(OS.get_environment("HAMEAU_CAPTURE"))==OK)
		await place(Vector3(1.35,0.02,-4.95))
		yaw_goal=-0.35
		zoom_goal=25.8
		aim_camera(1)
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		pic=get_viewport().get_texture().get_image()
		check("capture du bois, du bourg et du verger",pic!=null and not pic.is_empty() and pic.save_png(OS.get_environment("HAMEAU_PANORAMA"))==OK)
	var out:=OS.get_environment("HAMEAU_LOG")
	if not out.is_empty():
		var f:=FileAccess.open(out,FileAccess.WRITE)
		if f:
			f.store_string("\n".join(log_lines)+"\n")
	get_tree().quit(1 if log_lines.any(func(v:String)->bool:return v.begins_with("ECHEC")) else 0)


func restore_visuals() -> void:
	for id in foyer.harvested:
		if world_props.has(id):
			world_props[id].hide()
	if foyer.lantern_placed and not left_lantern:
		paper_lantern(PLACES[5].p,0.94)
		left_lantern=true
	if foyer.extended and not annexe_built:
		house(Vector3(-14.6,0,10.52),Vector2(1.48,1.62),"8b665f","d4b193","72574d","Appentis")
		annexe_built=true
	update_stock()

func run_save_check() -> void:
	await get_tree().physics_frame
	match save_mode:
		"write":
			check("première partie sans fichier",save_state=="new" and foyer.wood==0)
			await test_site(4)
			check("refus ne déclenche pas d’écriture",not FileAccess.file_exists(save_store.path))
			for idx in range(7):
				await test_site(idx)
			check("état sauvegardé après l’appentis",save_store.load_into(Foyer.new())=="main" and foyer.extended)
			check("copie précédente valide",not save_store.read_valid(save_store.path+".bak").is_empty())
		"reload":
			check("nouvelle exécution reprend le fichier",save_state=="main")
			check("stock et récoltes restaurés",foyer.wood==1 and foyer.stone==0 and foyer.harvested.size()==4 and not world_props[&"branche_1"].visible)
			check("lanterne et appentis réapparus",left_lantern and annexe_built)
		"backup":
			check("JSON abîmé : copie précédente reprise",save_state=="backup")
			check("copie avant l’appentis, lanterne intacte",left_lantern and not annexe_built and foyer.wood==4 and foyer.stone==1)
		"bad":
			check("aucun fichier valable : départ protégé",save_state=="invalid" and foyer.wood==0)
			await test_site(0)
			check("le fichier invalide n’est pas écrasé",FileAccess.get_file_as_string(save_store.path)=="illisible")
		_:
			check("mode de test connu",false)
	var o:=OS.get_environment("HAMEAU_LOG")
	if not o.is_empty():
		var f:=FileAccess.open(o,FileAccess.WRITE)
		if f:
			f.store_string("\n".join(log_lines)+"\n")
	get_tree().quit(1 if log_lines.any(func(v:String)->bool:return v.begins_with("ECHEC")) else 0)
