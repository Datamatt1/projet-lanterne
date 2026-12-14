extends SceneTree
var total := 0
var valid := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	total += 1
	valid += int(ok)
	print("OK " if ok else "KO ", label)

func run() -> void:
	var scene := (load("res://levels/home/first_evening.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	for i in range(20):
		await physics_frame
	var player := scene.get_node("Player") as CharacterBody3D
	var model := player.get_node("Silhouette")
	var scout := model.get_node("Scout") as Node3D
	var rig := scout.get_node("Saules/Skeleton3D") as Skeleton3D
	var clips := scout.get_node("AnimationPlayer") as AnimationPlayer
	check(rig.get_bone_count() == 13, "squelette de l’archive")
	check((scout.basis * Vector3.BACK).is_equal_approx(Vector3.FORWARD), "modèle réorienté dans le sens du joueur")
	check(clips.current_animation == &"Idle", "repos au lancement")
	check(clips.has_animation(&"Wave"), "salut conservé dans le modèle")
	check(clips.get_animation(&"Walk").loop_mode == Animation.LOOP_LINEAR and clips.get_animation(&"Run").loop_mode == Animation.LOOP_LINEAR, "cycles sans arrêt en mouvement")
	var capsule := (player.get_node("Collider") as CollisionShape3D).shape as CapsuleShape3D
	check(is_equal_approx(capsule.height, 0.98) and is_equal_approx(capsule.radius, 0.25), "gabarit de collision inchangé")
	var right := model.get_node("RHand") as Node3D
	var left := model.get_node("LHand") as Node3D
	check(right.get_parent() == model and left.get_parent() == model, "repères stables pour la pêche")
	var pos := player.global_position
	Input.action_press(&"lanterne_forward")
	for i in range(28):
		await physics_frame
	check(player.global_position.distance_to(pos) > 0.5 and clips.current_animation == &"Run", "course pilotée par le déplacement")
	Input.action_release(&"lanterne_forward")
	for i in range(12):
		await physics_frame
	check(clips.current_animation == &"Idle", "retour au repos")
	var axe := model.get_node("EquippedStoneAxe") as Node3D
	var forage := scene.get_node("Forage") as LanterneForageSession
	var grip := Vector3(-0.0064, 0.04, -0.055)
	var elbow := rig.find_bone(&"ElbowR")
	forage.inventory.exchange({}, {&"axe": 1})
	forage.inventory.select_tool(&"axe")
	await process_frame
	await process_frame
	var palm := rig.to_global(rig.get_bone_global_pose(elbow) * grip)
	check(palm.distance_to(axe.global_position) < 0.008, "hache tenue dans la paume")
	forage.inventory.select_tool(&"")
	right.position += Vector3(-0.052, 0.24, -0.142)
	await process_frame
	await process_frame
	palm = rig.to_global(rig.get_bone_global_pose(elbow) * grip)
	check(palm.distance_to(right.global_position) < 0.03, "main droite alignée sur la canne en phase d’attente")
	right.position += Vector3(-0.028, 0.14, -0.091)
	await process_frame
	await process_frame
	palm = rig.to_global(rig.get_bone_global_pose(elbow) * grip)
	var shoulder := rig.to_global(rig.get_bone_global_pose(rig.find_bone(&"ArmR")).origin)
	check(palm.distance_to(shoulder) < 0.24 and palm.distance_to(shoulder) > 0.20, "bras non étiré si la pose de lancer dépasse sa portée")
	check(scout.find_children("*", "CollisionObject3D", true, false).is_empty(), "maillage sans nouvelle collision")
	print("%d/%d contrôles du modèle fourni" % [valid, total])
	quit(0 if valid == total else 1)
