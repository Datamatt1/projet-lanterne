extends SceneTree

var pass_count := 0
var total := 0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene := (load("res://levels/home/first_evening.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	await process_frame
	var props := scene.get_node("Plot/Accessories")
	var bench := props.get_node("Workbench")
	verify(bench.position.is_equal_approx(Vector3(3.35,0,-1.02)), "existing bench anchor preserved")
	verify(bench.get_node("WorkshopSign").visible and not bench.get_node("TopBoard0").visible, "nameplate remains and old prop is hidden")
	verify(bench.get_node("EtabliMenuisier").get_child_count() > 25, "artisan geometry exists")
	verify(bench.get_node("EtabliMenuisier").find_children("*", "CollisionObject3D", true, false).is_empty(), "bench detail cannot block gameplay")
	for l: String in ["DoorLantern","WorkshopLantern","ExitLantern"]:
		var item := props.get_node(l)
		verify(item.has_node("LanterneCuivre") and not item.get_node("Plaque").visible, "%s changed visual" % l)
		verify(item.get_node("WarmHalo").light_energy > .001, "%s keeps its glow" % l)
	var sign := scene.get_node("EastTrailSign")
	verify(sign.has_node("LanterneSuspendue") and not sign.get_node("LanternUpper").visible,
		"sign gets a hanging lantern")
	verify(not sign.get_node("PostCollision").disabled and sign.get_node("FrontLabel").visible,
		"sign label and collision preserved")
	verify(sign.get_node("AmberPool").light_energy > 0.1, "hanging lantern retains original light")
	print("LANTERNE_MENUISERIE %d/%d" % [pass_count,total])
	quit(0 if pass_count == total else 1)

func verify(good: bool, label: String) -> void:
	total += 1
	pass_count += int(good)
	print(("%s " % ("PASS" if good else "FAIL")) + label)
