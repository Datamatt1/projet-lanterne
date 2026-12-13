extends SceneTree

const TreeProp = preload("res://levels/home/woodcut/tree_prop.gd")
var passed := 0
var failed := 0
var drops: Array = []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var tree := TreeProp.new()
	tree.tree_id = &"home.tree.test"
	root.add_child(tree)
	tree.felled.connect(func(id: StringName, amount: int): drops.append([id, amount]))
	check(tree.collision.shape != null and tree.crown.visible and tree.stump.visible, "arbre debout, souche et collision")
	check(tree.sound.stream.data.size() > 0, "son d’impact local disponible")
	check(not tree.strike(Vector3.ZERO, false, 0) and tree.hits == 0, "sans hache aucun coup")
	check(not tree.strike(Vector3(2, 0, 0), true, 0) and tree.hits == 0, "hors de portée aucun coup")
	check(tree.strike(Vector3(-0.8, 0, 0), true, 0) and tree.hits == 1, "premier impact")
	check(not tree.strike(Vector3.ZERO, true, 20) and tree.hits == 1, "double appui filtré")
	await create_timer(0.40).timeout
	check(tree.strike(Vector3(-0.8, 0, 0), true, 400) and drops.is_empty(), "deuxième coup sans récompense")
	await create_timer(0.40).timeout
	check(tree.strike(Vector3(-0.8, 0, 0), true, 800) and tree.falling, "troisième coup et animation")
	check(drops == [[&"home.tree.test", 3]], "butin unique de trois bois")
	check(not tree.strike(Vector3.ZERO, true, 1200) and drops.size() == 1, "arbre abattu non réutilisable")
	await create_timer(0.95).timeout
	check(not tree.falling and not tree.crown.visible and tree.stump.visible, "la souche persiste après la chute")
	check(is_equal_approx(tree.collision.shape.height, 0.34), "collision abaissée sur la souche")
	print("WOODCUT_ASSET %d/%d" % [passed, passed + failed])
	quit(0 if failed == 0 else 1)

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1