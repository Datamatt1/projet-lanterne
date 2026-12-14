extends Node3D
## L'Éclaireur des Saules. Formes et détails d'origine, orientés vers −Z.
## Le contrôleur ne dépend que de Silhouette et des pivots des pieds.
const SKIN := "e8ad80"
const CHEEK := "d58a70"
const HAIR := "58332f"
const HAIR_LIGHT := "754538"
const COAT := "ad5040"
const COAT_SHADOW := "753732"
const COAT_EDGE := "d07b5a"
const MUSTARD := "d9a64e"
const THREAD := "e4bb83"
const CANVAS := "3c6867"
const CANVAS_LIGHT := "5b8880"
const PANTS := "474856"
const LEATHER := "603e37"
const SOLE := "403333"
const INK := "302933"
const IVORY := "ffeed1"
const GOLD := "d2a65e"

var inks: Dictionary[String, StandardMaterial3D] = {}
var ball: SphereMesh
var arms: Array[Node3D] = []
var eyes: Array[Node3D] = []
var hands: Array[Node3D] = []
var hand_skin: Array[Node3D] = []
var hand_rest: Array[Vector3] = []
var head: Node3D
var clock := 0.0
@onready var foot_l: Node3D = $LeftFoot
@onready var foot_r: Node3D = $RightFoot


func _ready() -> void:
	ball = SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 24
	ball.rings = 12
	loft(self, "Manteau", [
		Vector3(0.275, 0.170, 0.124), Vector3(0.306, 0.225, 0.160),
		Vector3(0.360, 0.238, 0.175), Vector3(0.455, 0.234, 0.168),
		Vector3(0.560, 0.226, 0.155), Vector3(0.633, 0.195, 0.143),
		Vector3(0.684, 0.124, 0.106), Vector3(0.695, 0.001, 0.001)], COAT)
	loft(self, "Ourlet", [
		Vector3(0.299, 0.218, 0.155), Vector3(0.315, 0.232, 0.168),
		Vector3(0.329, 0.232, 0.169), Vector3(0.341, 0.230, 0.167)], COAT_SHADOW)
	tube(self, "Patte", [Vector3(-0.012, 0.345, -0.174), Vector3(-0.008, 0.472, -0.176),
		Vector3(-0.012, 0.602, -0.149)], 0.012, COAT_EDGE)
	for p in [Vector3(0.010, 0.389, -0.178), Vector3(0.010, 0.449, -0.180),
			Vector3(0.010, 0.509, -0.171)]:
		ball_at(self, "BoutonBuis", p, Vector3(0.018, 0.018, 0.009), GOLD)
		ball_at(self, "PointDeCouture", p + Vector3(0, 0, -0.008), Vector3(0.007, 0.004, 0.003), COAT_SHADOW)
	pocket(-1)
	pocket(1)
	make_arm(-1)
	make_arm(1)
	make_boot(foot_l, -1)
	make_boot(foot_r, 1)
	backpack()
	scarf()
	head = pivot(self, "Portrait", Vector3(0, 0.992, -0.026))
	portrait()


func _process(delta: float) -> void:
	clock = fposmod(clock + delta, 48.0)
	var stride := foot_l.rotation.x
	var axe: Node3D = get_node_or_null("EquippedStoneAxe")
	var carrying := is_instance_valid(axe) and axe.visible
	for i in range(2):
		var arm := arms[i]
		var hand := hands[i]
		var walk := stride * 0.81 - sin(clock * 2.1)*0.024
		if i == 0:
			walk = -walk
		elif carrying:
			walk = 0.0
		# LHand/RHand are stable direct children used by fishing. Only the
		# decorative hand offsets follow the walking swing when not posing.
		var rest := hand_rest[i] - arm.position
		var target := hand.position - arm.position
		var posed := target.distance_squared_to(rest) > 0.000025
		var wanted := Quaternion(rest.normalized(), target.normalized()) if posed else Quaternion(Vector3.RIGHT, walk)
		arm.quaternion = arm.quaternion.slerp(wanted, minf(delta * (26.0 if posed else 15.0), 1.0))
		hand_skin[i].position = Vector3.ZERO if posed else arm.quaternion * rest - rest
	head.rotation.z = sin(clock * 1.61) * 0.017 + stride * 0.10
	head.position.y = 0.992 + sin(clock * 2.3) * 0.007
	var phase := fposmod(clock + 1.22, 4.8)
	var blink := 1.0
	if phase < 0.15:
		blink = maxf(0.10, absf(phase - 0.075) / 0.075)
	for eye in eyes:
		eye.scale.y = blink


func portrait() -> void:
	loft(head, "Visage", [
		Vector3(-0.315, 0.001, 0.001), Vector3(-0.301, 0.117, 0.116),
		Vector3(-0.270, 0.198, 0.171), Vector3(-0.214, 0.265, 0.222),
		Vector3(-0.132, 0.309, 0.264), Vector3(-0.033, 0.328, 0.285),
		Vector3(0.075, 0.318, 0.277), Vector3(0.165, 0.286, 0.25),
		Vector3(0.241, 0.205, 0.191), Vector3(0.278, 0.105, 0.118),
		Vector3(0.287, 0.001, 0.001)], SKIN)
	for side: int in [-1, 1]:
		var ear := pivot(head, "Oreille", Vector3(side * 0.302, -0.071, 0.007))
		ear.rotation.z = -side * 0.22
		ball_at(ear, "Pavillon", Vector3.ZERO, Vector3(0.068, 0.084, 0.052), SKIN)
		ball_at(ear, "Creux", Vector3(side * 0.012, 0.001, -0.041), Vector3(0.035, 0.052, 0.014), CHEEK)
		var eye := pivot(head, "Regard", Vector3(side * 0.116, 0.004, -0.265))
		eye.rotation.y = -side * 0.24
		eyes.append(eye)
		ball_at(eye, "Contour", Vector3.ZERO, Vector3(0.057, 0.078, 0.015), INK)
		ball_at(eye, "Blanc", Vector3(0, -0.002, -0.011), Vector3(0.050, 0.065, 0.013), IVORY)
		ball_at(eye, "Iris", Vector3(-0.008, -0.004, -0.023), Vector3(0.038, 0.055, 0.012), "624439")
		ball_at(eye, "Pupille", Vector3(-0.009, -0.008, -0.029), Vector3(0.027, 0.043, 0.009), INK)
		ball_at(eye, "Reflet", Vector3(-0.022, 0.019, -0.036), Vector3(0.011, 0.015, 0.005), IVORY)
		ball_at(eye, "RefletBas", Vector3(0.006, -0.029, -0.036), Vector3(0.005, 0.007, 0.004), THREAD)
		tube(head, "Sourcil", [Vector3(side*0.070, 0.108, -0.271), Vector3(side*0.114, 0.120, -0.264),
			Vector3(side*0.156, 0.108, -0.249)], 0.013, HAIR)
		var cheek := ball_at(head, "Joue", Vector3(side*0.186, -0.104, -0.220),
			Vector3(0.060, 0.026, 0.0075), CHEEK)
		cheek.rotation.y = -side * 0.55
		for i in range(3):
			ball_at(cheek, "Rousseur", Vector3(side*(i-1)*0.29, 0.16 + ((i+1)%2)*0.30, -0.97),
				Vector3(0.060, 0.114, 0.24), "9b564a")
	ball_at(head, "Nez", Vector3(0, -0.080, -0.278), Vector3(0.045, 0.039, 0.041), "edb487")
	tube(head, "Sourire", [Vector3(-0.054, -0.160, -0.244), Vector3(-0.025, -0.177, -0.247),
		Vector3(0.012, -0.180, -0.246), Vector3(0.049, -0.161, -0.241)], 0.009, "713d39")
	hair_cap()
	# Trois mèches sculptées avec une direction commune, plutôt qu'une série de billes.
	lock([Vector3(-0.218, 0.115, -0.188), Vector3(-0.155, 0.222,-0.233),
		Vector3(-0.037, 0.267,-0.243), Vector3(0.102, 0.247,-0.234), Vector3(0.219, 0.231,-0.167)], 0.082, HAIR_LIGHT)
	lock([Vector3(-0.208, 0.110,-0.216), Vector3(-0.106, 0.162,-0.278),
		Vector3(0.015, 0.188,-0.288), Vector3(0.153, 0.227,-0.241), Vector3(0.206, 0.236,-0.182)], 0.066, HAIR)
	lock([Vector3(-0.26, 0.063,-0.161), Vector3(-0.252,0.135,-0.209),
		Vector3(-0.185,0.233,-0.207), Vector3(-0.094,0.269,-0.178)], 0.044, HAIR_LIGHT)
	# Une petite feuille en cuivre, signe distinctif sans chapeau ni logo.
	var pin := ball_at(head, "BarretteFeuille", Vector3(0.222, 0.159, -0.221),
		Vector3(0.032, 0.013, 0.010), GOLD)
	pin.rotation.z = 0.66
	pin.rotation.y = -0.4


func hair_cap() -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	const STEPS := 40
	const ROWS := 16
	var points := PackedVector3Array()
	for row in range(ROWS + 1):
		for i in range(STEPS):
			var a := i * TAU / STEPS
			var front := pow(maxf(cos(a), 0.0), 2.3)
			var fringe := 2.26 - 1.12*front + sin(a*3.0+0.2)*0.053
			var t := lerpf(0.007, fringe, float(row)/ROWS)
			var wave := 1.0 + 0.018*sin(a*7.0 + t*1.6) + 0.013*cos(a*3.0)
			points.append(Vector3(sin(a)*sin(t)*0.354*wave,
				cos(t)*0.321 + 0.020, -cos(a)*sin(t)*0.310*wave + 0.004))
	for row in range(ROWS):
		for i in range(STEPS):
			var next := (i+1)%STEPS
			var a := row*STEPS+i
			var b := row*STEPS+next
			var c := (row+1)*STEPS+i
			var d := (row+1)*STEPS+next
			face(mesh, points[a], points[c], points[b])
			face(mesh, points[b], points[c], points[d])
	mesh.index()
	mesh.generate_normals()
	part(head, "Coiffure", mesh.commit(), HAIR)


func lock(points: Array[Vector3], width: float, tint: String) -> void:
	var smooth := curve_points(points)
	var mat := SurfaceTool.new()
	mat.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := PackedVector3Array()
	for i in range(smooth.size()):
		var t := float(i)/(smooth.size()-1)
		var rad := width * (0.045 + 0.955 * pow(sin(t*PI), 0.70))
		var v := (smooth[mini(i+1,smooth.size()-1)] - smooth[maxi(i-1,0)]).normalized()
		var up := Vector3(-v.y,v.x,0).normalized()
		var forward := v.cross(up)
		for j in range(10):
			var a := j * TAU / 10.0
			rings.append(smooth[i] + up*cos(a)*rad + forward*sin(a)*rad*0.68)
	for i in range(smooth.size()-1):
		for j in range(10):
			var n := (j+1)%10
			face(mat,rings[i*10+j],rings[(i+1)*10+j],rings[i*10+n])
			face(mat,rings[i*10+n],rings[(i+1)*10+j],rings[(i+1)*10+n])
	mat.index()
	mat.generate_normals()
	part(head, "MecheSculptee", mat.commit(), tint)


func make_arm(side: int) -> void:
	var arm := pivot(self, "BrasG" if side < 0 else "BrasD", Vector3(side*0.199, 0.595, 0))
	arms.append(arm)
	var sleeve := ball_at(arm, "Manche", Vector3(side*0.059, -0.103, 0.014), Vector3(0.086, 0.145, 0.082), COAT)
	sleeve.rotation.z = side * 0.40
	var cuff := ball_at(arm, "Revers", Vector3(side*0.108, -0.177, -0.022),
		Vector3(0.073, 0.057, 0.065), COAT_SHADOW)
	cuff.rotation.z = side*0.32
	var hand: Node3D = get_node("LHand" if side < 0 else "RHand")
	hands.append(hand)
	hand_rest.append(hand.position)
	var skin := pivot(hand, "Peau", Vector3.ZERO)
	hand_skin.append(skin)
	ball_at(skin, "Main", Vector3.ZERO, Vector3(0.059, 0.067, 0.056), SKIN)
	ball_at(skin, "Pouce", Vector3(-side*0.028, 0.008, -0.032), Vector3(0.027, 0.039, 0.029), SKIN)


func make_boot(foot: Node3D, side: int) -> void:
	ball_at(foot, "Pantalon", Vector3(0, 0.045, 0.01), Vector3(0.100, 0.132, 0.101), PANTS)
	ball_at(foot, "Chaussette", Vector3(0, -0.065, 0), Vector3(0.083, 0.048, 0.080), IVORY)
	ball_at(foot, "Semelle", Vector3(0, -0.194, -0.035), Vector3(0.104, 0.026, 0.148), SOLE)
	ball_at(foot, "Bottine", Vector3(0, -0.148, -0.037), Vector3(0.101, 0.065, 0.141), LEATHER)
	ball_at(foot, "Tige", Vector3(0, -0.099, 0.019), Vector3(0.088, 0.066, 0.086), LEATHER)
	for i in range(2):
		tube(foot, "Lacet", [Vector3(-0.045, -0.106-i*0.009, -0.059-i*0.025),
			Vector3(0,-0.094-i*0.010,-0.061-i*0.026),
			Vector3(0.045,-0.105-i*0.009,-0.067-i*0.025)], 0.005, THREAD)
	ball_at(foot, "RenfortPointe", Vector3(side*0.007,-0.164,-0.123), Vector3(0.090,0.043,0.061), "72463c")


func pocket(side: int) -> void:
	var p := pivot(self, "PochePlaquee", Vector3(side*0.141, 0.435, -0.144))
	p.rotation.y = -side*0.62
	p.rotation.z = -side*0.09
	ball_at(p, "Toile", Vector3(0,-0.007,0), Vector3(0.063,0.059,0.020), COAT_SHADOW)
	tube(p, "BordPoche", [Vector3(-0.050,0.015,-0.013),Vector3(-0.040,-0.037,-0.017),
		Vector3(0,-0.054,-0.021),Vector3(0.040,-0.037,-0.017),Vector3(0.050,0.015,-0.013)],0.004,COAT_EDGE)
	for i in range(3):
		ball_at(p, "Surpiqure", Vector3((i-1)*0.029,0.019,-0.022), Vector3(0.009,0.003,0.004), THREAD)


func scarf() -> void:
	loft(self, "TourDeCou", [
		Vector3(0.625,0.130,0.104),Vector3(0.641,0.164,0.128),Vector3(0.671,0.179,0.138),
		Vector3(0.705,0.161,0.133),Vector3(0.735,0.120,0.103),Vector3(0.741,0.078,0.081)], MUSTARD)
	var flap := ball_at(self,"PointeFoulard",Vector3(0.058,0.599,-0.156),Vector3(0.043,0.106,0.026),MUSTARD)
	flap.rotation.z = 0.30
	ball_at(self,"NoeudFoulard",Vector3(0.077,0.659,-0.139),Vector3(0.061,0.043,0.042),"e3b857")
	for i in range(3):
		ball_at(self, "Frange", Vector3(0.007+i*0.014,0.509+i*0.004,-0.157),
			Vector3(0.006,0.018,0.005),THREAD)


func backpack() -> void:
	ball_at(self, "Sac", Vector3(0,0.487,0.184), Vector3(0.188,0.171,0.116), CANVAS)
	ball_at(self, "FondSac", Vector3(0,0.396,0.201), Vector3(0.181,0.080,0.112), "305253")
	ball_at(self, "Rabat", Vector3(0,0.544,0.248), Vector3(0.178,0.089,0.081), CANVAS_LIGHT)
	ball_at(self, "Fermoir", Vector3(0,0.494,0.327), Vector3(0.025,0.025,0.013), GOLD)
	tube(self, "BordRabat", [Vector3(-0.146,0.533,0.285),Vector3(-0.102,0.492,0.306),
		Vector3(0,0.477,0.319),Vector3(0.102,0.492,0.306),Vector3(0.146,0.533,0.285)],0.006,THREAD)
	for side: int in [-1,1]:
		var x := side * 0.139
		tube(self,"Sangle",[Vector3(x,0.518,0.228),Vector3(x,0.612,0.145),
			Vector3(x*0.94,0.661,0.048),Vector3(x*0.95,0.654,-0.103),
			Vector3(x*1.15,0.565,-0.137),Vector3(x*1.28,0.479,-0.139)],
			0.016,LEATHER)
	tube(self, "Anse", [Vector3(-0.052,0.635,0.196),Vector3(-0.048,0.682,0.198),
		Vector3(0.048,0.682,0.198),Vector3(0.052,0.635,0.196)],0.009,LEATHER)


func loft(parent: Node3D, label: String, rings: Array[Vector3], tint: String) -> void:
	const N := 36
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := PackedVector3Array()
	for r in rings:
		for i in range(N):
			var t := i*TAU/N
			points.append(Vector3(sin(t)*r.y,r.x,-cos(t)*r.z))
	for i in range(rings.size()-1):
		for j in range(N):
			var n := (j+1)%N
			face(mesh,points[i*N+j],points[i*N+n],points[(i+1)*N+j])
			face(mesh,points[i*N+n],points[(i+1)*N+n],points[(i+1)*N+j])
	mesh.index()
	mesh.generate_normals()
	part(parent,label,mesh.commit(),tint)


func tube(parent: Node3D, label: String, points: Array[Vector3], radius: float, tint: String) -> void:
	# Eight-sided continuous seam that follows its control points.
	var baked := curve_points(points)
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := PackedVector3Array()
	for i in range(baked.size()):
		var d := (baked[mini(i+1,baked.size()-1)]-baked[maxi(i-1,0)]).normalized()
		var u := d.cross(Vector3.UP).normalized()
		if u.length_squared() < 0.1: u = d.cross(Vector3.RIGHT).normalized()
		for j in range(8):
			ring.append(baked[i]+u.rotated(d,j*TAU/8)*radius)
	for i in range(baked.size()-1):
		for j in range(8):
			var k := (j+1)%8
			face(mesh,ring[i*8+j],ring[(i+1)*8+j],ring[i*8+k])
			face(mesh,ring[i*8+k],ring[(i+1)*8+j],ring[(i+1)*8+k])
	mesh.index()
	mesh.generate_normals()
	part(parent,label,mesh.commit(),tint)


func curve_points(points: Array[Vector3]) -> PackedVector3Array:
	var curve := Curve3D.new()
	curve.bake_interval = 0.017
	for i in range(points.size()):
		var tangent := (points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)])*0.18
		curve.add_point(points[i],-tangent,tangent)
	return curve.get_baked_points()


func face(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	mesh.add_vertex(a)
	mesh.add_vertex(b)
	mesh.add_vertex(c)


func pivot(parent: Node3D, label: String, p: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = label
	node.position = p
	parent.add_child(node)
	return node


func ball_at(parent: Node3D, label: String, p: Vector3, radii: Vector3, tint: String) -> MeshInstance3D:
	var node := part(parent, label, ball, tint)
	node.position = p
	node.scale = radii
	return node


func part(parent: Node3D, label: String, mesh: Mesh, tint: String) -> MeshInstance3D:
	if not inks.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		mat.roughness = 0.88
		# Cull disabled for the open rims in the stitched cloth shells.
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		inks[tint] = mat
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = inks[tint]
	parent.add_child(node)
	return node
