extends Node3D
## Pièces de décor originales du Village des Saules.
var rng := RandomNumberGenerator.new()
var paint := {}

func cottage(at: Vector3, plaster: String, tile: String, label: String) -> void:
	box(at+Vector3(0,.19,0),Vector3(4.05,.38,2.7),"#6f7376",true)
	box(at+Vector3(0,1.44,0),Vector3(3.9,2.48,2.55),plaster,true)
	roof(at+Vector3(0,2.65,0),tile)
	for x in [-1.89,-.58,.58,1.89]:
		box(at+Vector3(x,1.47,1.30),Vector3(.135,2.35,.16),"#59474b")
	for y in [.49,2.5]:
		box(at+Vector3(0,y,1.32),Vector3(3.92,.1,.15),"#58464a")
	box(at+Vector3(0,.99,1.326),Vector3(.83,1.4,.1),"#434550")
	for x in [-1.21,1.21]:
		var f := at+Vector3(x,1.47,1.34)
		box(f,Vector3(.68,.81,.13),"#654948")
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

const PaperLeaf := preload("res://levels/home/river/art/saule_papier.gd")
const CROWNS: Array[Color] = [Color("#48635a"),Color("#65816a"),Color("#78936f"),Color("#a1a777")]
var crown_paper: StandardMaterial3D

func tree(at: Vector3) -> void:
	var local := RandomNumberGenerator.new()
	local.seed=331+int(absf(at.x*4447)+absf(at.z*3919))
	var height := local.randf_range(.85,1.30)
	var fork := at+Vector3(.09,1.44,.034)*height
	var crown := PaperLeaf.new()
	var tint_index:=local.randi_range(0,3)
	_branch(at,fork,.19*height,"#69564d")
	for i in 8:
		var az:=i*2.39996
		var side:=Vector3(cos(az),0,sin(az))
		var across:=Vector3(-side.z,0,side.x)
		var tip:=fork+(side*local.randf_range(.38,.93)+Vector3.UP*local.randf_range(.49,1.24))*height
		_branch(fork + Vector3.DOWN * .15 * float(i%2),tip,.065*height,"#705b4e")
		for j in 17:
			var start:=tip+(side*local.randf_range(-.42,.51)+across*local.randf_range(-.44,.44)+Vector3.UP*local.randf_range(-.15,.42))*height
			var hang:=local.randf_range(.26,.64)*height
			for k in 6:
				var u:=float(k)/6
				var core:=start+side*.36*u-Vector3.UP*hang*u
				for sign_ in [-1,1]:
					var end: Vector3=core+(across*.13*sign_+Vector3.DOWN*.18+side*.075)*height
					crown.leaf(core,end,.065*height,CROWNS[(i+j+tint_index+floori(k*.5))%4],float(j)*.34)
	if crown_paper==null:
		crown_paper=material("#ffffff")
		crown_paper.vertex_color_use_as_albedo=true
		crown_paper.vertex_color_is_srgb=true
	var veil:=MeshInstance3D.new()
	veil.mesh=crown.mesh()
	veil.material_override=crown_paper
	add_child(veil)

func _branch(a: Vector3,b: Vector3,r: float,tint: String) -> void:
	var axis := b-a
	var stem := cylinder((a+b)*.5,r,axis.length(),7,tint)
	stem.basis=Basis(Quaternion(Vector3.UP,axis.normalized()))

func lamppost(p: Vector3) -> void:
	cylinder(p+Vector3.UP*.1,.28,.2,8,"#776e68")
	cylinder(p+Vector3.UP*.89,.06,1.63,8,"#403842")
	box(p+Vector3.UP*1.72,Vector3(.34,.075,.34),"#975f4d")
	box(p+Vector3.UP*1.88,Vector3(.236,.28,.236),"#fac27e",false,1.2)
	box(p+Vector3.UP*2.045,Vector3(.33,.10,.33),"#975f4d")
	var light := OmniLight3D.new()
	light.position = p+Vector3.UP*1.87
	light.light_color = Color("#ffb670")
	light.light_energy = 1.15
	light.omni_range = 4.7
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
	roof_m.material_override = material(tint)
	roof_m.position = at
	add_child(roof_m)
	for row in 6:
		var j := row + .46
		for side in [-1,1]:
			var z: float = side*(1.53-j*.248)
			for ix in 14:
				var x := -2.02 + ix*.308 + (.08 if row%2 else 0.0)
				var obj := box(at+Vector3(x,.029+j*.168,z),Vector3(.292,.044,.291),tint if (ix+row*3)%5 else Color(tint).lightened(.085).to_html(false))
				obj.rotation.x = side * .59


	box(at+Vector3(0,1.076,0),Vector3(4.37,.11,.14),tint)
