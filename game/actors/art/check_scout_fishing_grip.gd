extends SceneTree
## Recette sur la vraie parcelle et la berge : inspecte le centre de la poignée en fin de trame.
const PALM_R := Vector3(-0.0064, 0.04, -0.055)
var total := 0
var passed := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	total += 1
	passed += int(ok)
	print("PASS " if ok else "FAIL ", label)

func run() -> void:
	var game := (load("res://levels/home/first_evening.tscn") as PackedScene).instantiate()
	root.add_child(game)
	for i in range(12):
		await physics_frame
	var player := game.get_node("Player") as LanternePlayer
	var forage := game.get_node("Forage") as LanterneForageSession
	var fish = game.get_node("FishingSpot")
	var river = fish.transit
	var skeleton := player.silhouette.get_node("Scout/Saules/Skeleton3D") as Skeleton3D
	var bone := skeleton.find_bone(&"ElbowR")
	forage.inventory.exchange({}, {&"rod": 1})
	player.global_position = river.entrance.global_position
	river.cross()
	player.global_position = fish.marker.global_position
	player.set_physics_process(false)
	fish.set_physics_process(false)
	fish.interact()
	check(fish.cast.phase == fish.Cast.Phase.WAITING, "lancer depuis la berge jouable")
	var worst_error := 0.0
	var max_target_gap := 0.0
	var worst_line := 0.0
	var samples := 0
	for i in range(50):
		fish._physics_process(1.0 / 60)
		await process_frame
		await process_frame
		if not fish.active_rod.visible:
			continue
		var rod := fish.active_rod as Node3D
		var palm := skeleton.to_global(skeleton.get_bone_global_pose(bone) * PALM_R)
		worst_error = maxf(worst_error, rod.to_global(Vector3.UP * .14).distance_to(palm))
		max_target_gap = maxf(max_target_gap, palm.distance_to(fish.right_hand.global_position))
		var flex := (rod.get_child(1) as Node3D).rotation.z
		var tip := rod.position + rod.basis.y * 1.35 - rod.basis.x * flex * .45
		var expected: Vector3 = (tip + fish.float_body.position) * .5
		worst_line = maxf(worst_line, expected.distance_to(fish.line.position))
		samples += 1
	check(samples >= 48, "trames de la préparation, du sommet et du lâcher")
	check(max_target_gap > .045, "passe par une pose hors de portée, cause du défaut")
	check(worst_error < .0005, "la poignée reste dans la paume pendant tout le lancer")
	check(worst_line < .0005, "la ligne rejoint la pointe après mise à jour visuelle")
	print("LANTERNE_PRISE %d/%d (%d trames, erreur max %.3f mm, écart cible max %.1f mm)" %
		[passed, total, samples, worst_error * 1000.0, max_target_gap * 1000.0])
	quit(0 if passed == total else 1)
