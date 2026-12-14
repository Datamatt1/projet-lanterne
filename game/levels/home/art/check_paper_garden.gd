extends SceneTree
## Recette de structure de la couche visuelle. Le rendu est vérifié séparément.
var passed := 0
var checks := 0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var main := (load("res://levels/home/first_evening.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await process_frame
	var art: Node3D = main.get_node("PaperGarden")
	check(art.get_child_count() == 4, "trois sentiers et un herbier")
	check(art.find_children("*", "CollisionObject3D", true, false).is_empty(), "pas de collision décorative")
	check(not main.get_node("Plot/Terrain/Tuft00").visible, "ancienne pastille masquée")
	check(not main.get_node("Plot/Paths/MainChalk00").visible, "ancien sentier masqué")
	check(main.get_node("EastTrail/TrailEnd").position.is_equal_approx(Vector3(6.56, 0, 1.35)), "sortie est inchangée")
	var field: MeshInstance3D = main.get_node("Plot/Terrain/Field")
	var meadow: MeshInstance3D = main.get_node("MeadowEdges/Ground")
	check(field.material_override != null and field.material_override == meadow.material_override,
		"même matière continue sur le sol et le pré")
	var house: Node3D = main.get_node("Plot/House")
	check(house.has_node("FrontWindow/Jardiniere") and house.has_node("GardenWindow/Jardiniere"), "les deux jardinières")
	check(house.has_node("TiledRoof/ArdoisesDecoupees"), "ardoises dans la scène jouable")
	check(not main.get_node("Plot/Grove/PaperTree08/Crown0").visible, "ancien feuillage masqué")
	check(main.has_node("Plot/Grove/PaperTree08/FeuillesPliees"), "saule de décor redessiné")
	var session = main.get_node("WoodcutSession")
	var living = session.trees[0]
	check(living.crown.has_node("FeuillesPliees"), "feuillage lié au pivot d’abattage")
	living.restore_stump()
	check(not living.crown.visible and living.collision.shape.height < 0.4,
		"plus de feuillage sur une souche rechargée")
	print("LANTERNE_ART %d/%d" % [passed, checks])
	quit(0 if passed == checks else 1)


func check(condition: bool, label: String) -> void:
	checks += 1
	if condition:
		passed += 1
	print(("PASS " if condition else "FAIL ") + label)
