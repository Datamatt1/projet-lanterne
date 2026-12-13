extends Node3D
## Banc d'essai indépendant : aucun changement dans le village historique.
@onready var player: LanternePlayer = $Player
@onready var rig: LanterneOrbitCamera = $OrbitCamera
@onready var hud: CanvasLayer = $Interface
var notices: Label
var interaction_count := 0
var checks: Array[String] = []

func _ready() -> void:
	stage()
	lighting()
	make_hud()
	player.interact_requested.connect(_on_interact)
	if "--recette-a1" in OS.get_cmdline_user_args():
		recipe.call_deferred()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event is InputEventKey and event.keycode == KEY_ESCAPE:
		get_tree().quit()

func _on_interact(_actor: LanternePlayer) -> void:
	interaction_count += 1
	notices.text = "F détecté · " + str(interaction_count)

func block(pos: Vector3, size: Vector3, color: String, solid: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.roughness = 0.88
	mesh.material = mat
	var item := MeshInstance3D.new()
	item.mesh = mesh
	add_child(item)
	item.position = pos
	if solid:
		var body := StaticBody3D.new()
		item.add_child(body)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
	return item

func stage() -> void:
	block(Vector3(0,-0.65,0), Vector3(9.80,0.25,7.90), "#856278")
	block(Vector3(0,-0.46,0), Vector3(9.65,0.20,7.73), "#bf927a")
	block(Vector3(0,-0.20,0), Vector3(9.50,0.40,7.60), "#555e78",true)
	for s in [-1,1]:
		block(Vector3(s*4.74,0.28,0),Vector3(0.13,0.56,7.62),"#6d717b",true)
		block(Vector3(0,0.28,s*3.79),Vector3(9.38,0.56,0.13),"#6d717b",true)
	for i in range(-4,6):
		var tile := block(Vector3(float(i%2)*0.065,0.025,float(i)*0.65),Vector3(1.48,0.05,0.59),["#9f838e","#b0969e","#aa8e95"][posmod(i,3)])
		tile.rotation.y = float(posmod(i,3)-1)*0.018
	block(Vector3(0,0.38,-1.47),Vector3(2.84,0.76,0.48),"#7e748c",true)
	for k in range(7):
		block(Vector3(-1.22+k*0.405,0.41,-1.209),Vector3(0.365,0.40,0.06),["#928298","#a5909e"][k%2])
	block(Vector3(0,0.805,-1.47),Vector3(2.93,0.09,0.59),"#b59598")
	for p in [Vector3(-1.84,0,1.52),Vector3(1.94,0,-0.28),Vector3(-2.41,0,-1.76)]:
		lantern(p)
	var rand := RandomNumberGenerator.new()
	rand.seed=87532
	for i in range(48):
		var side := 1.0 if i%2==0 else -1.0
		var p := Vector3(side*rand.randf_range(2.42,4.27),0.045,rand.randf_range(-3.3,3.3))
		var r := rand.randf_range(0.07,0.25)
		block(p,Vector3(r,0.07,r*0.8),["#6d7f80","#7a888b","#737a91"][i%3]).rotation.y=i*0.28
	block(Vector3(0,-0.88,0),Vector3(125.0,0.12,125.0),"#38334b")

func lantern(p: Vector3) -> void:
	block(p+Vector3.UP*0.31,Vector3(0.075,0.62,0.075),"#80586b")
	block(p+Vector3.UP*0.62,Vector3(0.205,0.045,0.205),"#a77874")
	var frame := block(p+Vector3.UP*0.73,Vector3(0.145,0.20,0.145),"#ffd087")
	var mat := frame.mesh.material as StandardMaterial3D
	mat.emission_enabled=true
	mat.emission=Color("#ffd087")
	mat.emission_energy_multiplier=1.0
	block(p+Vector3.UP*0.85,Vector3(0.235,0.055,0.235),"#ac7780")
	var light := OmniLight3D.new()
	light.light_color=Color("#ffc586")
	light.light_energy=1.8
	light.omni_range=3.2
	add_child(light)
	light.position=p+Vector3.UP*0.78

func lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#181828")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a49ec9")
	env.ambient_light_energy = 0.48
	world.environment=env
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-56,-39,0)
	moon.light_color = Color("#bdcafa")
	moon.light_energy = 0.54
	moon.shadow_enabled = true
	add_child(moon)

func make_hud() -> void:
	var box := VBoxContainer.new()
	box.position=Vector2(29,22)
	hud.add_child(box)
	text_label(box,"PROJET LANTERNE / BANC D’ESSAI A1",14,"#d19787")
	text_label(box,"Le premier pas",29,"#ffe4cd")
	text_label(box,"ZQSD / WASD / flèches · E/R pivot · molette zoom · F interaction",15,"#d4c9d8")
	notices=text_label(box,"F détecté · 0",14,"#efbf9f")

func text_label(parent: Control,value: String,size: int,color: String) -> Label:
	var label := Label.new()
	label.text=value
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",Color(color))
	label.add_theme_color_override("font_shadow_color",Color("#181525"))
	label.add_theme_constant_override("shadow_offset_x",1)
	label.add_theme_constant_override("shadow_offset_y",2)
	parent.add_child(label)
	return label

func check(tag: String,ok: bool) -> void:
	var line := ("OK " if ok else "ECHEC ") + tag
	print("LANTERNE_A1 ",line)
	checks.append(line)

func press(key: Key,down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode=key
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func move_with(keys: Array, frames: int) -> void:
	for key in keys:
		press(key,true)
	for i in range(frames):
		await get_tree().physics_frame
	for key in keys:
		press(key,false)
	await get_tree().physics_frame

func reset_at(p: Vector3,angle: float = 0.0) -> void:
	player.position=p
	player.velocity=Vector3.ZERO
	rig.snap_to_target(angle)
	for i in range(5):
		await get_tree().physics_frame

func recipe() -> void:
	check("liaisons caméra / joueur restaurées depuis la scène",rig.target == player and player.steering_camera == rig.camera)
	var start := Vector3(0,0.03,1.46)
	await reset_at(start)
	check("sol et caméra orthographique",player.is_on_floor() and rig.camera.projection==Camera3D.PROJECTION_ORTHOGONAL)
	await move_with([KEY_Z],13)
	check("AZERTY : Z avance",player.position.z<start.z-0.7)
	await reset_at(start)
	await move_with([KEY_W],13)
	check("QWERTY : W avance",player.position.z<start.z-0.7)
	await reset_at(start)
	await move_with([KEY_Q],13)
	check("AZERTY : Q va à gauche",player.position.x<start.x-0.7)
	await reset_at(start)
	await move_with([KEY_A],13)
	check("QWERTY : A va à gauche",player.position.x<start.x-0.7)
	await reset_at(start)
	await move_with([KEY_RIGHT],13)
	var one_axis := player.position.x
	check("flèches : déplacement droite",one_axis>0.70)
	await reset_at(start)
	await move_with([KEY_UP,KEY_RIGHT],13)
	var diagonal := Vector2(player.position.x,player.position.z-start.z)
	check("diagonale normalisée",diagonal.x>0.45 and diagonal.y < -0.45 and absf(diagonal.length()-one_axis)<0.12)
	await reset_at(start)
	await move_with([KEY_UP],74)
	check("obstacle solide",player.position.z < -0.78 and player.position.z > -1.05)
	await reset_at(start,PI*0.5)
	await move_with([KEY_UP],15)
	check("déplacement relatif à la caméra après pivot",player.position.x < -0.81 and absf(player.position.z-start.z)<0.06)
	await reset_at(start)
	press(KEY_R,true)
	await get_tree().process_frame
	await get_tree().process_frame
	press(KEY_R,false)
	check("R pivote de 45°",absf(rig.yaw_goal - PI/4.0)<0.04)
	var before := rig.size_goal
	var wheel := InputEventMouseButton.new()
	wheel.button_index=MOUSE_BUTTON_WHEEL_UP
	wheel.pressed=true
	Input.parse_input_event(wheel)
	Input.flush_buffered_events()
	await get_tree().process_frame
	await get_tree().process_frame
	var release := wheel.duplicate() as InputEventMouseButton
	release.pressed=false
	Input.parse_input_event(release)
	check("molette rapproche la caméra",rig.size_goal < before)
	await move_with([KEY_F],11)
	check("F émet une seule interaction sans déplacement",interaction_count==1 and Vector2(player.position.x,player.position.z).distance_to(Vector2(start.x,start.z))<0.04)
	await reset_at(Vector3(0.27,0.03,1.25),-0.36)
	if DisplayServer.get_name() != "headless":
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		check("capture graphique",shot!=null and not shot.is_empty() and shot.save_png(OS.get_environment("LANTERNE_A1_CAPTURE"))==OK)
	var log_path := OS.get_environment("LANTERNE_A1_LOG")
	if not log_path.is_empty():
		var file := FileAccess.open(log_path,FileAccess.WRITE)
		if file:
			file.store_string("\n".join(checks)+"\n")
	get_tree().quit(1 if checks.any(func(v:String)->bool:return v.begins_with("ECHEC")) else 0)
