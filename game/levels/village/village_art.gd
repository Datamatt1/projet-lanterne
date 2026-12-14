extends Node3D
## Pièces de décor originales du Village des Saules.
var rng := RandomNumberGenerator.new()
var paint := {}
const PaperLeaf := preload("res://levels/home/river/art/saule_papier.gd")
const PAPER := preload("res://levels/home/art/paper_surface.gdshader")
const WOOD := preload("res://props/atelier/wood_fibre.gdshader")
const PARCEL_WILLOW := preload("res://levels/home/art/paper_willow.gd")
var paper_leaves: Material
var paper_branches: Material

func paper(ink: Color, grain: Color, soft: bool = false) -> ShaderMaterial:
	var key := str(ink)+str(grain)+str(soft)
	if not paint.has(key):
		var pigment := ShaderMaterial.new()
		pigment.shader=PAPER
		pigment.set_shader_parameter("ink",ink)
		pigment.set_shader_parameter("paper",grain)
		pigment.set_shader_parameter("soft_edge",soft)
		paint[key]=pigment
	return paint[key]

func wood(tint: String, vertical: bool = false) -> ShaderMaterial:
	var key := "wood"+tint+str(vertical)
	if not paint.has(key):
		var coat := ShaderMaterial.new()
		coat.shader=WOOD
		coat.set_shader_parameter("timber",Color(tint))
		coat.set_shader_parameter("vertical",vertical)
		coat.set_shader_parameter("cut_marks",.10)
		paint[key]=coat
	return paint[key]

func cottage(at: Vector3, plaster: String, tile: String, label: String) -> void:
	box(at+Vector3(0,.19,0),Vector3(4.05,.38,2.7),"#6f7376",true).material_override=paper(Color("#595965"),Color("#898081"))
	box(at+Vector3(0,1.44,0),Vector3(3.9,2.48,2.55),plaster,true).material_override=paper(Color(plaster).darkened(.18),Color(plaster).lightened(.15))
	# Bordages clairs en relief, contours et cadres en bois brut comme sur le foyer.
	for course in 9:
		var y := .49+course*.234
		var tone := Color(plaster).lerp(Color("#dbc1a0"),.13).darkened(.036*(course%3)).to_html(false)
		for direction: float in [-1,1]:
			box(at+Vector3(0,y,direction*1.286),Vector3(3.89,.221,.044),tone).material_override=wood(tone)
			box(at+Vector3(direction*1.964,y,0),Vector3(.044,.221,2.55),tone).material_override=wood(tone)
		if course%3 != 1:
			var seam := -1.32+.54*(course%4)
			box(at+Vector3(seam,y,1.312),Vector3(.012,.178,.009),"#995f4d")

	roof(at+Vector3(0,2.65,0),tile)
	for x in [-1.89,-.58,.58,1.89]:
		box(at+Vector3(x,1.47,1.30),Vector3(.135,2.35,.16),"#59474b")
	for y in [.49,2.5]:
		box(at+Vector3(0,y,1.32),Vector3(3.92,.1,.15),"#58464a")
	box(at+Vector3(0,.99,1.339),Vector3(.83,1.4,.1),"#434550").material_override=wood("#93614c",true)
	for x in [-1.21,1.21]:
		var f := at+Vector3(x,1.47,1.34)
		box(f,Vector3(.68,.81,.13),"#654948").material_override=wood("#8d5c4d",true)
		for shutter_side: float in [-1.0,1.0]:
			var shutter := box(f+Vector3(shutter_side*.47,-.009,.030),Vector3(.25,.74,.064),"#526e72")
			shutter.material_override=wood("#6f9397",true)
			for hinge_y: float in [-.24,.24]:
				box(f+Vector3(shutter_side*.44,hinge_y,.072),Vector3(.11,.026,.014),"#66636a")
		box(f+Vector3(0,-.415,.094),Vector3(.89,.078,.26),"#a37252").material_override=wood("#b38a62")
		box(f+Vector3(0,0,.082),Vector3(.505,.65,.025),"#f3bf72",false,.8)
		box(f+Vector3(0,0,.107),Vector3(.05,.69,.035),"#69504a")
		box(f+Vector3(0,0,.107),Vector3(.55,.05,.035),"#69504a")
	box(at+Vector3(0,1.98,1.46),Vector3(1.8,.39,.095),"#4c454b")
	var signboard := Label3D.new()
	signboard.text = label
	signboard.font_size = 34
	signboard.pixel_size = .006
	signboard.modulate = Color("#ffe5ac")
	signboard.position = at+Vector3(0,1.98,1.516)
	add_child(signboard)
	box(at+Vector3(1.13,3.61,-.48),Vector3(.42,.95,.49),"#82616a")
	box(at+Vector3(1.13,4.08,-.48),Vector3(.55,.18,.63),"#aa897e")

func tree(at: Vector3) -> void:
	var local := RandomNumberGenerator.new()
	local.seed=331+int(absf(at.x*4447)+absf(at.z*3919))
	var size := local.randf_range(.83,1.18)
	var sprig := Node3D.new()
	sprig.position=at
	add_child(sprig)
	PARCEL_WILLOW.dress(sprig,size,local.seed,local.randf_range(.15,.55),true)
	for child: MeshInstance3D in sprig.get_children():
		if child.name == &"Rameaux":
			if not paper_branches: paper_branches=child.material_override
			child.material_override=paper_branches
		else:
			if not paper_leaves: paper_leaves=child.material_override
			child.material_override=paper_leaves

func _branch(a: Vector3,b: Vector3,r: float,tint: String) -> void:
	var axis := b-a
	var stem := cylinder((a+b)*.5,r,axis.length(),7,tint)
	stem.basis=Basis(Quaternion(Vector3.UP,axis.normalized()))

func lamppost(p: Vector3) -> void:
	var h := .96
	cylinder(p+Vector3.UP*.075,.154,.15,9,"#71656b")
	cylinder(p+Vector3.UP*.52,.056,.94,7,"#725144").material_override=wood("#69473e",true)
	box(p+Vector3.UP*h,Vector3(.26,.061,.25),"#3b3e4a")
	box(p+Vector3.UP*(h+.17),Vector3(.172,.28,.166),"#f6b669",false,.86)
	for x in [-.107,.107]:
		for z in [-.102,.102]:
			box(p+Vector3(x,h+.16,z),Vector3(.032,.31,.033),"#3d3b44")
		box(p+Vector3(x,h+.16,0),Vector3(.023,.055,.198),"#443e42")
	box(p+Vector3.UP*(h+.322),Vector3(.29,.069,.29),"#493b40")
	var top := cylinder(p+Vector3.UP*(h+.402),.152,.118,4,"#59434a")
	top.rotation.y=PI*.25
	cylinder(p+Vector3.UP*(h+.46),.050,.12,7,"#44394a")
	var light := OmniLight3D.new()
	light.position = p+Vector3.UP*(h+.18)
	light.light_color = Color("#ffb675")
	light.light_energy = 1.26
	light.omni_range = 3.85
	add_child(light)

func material(tint: String, emission: float = 0.0) -> StandardMaterial3D:
	var key := tint+str(emission)
	if not paint.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(tint)
		m.roughness = .93
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		if emission > 0.0:
			m.emission_enabled = true
			m.emission = m.albedo_color
			m.emission_energy_multiplier = emission
		paint[key] = m
	return paint[key]

func box(p: Vector3, size: Vector3, tint: String, solid: bool = false, energy: float = 0.) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = material(tint,energy)
	node.position = p
	add_child(node)
	if solid: barrier(p,size)
	return node

func cylinder(p: Vector3, radius: float, height: float, sides: int, tint: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.height = height
	mesh.radial_segments = sides
	mesh.top_radius = radius*.85
	mesh.bottom_radius = radius
	node.mesh = mesh
	node.material_override = material(tint)
	node.position = p
	add_child(node)
	return node

func barrier(p: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = p
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)

func roof(at: Vector3, tint: String) -> void:
	var faces := PackedVector3Array()
	var a := Vector3(-2.18,0,1.55)
	var b := Vector3(2.18,0,1.55)
	var c := Vector3(2.18,0,-1.55)
	var d := Vector3(-2.18,0,-1.55)
	var e := Vector3(-2.18,1.05,0)
	var f := Vector3(2.18,1.05,0)
	for v in [a,e,f,a,f,b,d,c,f,d,f,e,a,d,e,b,f,c]:
		faces.push_back(v)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in faces: st.add_vertex(v)
	st.generate_normals()
	var roof_m := MeshInstance3D.new()
	roof_m.mesh = st.commit()
	roof_m.material_override = paper(Color(tint).darkened(.15),Color(tint).lightened(.18))
	roof_m.position = at
	add_child(roof_m)
	for row in 6:
		var j := row + .46
		for side in [-1,1]:
			var z: float = side*(1.53-j*.248)
			for ix in 14:
				var x := -2.02 + ix*.308 + (.08 if row%2 else 0.0)
				var obj := box(at+Vector3(x,.029+j*.168,z),Vector3(.292,.044,.291),tint if (ix+row*3)%5 else Color(tint).lightened(.085).to_html(false))
				obj.material_override=paper(Color(tint).darkened(.22),Color(tint).lightened(.14 if (ix+row*3)%5 else .22))
				obj.rotation.x = side * .59


	box(at+Vector3(0,1.076,0),Vector3(4.37,.11,.14),tint)
