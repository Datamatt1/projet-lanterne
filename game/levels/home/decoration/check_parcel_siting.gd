extends SceneTree
const Siting = preload("res://levels/home/decoration/parcel_siting.gd")
const Rules = preload("res://levels/home/decoration/pose_preview.gd")
var passed := 0
var checked := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var home := load("res://levels/home/first_evening.tscn").instantiate() as Node3D
	root.add_child(home)
	await physics_frame
	await physics_frame
	var siting = Siting.new(home)
	var door: Vector3 = home.get_node("CottageTransit").return_point
	var bench: Vector3 = home.get_node("Plot/Accessories/Workbench").global_position
	var east: Vector3 = home.get_node("EastTrail/TrailEnd").global_position
	var arrival: Vector3 = home.get_node("Plot/Markers/ArrivalFromVillage").global_position
	for at: Vector3 in [door, bench, east, arrival, Vector3(-2, 0, 0.85)]:
		for rotation in [false, true]:
			_expect(siting.inspect(at, rotation) == Rules.Result.PROTECTED, "passage protégé %s (%s)" % [at, rotation])
	_expect(siting.inspect(Vector3(7, 0, -4), false) == Rules.Result.OUTSIDE, "hors parcelle")
	_expect(siting.inspect(Vector3(-3.85, 0, -1.75), false) == Rules.Result.ROUTE_BLOCKED, "volume réel de la maison")
	_expect(siting.inspect(Vector3(5.25, 0, 2.62), false) == Rules.Result.ROUTE_BLOCKED, "collision avec le saule")
	_expect(siting.inspect(Vector3(3.5, 0, -2.75), false) == Rules.Result.PROTECTED, "garde le futur appentis libre")
	_expect(siting.inspect(Vector3(4, 0, 4), false) == Rules.Result.RESOURCE, "fibre visible : emprise protégée aussi")
	var free := Vector3(-2.0, 0, 3.02)
	_expect(siting.inspect(free, true) == Rules.Result.RESOURCE, "branche visible : pose refusée à la case du retour Windows")
	var forage: LanterneForageSession = home.get_node("Forage")
	forage.restore_collected(["home.wood.house"])
	_expect(siting.inspect(free, true) == Rules.Result.OK, "la même case se libère après collecte")
	_expect(siting.rules.preview.center == Vector2(-2.0, 3.0), "grille de 25 cm")
	var occupied := StaticBody3D.new()
	var obstacle := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.22, 0.40, 0.22)
	obstacle.shape = box
	obstacle.position.y = 0.32
	occupied.position = Vector3(-2.0, 0, 3.0)
	occupied.add_child(obstacle)
	home.add_child(occupied)
	await physics_frame
	await physics_frame
	_expect(not siting.rules.recheck(), "revalidation : obstacle arrivé après l’aperçu")
	_expect(siting.inspect(free, false) == Rules.Result.ROUTE_BLOCKED, "collision avec un objet placé")
	siting.replaced_body = occupied.get_rid()
	_expect(siting.inspect(free, false) == Rules.Result.OK, "seule la lanterne déplacée est exclue")
	_expect(siting.inspect(door, false) == Rules.Result.PROTECTED, "déplacement ne neutralise pas la protection")
	print("Parcelle / pose : %d/%d" % [passed, checked])
	quit(0 if checked == passed else 1)

func _expect(condition: bool, label: String) -> void:
	checked += 1
	if condition:
		passed += 1
	else:
		push_error(label)
