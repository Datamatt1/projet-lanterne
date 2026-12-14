extends Node3D
## Décor de l’établi et des trois lampes fixes. Les nœuds de gameplay restent en place.
const GRAIN := preload("res://props/atelier/wood_fibre.gdshader")

@export var sign_lantern := false

var oak: ShaderMaterial
var oak_alt: ShaderMaterial
var heartwood: ShaderMaterial
var oiled: ShaderMaterial
var bronze: StandardMaterial3D
var brass: StandardMaterial3D
var iron: StandardMaterial3D
var blade: StandardMaterial3D
var paper: StandardMaterial3D
var glass: StandardMaterial3D
var honey: StandardMaterial3D
var red: StandardMaterial3D


func _ready() -> void:
	oak = wood("#b58357", false, 1.0)
	oak_alt = wood("#c0905e", false, 0.7)
	heartwood = wood("#774c3c", true)
	oiled = wood("#92603e", false)
	bronze = paint("#523e36", 0.63)
	brass = paint("#a57546", 0.38, 0.2)
	iron = paint("#394f51", 0.66)
	blade = paint("#90a1a0", 0.36, 0.28)
	paper = paint("#e0c995")
	glass = paint("#f9b961", 0.55, 0.0, 0.86)
	honey = paint("#ffd599", 0.60, 0.0, 0.62)
	red = paint("#954f3a")
	if sign_lantern:
		hanging_lantern()
		return
	bench($Workbench)
	for existing: Node3D in [$DoorLantern, $WorkshopLantern, $ExitLantern]:
		lantern(existing)


func wood(color: String, vertical: bool, wear: float = 0.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = GRAIN
	mat.set_shader_parameter("timber", Color(color))
	mat.set_shader_parameter("vertical", vertical)
	mat.set_shader_parameter("cut_marks", wear)
	return mat


func paint(color: String, rough: float = 0.88, metalness: float = 0.0, glow: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.roughness = rough
	mat.metallic = metalness
	if glow > 0.0:
		mat.emission_enabled = true
		mat.emission = Color(color)
		mat.emission_energy_multiplier = glow
	return mat


func fresh(parent: Node3D, label: String) -> Node3D:
	var layer := Node3D.new()
	layer.name = label
	for child in parent.get_children():
		if child is MeshInstance3D:
			child.hide()
	parent.add_child(layer)
	return layer


func install(parent: Node3D, p: Vector3, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = p
	piece.material_override = mat
	parent.add_child(piece)
	return piece


func lathe(parent: Node3D, p: Vector3, profile: Array[Vector2], sides: int, mat: Material,
		width: float = 1.0, depth: float = 1.0, angle: float = 0.0) -> MeshInstance3D:
	var rings: Array[PackedVector3Array] = []
	for row in profile:
		var r := PackedVector3Array()
		for i in range(sides):
			var t := TAU*float(i)/sides + angle
			r.append(Vector3(cos(t)*row.y*width, row.x, sin(t)*row.y*depth))
		rings.append(r)
	return install(parent, p, shell(rings), mat)


func shell(rings: Array[PackedVector3Array]) -> ArrayMesh:
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(rings.size()-1):
		for i in range(rings[row].size()):
			var j := (i+1) % rings[row].size()
			var a := rings[row][i]
			var b := rings[row][j]
			var c := rings[row+1][j]
			var d := rings[row+1][i]
			face(s, a, b, d)
			face(s, b, c, d)
	return s.commit()


func face(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var normal := (c-a).cross(b-a).normalized()
	if normal.length_squared() < 0.1:
		return
	s.set_normal(normal)
	s.add_vertex(a)
	s.add_vertex(b)
	s.add_vertex(c)


func plank(parent: Node3D, at: Vector3, dim: Vector3, mat: Material) -> MeshInstance3D:
	var half := dim*0.5
	var e := minf(0.011, minf(half.x, minf(half.y,half.z))*0.40)
	var rings: Array[PackedVector3Array] = []
	for spec: Vector2 in [Vector2(-half.y, e), Vector2(-half.y+e, 0), Vector2(half.y-e, 0), Vector2(half.y,e)]:
		var x := half.x-spec.y
		var z := half.z-spec.y
		var cut := e*1.3
		var y := spec.x
		rings.append(PackedVector3Array([
			Vector3(x-cut,y,z), Vector3(-x+cut,y,z), Vector3(-x,y,z-cut), Vector3(-x,y,-z+cut),
			Vector3(-x+cut,y,-z), Vector3(x-cut,y,-z), Vector3(x,y,-z+cut), Vector3(x,y,z-cut)]))
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i in range(8):
		bottom.append(Vector3(0,-half.y,0))
		top.append(Vector3(0,half.y,0))
	rings.push_front(bottom)
	rings.push_back(top)
	return install(parent, at, shell(rings), mat)


func rod(parent: Node3D, a: Vector3, b: Vector3, start: float, end: float,
		mat: Material, sides: int = 8) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.height = (b-a).length()
	cylinder.bottom_radius = start
	cylinder.top_radius = end
	cylinder.radial_segments = sides
	cylinder.rings = 0
	var piece := install(parent, (a+b)*0.5, cylinder, mat)
	piece.basis = Basis(Quaternion(Vector3.UP, (b-a).normalized()))
	return piece


func curl(parent: Node3D, at: Vector3, span: float, width: float, twist: float, mat: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var axis := Vector3(cos(twist), 0, sin(twist))
	var across := axis.cross(Vector3.UP)*width
	var p := Vector3.ZERO
	for i in range(1,17):
		var t := float(i)/16.0
		var angle := t*TAU*1.17
		var radius := span * (0.48 - t*0.23)
		var q := axis*(sin(angle)*radius + span*t*0.27) + Vector3.UP*((1.0-cos(angle))*radius)
		face(tool,p-across,q-across,p+across)
		face(tool,p+across,q-across,q+across)
		face(tool,p+across,q-across,p-across)
		face(tool,q+across,q-across,p+across)
		p = q
	install(parent, at, tool.commit(), mat)


func bench(existing: Node3D) -> void:
	var b := fresh(existing, "EtabliMenuisier")
	for x: float in [-0.73, 0.73]:
		for z: float in [-0.25, 0.25]:
			var leg := plank(b,Vector3(x,0.33,z),Vector3(0.115,0.65,0.12),heartwood)
			leg.rotation.z = signf(x)*0.052
			leg.rotation.x = -signf(z)*0.03
			plank(b,Vector3(x*1.02,0.047,z*1.02),Vector3(0.126,0.069,0.134),oiled)
			rod(b,Vector3(x,0.55,z*1.03),Vector3(x,0.55,z*1.32),0.016,0.016,oiled)
		plank(b,Vector3(x,0.20,0),Vector3(0.10,0.105,0.53),oiled)
	plank(b,Vector3(0,0.56,0.25),Vector3(1.64,0.125,0.10),oiled)
	plank(b,Vector3(0,0.56,-0.25),Vector3(1.64,0.125,0.10),oiled)
	plank(b,Vector3(0,0.23,-0.19),Vector3(1.50,0.092,0.087),oiled)
	for i in range(5):
		var z := (i-2)*0.137
		plank(b,Vector3(0,0.701+0.002*(i%2),z),Vector3(1.79+i*0.009,0.113,0.133),oak if i%2==0 else oak_alt)
		for x: float in [-0.79, 0.79]:
			rod(b,Vector3(x,0.752,z),Vector3(x,0.761,z),0.011,0.011,oiled,7)
	# Serrage de menuisier : mors en bois, plaque en fonte, vis et poignée coulissante.
	plank(b,Vector3(0.54,0.645,0.354),Vector3(0.39,0.182,0.097),oak_alt)
	plank(b,Vector3(0.55,0.74,0.365),Vector3(0.35,0.024,0.080),iron)
	plank(b,Vector3(0.54,0.626,0.409),Vector3(0.188,0.107,0.032),iron)
	rod(b,Vector3(0.54,0.63,0.42),Vector3(0.54,0.63,0.50),0.046,0.035,bronze,10)
	for t: float in [0.443,0.456,0.469]:
		rod(b,Vector3(0.54,0.63,t),Vector3(0.54,0.63,t+0.006),0.033,0.034,brass,10)
	var lo := Vector3(0.412,0.56,0.508)
	var hi := Vector3(0.663,0.69,0.508)
	rod(b,lo,hi,0.016,0.016,blade)
	for limit: Vector3 in [lo,hi]:
		rod(b,limit-Vector3(0.012,0.006,0),limit+Vector3(0.012,0.006,0),0.024,0.024,bronze)
	# Rabot avec semelle, lame inclinée et poignée ajourée.
	var plane := Node3D.new()
	plane.position = Vector3(-0.49,0.761,-0.11)
	plane.rotation.y = -0.24
	b.add_child(plane)
	plank(plane,Vector3(0,0.016,0),Vector3(0.48,0.034,0.156),blade)
	plank(plane,Vector3(0,0.043,0),Vector3(0.43,0.055,0.139),iron)
	plank(plane,Vector3(-0.015,0.082,0),Vector3(0.15,0.028,0.127),blade).rotation.z = 0.45
	lathe(plane,Vector3(-0.14,0.055,0),[Vector2(0,0.047),Vector2(.029,.033),Vector2(.058,.046),Vector2(.074,.042),Vector2(.081,0)],12,oiled)
	var grip: Array[Vector3] = [Vector3(.09,.065,0),Vector3(.12,.134,0),Vector3(.174,.157,0),Vector3(.195,.133,0),Vector3(.162,.069,0)]
	for i in range(grip.size()-1):
		rod(plane,grip[i],grip[i+1],0.025,0.025,oiled)
	var sheet := Node3D.new()
	sheet.position = Vector3(0.26,0.760,-0.115)
	sheet.rotation.y = 0.25
	b.add_child(sheet)
	plank(sheet,Vector3.ZERO,Vector3(0.34,0.012,0.24),paper)
	for i in range(3):
		plank(sheet,Vector3(0.004,0.009,-0.05+i*0.038),Vector3(0.14+0.035*(i%2),0.003,0.006),iron)
	plank(sheet,Vector3(0.12,0.02,-0.079),Vector3(0.045,0.025,0.092),bronze).rotation.y = -0.12
	rod(b,Vector3(-.14,.778,.133),Vector3(.04,.785,.161),.026,.018,red)
	rod(b,Vector3(.034,.785,.160),Vector3(.137,.785,.174),.009,.003,blade)
	for i in range(5):
		curl(b,Vector3(-.29+i*.072,.762,.049 + sin(i*1.7)*.055),.047+i*.008,.009,i*1.39,paper)
	var tag := existing.get_node_or_null("WorkshopSign") as Label3D
	if tag != null:
		plank(b,Vector3(0,0.52,0.307),Vector3(0.31,0.076,0.022),iron)


func lantern(existing: Node3D) -> void:
	var stake := existing.get_node("Stake") as MeshInstance3D
	var y := stake.position.y*2.0
	var halo := existing.get_node("WarmHalo") as OmniLight3D
	var group := fresh(existing, "LanterneCuivre")
	halo.light_energy *= 0.70
	halo.omni_attenuation = 1.20
	halo.light_color = Color("#ffc183")
	var yaw := 0.31 if existing.name == &"WorkshopLantern" else 0.10
	group.rotation.y = yaw
	lathe(group,Vector3.ZERO,[Vector2(-0.014,0.088),Vector2(0.025,.105),Vector2(0.09,.089),
		Vector2(0.15,.048)],8,iron)
	lathe(group,Vector3.ZERO,[Vector2(0.074,.066),Vector2(0.13,.061),Vector2(y-.14,.043),
		Vector2(y+.018,.041)],9,heartwood)
	for lev: float in [0.13,y-.085]:
		lathe(group,Vector3(0,lev,0),[Vector2(-.021,.067),Vector2(-.012,.072),
			Vector2(.015,.068),Vector2(.021,.055)],8,bronze)
	var body := Node3D.new()
	body.position.y = y-0.01
	group.add_child(body)
	lantern_casing(body)


func hanging_lantern() -> void:
	for child in get_children():
		if child is MeshInstance3D and str(child.name).begins_with("Lantern"):
			child.hide()
	var hanging := Node3D.new()
	hanging.name = "LanterneSuspendue"
	hanging.position = Vector3(.95,1.205,0)
	hanging.scale = Vector3.ONE*.80
	add_child(hanging)
	lantern_casing(hanging)
	rod(hanging,Vector3(0,.468,0),Vector3(0,.668,0),.011,.011,brass)
	var halo := $AmberPool as OmniLight3D
	halo.light_energy *= 0.84
	halo.light_color = Color("#ffc183")


func lantern_casing(body: Node3D) -> void:
	# Réservoir d’huile, six vitres dépolies et chapeau cuivré.
	var orient := PI/6.0
	lathe(body,Vector3.ZERO,[Vector2(-.078,.057),Vector2(-.061,.094),Vector2(-.029,.110),
		Vector2(.004,.139),Vector2(.032,.137),Vector2(.042,.113)],6,bronze,1,1,orient)
	lathe(body,Vector3.ZERO,[Vector2(.027,.124),Vector2(.041,.125),Vector2(.048,.115)],6,brass,1,1,orient)
	lathe(body,Vector3.ZERO,[Vector2(.058,.112),Vector2(.091,.118),Vector2(.216,.104),
		Vector2(.237,.098)],6,glass,1,1,orient)
	lathe(body,Vector3.ZERO,[Vector2(.082,.116),Vector2(.105,.119),Vector2(.179,.112),
		Vector2(.225,.105)],6,honey,1,1,orient+0.022)
	lathe(body,Vector3.ZERO,[Vector2(.221,.097),Vector2(.238,.124),Vector2(.256,.157),
		Vector2(.276,.153),Vector2(.298,.132),Vector2(.345,.101),Vector2(.374,.057),
		Vector2(.39,.043),Vector2(.40,.0)],6,bronze,1,1,orient)
	lathe(body,Vector3.ZERO,[Vector2(.265,.157),Vector2(.270,.162),Vector2(.276,.155)],6,brass,1,1,orient)
	for i in range(6):
		var angle := i*TAU/6.0+orient
		var p := Vector3(cos(angle),0,sin(angle))
		rod(body,p*.123+Vector3.UP*.036,p*.103+Vector3.UP*.247,.012,.010,bronze)
		var other := Vector3(cos(angle+TAU/6.0),0,sin(angle+TAU/6.0))
		var low := (p+other)*.061+Vector3.UP*.078
		var mid := (p+other)*.059+Vector3.UP*.142
		var high := (p+other)*.054+Vector3.UP*.205
		rod(body,low,mid+(p-other)*.030,.0035,.004,bronze,6)
		rod(body,low,mid-(p-other)*.030,.0035,.004,bronze,6)
		rod(body,mid+(p-other)*.030,high,.004,.0035,bronze,6)
		rod(body,mid-(p-other)*.030,high,.004,.0035,bronze,6)
	for i in range(12):
		var t := TAU*i/12.0
		var u := TAU*(i+1)/12.0
		rod(body,Vector3(.046*cos(t),.437+.043*sin(t),0),
			Vector3(.046*cos(u),.437+.043*sin(u),0),.009,.009,brass,7)
