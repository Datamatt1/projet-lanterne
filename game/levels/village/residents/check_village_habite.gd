extends "res://levels/home/river/check_river_bank.gd"
const Residents := preload("res://levels/village/residents/habitants_village.gd")

func make_fixture(idx: int) -> Node3D:
	var actor := Node3D.new()
	var shape := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = 1.05
	shape.mesh = capsule
	shape.position.y = .53
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.from_hsv(float(idx)/24.0,.38,.72)
	shape.material_override = material
	actor.add_child(shape)
	var a := AnimationPlayer.new()
	a.name = "AnimationPlayer"
	var clips := AnimationLibrary.new()
	for clip in [&"Idle",&"Walk",&"Run",&"Wave"]:
		var anim := Animation.new()
		anim.length = 1.0
		clips.add_animation(clip, anim)
	a.add_animation_library(&"", clips)
	actor.add_child(a)
	return actor

func run() -> void:
	var home := load("res://levels/home/first_evening.tscn").instantiate() as Node3D
	root.add_child(home)
	player = home.get_node("Player")
	rig = home.get_node("OrbitCamera")
	var bank = home.get_node("RiverTransit")
	var transit = bank.village_transit
	var forage: LanterneForageSession = home.get_node("Forage")
	var fixture_mode := "--sans-modeles" not in OS.get_cmdline_user_args()
	if fixture_mode and not Residents.assets_ready() and "--figurines" not in OS.get_cmdline_user_args():
		transit._resident_fixture_factory = make_fixture
		print("MODE silhouettes synthétiques (aucun modèle privé nécessaire)")
	elif fixture_mode:
		print("MODE figurines publiques" if not Residents.assets_ready() else "MODE modèles locaux (jamais en CI publique)")
	await frames(9)
	verify(not home.has_node("HomeProfile"), "profil réel désactivé")
	var isolated := OS.get_environment("LANTERNE_TEST_PROFILE_DIR").simplify_path()
	if not isolated.is_absolute_path() or not isolated.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(isolated):
		quit(2)
		return
	var profile: Node = home.enable_profile(isolated)
	verify(await walk(Vector3(3.35,.02,.75),220) and await walk(Vector3(4.10,0,.62),230)
		and await walk(bank.entrance.global_position + Vector3(-.25,0,0),260), "départ à pied de la parcelle")
	await tap()
	verify(bank.on_bank, "F vers la Berge")
	verify(not bank.foyer_return_hint.visible, "pas de guidage retour pendant le trajet aller")
	var origin: Vector3 = bank.river.global_position
	for point: Vector3 in [Vector3(-3.55,0,1.65), Vector3(3.4,0,1.65), Vector3(7.7,0,1.63), Vector3(8.35,0,1.64)]:
		verify(await walk(origin + point,320), "franchissement physique %s" % point)
	await shot("entree-village-berge.png")
	await tap()
	verify(transit.active, "F vers le village")
	if not transit.active:
		quit(1)
		return
	if not fixture_mode:
		verify(is_instance_valid(transit.inhabitants) and transit.inhabitants.actors.size() == 24
			and transit.inhabitants.actors.has("mina") and transit.inhabitants.actors.has("tao"),
			"sans modèles privés : les 24 habitants et la quête sont présents")
		verify(profile.pli_state() == "a_proposer" and profile.snapshot().version == 1, "sans pack : aucun déblocage/migration")
		player.global_position = transit.village.get_node("Markers/Exit").global_position
		await frames(9)
		await tap()
		verify(not transit.active and bank.on_bank and not bank.foyer_return_hint.visible, "sans pack : retour Berge inchangé et sans indice")
		print("LANTERNE_SANS_MODELES %d/%d" % [passed, passed+failed])
		quit(0 if failed == 0 else 1)
		return
	var village: Node3D = transit.village
	var q := village.global_position
	var library := village.get_node("Markers/Library") as Marker3D
	var exit := village.get_node("Markers/Exit") as Marker3D
	var residents: Node3D = transit.inhabitants
	verify(residents.actors.size() == 24, "24 habitants instanciés par le vrai passage")
	var tao: Node3D = residents.actors.tao
	var mina: Node3D = residents.actors.mina
	var ui: CanvasLayer = residents.ui
	await check_paths(village, residents)
	verify(ui.journal.text.is_empty(), "pas d’indice avant d’accepter le pli")
	verify(animate(tao, &"Idle") and animate(mina, &"Idle"), "acteurs de Tao et Mina, animation Idle")
	var fallthrough := [0]
	forage.empty_interact_requested.connect(func(): fallthrough[0] += 1)
	verify(await walk(q + Vector3(2,0,7),380) and await walk(q + Vector3(3.55,0,3),320)
		and await walk(tao.global_position + Vector3(-.2,0,-.8),260) and player.is_on_floor(), "boîte atteinte à pied sans téléportation")
	await tap()
	verify(ui.speaker_id == "tao" and transit.active and fallthrough[0] == 0, "F ouvre seulement le dialogue de Tao")
	await shot("tao-et-dialogue.png")
	animate(tao, &"Wave")
	verify(root.gui_get_focus_owner() == ui.accept and ui.accept.text == "Accepter la quête", "Tao : la quête est sélectionnée à l’ouverture")
	await tap_key(KEY_TAB)
	verify(root.gui_get_focus_owner() == ui._close_button, "Tab sélectionne le refus")
	await tap_key(KEY_ENTER)
	verify(not ui.panel.visible and not player.controls_suspended and profile.pli_state() == "a_proposer",
		"refus au clavier : aucun changement de profil et marche rendue")
	await tap()
	await tap_key(KEY_ENTER)
	verify(profile.pli_state() == "confie" and forage.inventory.count(forage.Ledger.Storage.BAG, &"wood") == 0,
		"le pli est confié par Entrée, aucun crédit")
	verify(root.gui_get_focus_owner() == ui._close_button, "après acceptation, focus transféré à Fermer")
	await tap_key(KEY_ESCAPE)
	verify(not ui.panel.visible and not player.controls_suspended, "Échap referme et rend les commandes")
	await check_mina_journal(residents, profile)
	for point: Vector3 in [Vector3(3.55,0,3), Vector3(3.55,0,-4), Vector3(3.55,0,-8), Vector3(7,0,-8)]:
		verify(await walk(q + point,450), "chemin de la bibliothèque %s" % point)
	verify(await walk(library.global_position,340) and player.is_on_floor(), "bibliothèque atteinte à pied")
	await tap()
	verify(ui.speaker_id == "mina" and transit.active and fallthrough[0] == 0, "F ouvre seulement le dialogue de Mina")
	animate(mina, &"Wave")
	verify(root.gui_get_focus_owner() == ui.accept and ui.accept.text == "Remettre la lettre", "Mina : Remettre la lettre sélectionné")
	var filled := forage.inventory.exchange({}, {&"stone": 240})
	await tap_key(KEY_ENTER)
	verify(filled and profile.pli_state() == "confie" and ui.journal.text.contains("près de la bibliothèque")
		and ui.body.text.contains("Ton sac est plein"), "sac plein : le pli et l’indice restent")
	verify(root.gui_get_focus_owner() == ui.accept, "sac plein : remise toujours sélectionnée")
	verify(forage.inventory.exchange({&"stone": 20}, {}), "une place libérée pour la récompense")
	await tap_key(KEY_ENTER)
	verify(ui.panel.visible and root.gui_get_focus_owner() == ui._close_button, "après remise, focus transféré à Fermer")
	await tap_key(KEY_ENTER)
	verify(not ui.panel.visible and not player.controls_suspended and profile.pli_state() == "livre"
		and forage.inventory.count(forage.Ledger.Storage.BAG, &"wood") == 1, "remise unique puis fermeture au clavier")
	verify(ui.journal.text.contains("chemin de la Berge, au sud du village"), "le journal indique la sortie après la remise")
	await shot("91-01-journal-retour-village.png")
	var received: bool = ui.journal.text.ends_with("Balise : regarde près de la porte du foyer.")
	var saved_return: Dictionary = profile.store.load_profile()
	verify(received and not ui.journal.text.contains("Mina") and saved_return.status == "main"
		and ui.bind_progress(residents._commit, {"id": "pli_du_soir", "state": saved_return.profile.pli_du_soir})
		and ui.journal.text.ends_with("Balise : regarde près de la porte du foyer."),
		"indice du foyer après fermeture et rechargement du pli livré")
	for point: Vector3 in [Vector3(7,0,-8), Vector3(3.55,0,-8), Vector3(3.55,0,-4), Vector3(3.55,0,3), Vector3(2,0,7)]:
		verify(await walk(q + point,500), "retour à pied %s" % point)
	# Chevauchement forcé pour éprouver l'arbitrage, pas un emplacement de livraison.
	ui.set_physics_process(false)
	tao.global_position = exit.global_position
	verify(await walk(exit.global_position,360) and transit.can_cross(), "sortie à portée comme le PNJ de contrôle")
	await tap()
	verify(not transit.active and not ui.visible and ui.speaker_id.is_empty() and fallthrough[0] == 1, "en chevauchement F ne déclenche que le passage")
	verify(forage.inventory.count(forage.Ledger.Storage.BAG, &"wood") == 1, "sortie sans crédit supplémentaire")
	var persisted: Dictionary = profile.store.load_profile()
	verify(persisted.status == "main" and persisted.profile.pli_du_soir == "livre"
		and forage.inventory.count(forage.Ledger.Storage.BAG, &"wood") == 1,
		"dialogue F : suivi et récompense écrits ensemble")
	verify(bank.foyer_return_hint.visible and bank.foyer_return_hint.text.contains("panneau « Parcelle »"), "sur la berge : rappel du pont et du panneau Parcelle")
	await shot("91-02-rappel-pont.png")
	for point: Vector3 in [Vector3(3.38,0,1.65), Vector3(-3.52,0,1.65), Vector3(-5.1,0,2.8)]:
		verify(await walk(origin + point, 320), "retour à pied par le pont : %s" % point)
	verify(await walk(bank.river.return_marker.global_position, 320) and bank.prompt.visible, "panneau Parcelle rejoint depuis le pont")
	await tap()
	verify(not bank.on_bank and not bank.foyer_return_hint.visible, "rappel retiré au retour sur la parcelle")
	var decor := home.get_node("Decoration")
	verify(decor.facade_balise.balise_visible(), "la balise est allumée au retour sur la parcelle")
	clear_move()
	print("LANTERNE_CARTE_DIALOGUE %d/%d" % [passed, passed+failed])
	quit(0 if failed == 0 else 1)


func check_mina_journal(residents: Node3D, profile: Node) -> void:
	var ui: CanvasLayer = residents.ui
	var old_minute: float = ui.minute
	var stored: Dictionary = profile.store.load_profile()
	verify(stored.status == "main" and stored.profile.pli_du_soir == "confie"
		and ui.bind_progress(residents._commit, {"id": "pli_du_soir", "state": stored.profile.pli_du_soir})
		and ui.journal.text.ends_with("Mina est près de la bibliothèque."), "le pli restauré réaffiche l’indice de la bibliothèque")
	var offset: float = ui.roster.mina.offset
	ui.minute = 1080.0 + offset + 10.0
	await frames(2)
	verify(ui.journal.text.ends_with("Mina se dirige vers la place."), "en trajet : prochain repère, et non le départ")
	ui.minute = 1080.0 + offset + ui.rules.TRAVEL + 1.0
	await frames(2)
	verify(ui.journal.text.ends_with("Mina est sur la place."), "à l’arrêt sur la place")
	ui.minute = 360.0 + offset + 10.0
	await frames(2)
	verify(ui.journal.text.ends_with("Mina se dirige vers la bibliothèque."), "le lendemain, retour vers la bibliothèque")
	var mina: Node3D = residents.actors.mina
	residents.actors.erase("mina")
	await frames(2)
	verify(ui.journal.text == ui.PLI_OBJECTIVE, "sans Mina : objectif sans indice trompeur")
	residents.actors["mina"] = mina
	ui.minute = old_minute
	await frames(2)


func animate(actor: Node3D, clip: StringName) -> bool:
	var a := actor.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if a == null or not a.has_animation(clip):
		return false
	if clip == &"Idle":
		a.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	a.play(clip, 0.15)
	a.advance(0.25)
	return true

func check_paths(village: Node3D, residents: Node3D) -> void:
	var shape := SphereShape3D.new()
	shape.radius = .39
	var probe := PhysicsShapeQueryParameters3D.new()
	probe.shape = shape
	probe.exclude = [player.get_rid()]
	var space := village.get_world_3d().direct_space_state
	var misses := []
	for link: Array in residents.paths.LINKS:
		var a: Vector3 = residents.paths.spot(link[0])
		var b: Vector3 = residents.paths.spot(link[1])
		for i: int in range(ceili(a.distance_to(b)/.2)+1):
			var q: Vector3 = a.lerp(b,clampf(i*.2/a.distance_to(b),0.0,1.0))
			probe.transform.origin = q + Vector3.UP*.67
			if not space.intersect_shape(probe,1).is_empty():
				misses.append([link,village.to_local(q)])
				break
	verify(misses.is_empty(), "graphe exempt d’obstacles : %s" % [misses])
	var ui: CanvasLayer = residents.ui
	var old: float = ui.minute
	var changed := 0
	var townsfolk: Dictionary = residents.actors
	for id: String in townsfolk:
		var rec: Dictionary = ui.roster[id]
		var sample_time: float = 724.0 + rec.offset + 10.0
		var status: Dictionary = ui.rules.whereabouts(rec,sample_time)
		if status.from == status.to:
			continue
		var before: Vector3 = ui._target(id,ui.rules.whereabouts(rec,sample_time))
		var next: Vector3 = ui._target(id,ui.rules.whereabouts(rec,sample_time+2))
		if before.distance_to(next) > .005:
			changed += 1
	verify(changed >= 19, "horaires déclenchent un déplacement sur chemin individuel")
	var before_tao: Vector3 = townsfolk.tao.global_position
	ui.minute = 754.0 + ui.roster.tao.offset
	var sample := Vector3.ZERO
	for i: int in 10:
		await physics_frame
		sample = townsfolk.tao.global_position
	var motion: AnimationPlayer = ui.motion.tao
	verify(sample.distance_to(before_tao) > .01 and motion.current_animation == &"Walk", "Tao avance en jouant Walk")
	ui.minute = old
	await frames(9)


func tap_key(key: Key) -> void:
	for held in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = held
		Input.parse_input_event(event)
		await frames(3)
