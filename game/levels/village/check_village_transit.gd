extends "res://levels/home/river/check_river_bank.gd"

func run() -> void:
	var home := load("res://levels/home/first_evening.tscn").instantiate() as Node3D
	root.add_child(home)
	player=home.get_node("Player")
	rig=home.get_node("OrbitCamera")
	var bank=home.get_node("RiverTransit")
	var transit=bank.village_transit
	var forage: LanterneForageSession=home.get_node("Forage")
	forage.set_stock(Vector2i(12,4))
	var same_id := player.get_instance_id()
	var cam_id := rig.camera.get_instance_id()
	await frames(9)
	verify(not transit.active and transit.village==null, "aucun chargement du village sur la parcelle")
	player.global_position=bank.entrance.global_position
	await frames(6)
	await tap()
	verify(bank.on_bank and not transit.active, "F mène toujours à la Berge depuis la parcelle")
	var origin: Vector3=bank.river.global_position
	for loc in [Vector3(-3.55,0,1.65),Vector3(3.40,0,1.65),Vector3(7.7,0,1.63),Vector3(8.35,0,1.64)]:
		verify(await walk(origin+loc,220), "marche jusqu’au relais de la Berge : %s" % loc)
	verify(transit.prompt.visible, "invite d’entrée affichée au bon endroit")
	rig.yaw_goal=-.28
	rig.size_goal=11.4
	await frames(12)
	await tap()
	verify(transit.active and bank.on_bank and not bank.river.visible, "F ouvre le village sans changer de partie")
	if not transit.active:
		quit(1)
		return
	var village: Node3D=transit.village
	verify(village.embedded and village.player==null and village.cam==null, "pas de personnage ni caméra en double")
	verify(rig.camera.get_instance_id()==cam_id and player.get_instance_id()==same_id, "identités joueur et caméra conservées")
	await tap()
	verify(transit.active and not transit.prompt.visible, "pas de rebond au point d’arrivée")
	var district: Vector3=village.global_position
	verify(await walk(district+Vector3(2,0,7),280), "entrée sud vers le marché")
	verify(await walk(district+Vector3(2,0,20),300) and transit.prompt.visible, "sortie accessible à pied et annoncée")
	await tap()
	verify(not transit.active and bank.river.visible and not village.visible, "F rend la Berge et cache le village")
	verify(is_equal_approx(rig.yaw_goal,-.28) and is_equal_approx(rig.size_goal,11.4),"angle et zoom de la Berge restaurés")
	verify(forage.wood==12 and forage.stone==4 and not home.has_node("HomeProfile"), "stock conservé, aucun profil ouvert")
	await tap()
	verify(not transit.active, "pas de rebond à la sortie du village")
	verify(await walk(origin+Vector3(8.35,0,1.64),160), "relais accessible au deuxième passage")
	await tap()
	verify(transit.active and transit.village==village, "le deuxième passage réutilise la même scène")
	print("LANTERNE_VILLAGE_TRANSIT %d/%d" % [passed, passed+failed])
	quit(0 if failed==0 else 1)
