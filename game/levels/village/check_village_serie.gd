extends "res://levels/home/river/check_river_bank.gd"

const VOYAGES := 10

# Recette J1 : pas de repositionnement ni de profil réel.
func run() -> void:
	var home := load("res://levels/home/first_evening.tscn").instantiate() as Node3D
	root.add_child(home)
	player = home.get_node("Player")
	rig = home.get_node("OrbitCamera")
	var bank = home.get_node("RiverTransit")
	var transit = bank.village_transit
	var forage: LanterneForageSession = home.get_node("Forage")
	forage.set_stock(Vector2i(12, 4))
	var joueur := player.get_instance_id()
	var camera := rig.camera.get_instance_id()
	var stock := forage.get_instance_id()
	var village: Node3D
	var passages := 0
	await frames(9)

	verify(await walk(Vector3(3.35, 0.02, 0.75), 220) and await walk(Vector3(4.10, 0, 0.62), 230), "départ à pied de la parcelle")
	verify(not home.has_node("HomeProfile"), "pas de profil réel")
	for i: int in range(VOYAGES):
		var num := i + 1
		var avant := failed
		rig.yaw_goal = 0.17 if i % 2 == 0 else -0.28
		rig.size_goal = 9.5 if i % 2 == 0 else 11.4
		var home_yaw := rig.yaw_goal
		var home_zoom := rig.size_goal
		await frames(9)
		verify(await walk(bank.entrance.global_position + Vector3(-0.25, 0, 0), 260), "%d · rejoint le relais de la parcelle" % num)
		await tap()
		verify(bank.on_bank and not transit.active, "%d · F vers la Berge" % num)
		if not bank.on_bank:
			break
		var origin: Vector3 = bank.river.global_position
		var franchi := true
		for point: Vector3 in [Vector3(-3.55,0,1.65), Vector3(3.40,0,1.65), Vector3(7.7,0,1.63), Vector3(8.35,0,1.64)]:
			franchi = (await walk(origin + point, 320)) and franchi
		verify(franchi and transit.prompt.visible and player.is_on_floor(), "%d · pont et relais du Village accessibles" % num)
		rig.yaw_goal = -0.28 if i % 2 == 0 else 0.24
		rig.size_goal = 11.4 if i % 2 == 0 else 10.1
		var bank_yaw := rig.yaw_goal
		var bank_zoom := rig.size_goal
		await frames(9)
		await tap()
		verify(transit.active and not bank.river.visible, "%d · F ouvre le Village" % num)
		if not transit.active:
			break
		if i == 0:
			village = transit.village
		verify(village == transit.village and village.player == null and village.cam == null, "%d · la même scène, sans caméra ni joueur dupliqués" % num)
		await tap()
		verify(transit.active and not transit.prompt.visible, "%d · pas de rebond à l’arrivée au Village" % num)
		var q: Vector3 = village.global_position
		verify(await walk(q + Vector3(2,0,7), 380), "%d · accès au marché" % num)
		if i == 0 or i == VOYAGES - 1:
			var boite := village.get_node_or_null("Markers/Mailbox") as Marker3D
			var bibliotheque := village.get_node_or_null("Markers/Library") as Marker3D
			verify(boite != null and bibliotheque != null, "%d · les deux repères de la première interaction sont présents" % num)
			if boite == null or bibliotheque == null:
				break
			verify(await walk(q + Vector3(3.55,0,3), 320) and await walk(boite.global_position, 260) and player.is_on_floor(), "%d · boîte aux lettres atteinte à pied" % num)
			verify(await walk(q + Vector3(3.55,0,3), 320) and await walk(q + Vector3(3.55,0,-4), 450) and await walk(q + Vector3(3.55,0,-8), 340) and await walk(q + Vector3(7,0,-8), 320) and await walk(bibliotheque.global_position, 340) and player.is_on_floor(), "%d · bibliothèque atteinte à pied depuis la boîte" % num)
			verify(not transit.prompt.visible, "%d · aucune interaction de sortie devant la bibliothèque" % num)
			verify(await walk(q + Vector3(7,0,-8), 340) and await walk(q + Vector3(3.55,0,-8), 320) and await walk(q + Vector3(3.55,0,-4), 340) and await walk(q + Vector3(3.55,0,3), 500) and await walk(q + Vector3(2,0,7), 350), "%d · retour au marché depuis la bibliothèque" % num)
		verify(await walk(q + Vector3(2,0,20), 360) and transit.prompt.visible, "%d · retour à la sortie" % num)
		await tap()
		verify(not transit.active and bank.river.visible and not village.visible, "%d · F rend la Berge" % num)
		if transit.active:
			break
		verify(is_equal_approx(rig.yaw_goal, bank_yaw) and is_equal_approx(rig.size_goal, bank_zoom), "%d · retrouve le cadrage de la Berge" % num)
		await tap()
		verify(not transit.active, "%d · pas de rebond à la sortie du Village" % num)
		var retour := true
		for point: Vector3 in [Vector3(7.7,0,1.64), Vector3(3.38,0,1.65), Vector3(-3.52,0,1.65), Vector3(-5.1,0,2.8)]:
			retour = (await walk(origin + point, 320)) and retour
		verify(retour and await walk(bank.river.return_marker.global_position, 260), "%d · retraverse le pont et rejoint le retour" % num)
		await tap()
		verify(not bank.on_bank and not transit.active, "%d · F rend la parcelle" % num)
		if bank.on_bank:
			break
		verify(is_zero_approx(angle_difference(rig.yaw_goal, home_yaw)) and is_equal_approx(rig.size_goal, home_zoom), "%d · retrouve le cadrage de la parcelle" % num)
		verify(player.get_instance_id() == joueur and rig.camera.get_instance_id() == camera and forage.get_instance_id() == stock and forage.wood == 12 and forage.stone == 4, "%d · joueur, caméra et stock intacts" % num)
		await tap()
		verify(not bank.on_bank, "%d · pas de rebond sur la parcelle" % num)
		if failed != avant:
			break
		passages += 1
	clear_move()
	print("LANTERNE_VILLAGE_SERIE %d/%d (%d contrôles, %d échecs)" % [passages, VOYAGES, passed + failed, failed])
	var ok := passages == VOYAGES and failed == 0
	if ok:
		print("LANTERNE_VILLAGE_SERIE_OK 10/10")
	quit(0 if ok else 1)

