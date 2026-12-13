extends SceneTree

const Recipe = preload("res://levels/home/craft/axe_recipe.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	var recipe = Recipe.new()
	check(not recipe.set_axe_equipped(true), "pas de hache avant la fabrication")
	check(recipe.craft(1, 1) == Vector2i(1, 1) and not recipe.crafted, "bois insuffisant : aucun débit")
	check(recipe.craft(2, 0) == Vector2i(2, 0) and not recipe.crafted, "pierre insuffisante : aucun débit")
	check(recipe.craft(2, 1) == Vector2i.ZERO and recipe.crafted, "recette 2 bois et 1 pierre")
	check(recipe.craft(3, 2) == Vector2i(3, 2), "pas de deuxième débit ni de doublon")
	check(recipe.set_axe_equipped(true) and recipe.equipped, "équipement après fabrication")
	check(recipe.set_axe_equipped(false) and not recipe.equipped, "déséquipement")
	check(not Recipe.new().crafted, "nouvelle session sans hache")
	print("AXE_RECIPE %d/%d" % [passed, passed + failed])
	quit(0 if failed == 0 else 1)

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1