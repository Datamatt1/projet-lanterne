extends SceneTree
# Automated visual contracts. No player profile is loaded in the SceneTree recipe.
var passed := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func frames(total: int) -> void:
	for i in range(total):
		await physics_frame
		await process_frame

func run() -> void:
	var scene := (load("res://levels/home/first_evening.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	await frames(9)
	var player := scene.get_node("Player") as LanternePlayer
	var model := player.silhouette
	var collider := player.get_node("Collider") as CollisionShape3D
	var capsule := collider.shape as CapsuleShape3D
	check(is_equal_approx(capsule.height, 0.98) and is_equal_approx(capsule.radius, 0.25)
		and is_equal_approx(collider.position.y, 0.49), "capsule de production intacte")
	check(model.has_node("Portrait") and model.has_node("Sac") and model.has_node("BrasD"), "visage, sac et bras intégrés")
	check(player.left_foot.has_node("Bottine") and player.right_foot.has_node("Bottine"), "les bottines suivent leurs pivots")
	var eyes: Array[Node3D] = model.get("eyes")
	check(eyes.size() == 2 and eyes[0].has_node("Pupille") and eyes[1].has_node("Reflet"), "visage et regards au complet")
	var start := player.global_position
	Input.action_press("lanterne_left")
	await frames(7)
	var arm_moved := absf(model.get_node("BrasG").rotation.x) > 0.02
	var foot_moved := absf(player.left_foot.rotation.x) > 0.05
	await frames(6)
	Input.action_release("lanterne_left")
	check(player.global_position.distance_to(start) > 0.22, "déplacement réel par InputMap")
	check(arm_moved and foot_moved, "bras et pieds animés pendant la marche")
	await frames(40)
	check(absf(player.left_foot.rotation.x) < 0.025, "retour visuel à la pose de repos")
	model.set("clock", 3.64)
	model.call("_process", 0.0)
	check(eyes[0].scale.y < 0.3 and eyes[1].scale.y < 0.3, "clignement synchronisé")
	model.set("clock", 4.0)
	model.call("_process", 0.0)
	check(is_equal_approx(eyes[0].scale.y, 1.0), "yeux rouverts")
	var axe: Node3D = model.get_node("EquippedStoneAxe")
	check(axe.get_parent() == model and axe.position.is_equal_approx(Vector3(0.35,0.39,-0.07)),
		"ancrage de hache inchangé")
	axe.show()
	var arm := model.get_node("BrasD") as Node3D
	arm.rotation.x = 0.4
	model.call("_process",0.15)
	check(absf(arm.rotation.x) < 0.04, "main droite stabilisée en portant l’outil")
	var hand := model.get_node("RHand") as Node3D
	var rest_hand := hand.position
	hand.position += Vector3(-0.04, 0.21, -0.13)
	model.call("_process", 0.15)
	check(hand.get_parent() == model and hand.position.distance_to(rest_hand) > 0.19
		and hand.get_node("Peau").position.is_zero_approx(), "repère et peau suivent la pose de pêche")
	check(model.find_children("*","CollisionObject3D",true,false).is_empty(), "les accessoires sont uniquement visuels")
	print("LANTERNE_ECLAIREUR %d/%d" % [passed, checks])
	quit(0 if passed == checks else 1)

func check(ok: bool, label: String) -> void:
	checks += 1
	if ok: passed += 1
	print(("PASS " if ok else "FAIL ") + label)
