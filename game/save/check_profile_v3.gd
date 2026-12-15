extends SceneTree
const Format := preload("res://save/profile_format.gd")
var passed := 0
var failed := 0
func _initialize() -> void:
	var doc := {"version":1,"bag":[],"chest":[],"equipped":"","collected":[],"felled":[],"pending_wood":{},"pending_fish":false}
	doc.bag.resize(12)
	doc.chest.resize(16)
	check(Format.validate(doc, [], {}).profile == doc, "V1 intacte")
	var v2 := doc.duplicate(true)
	v2.version = 2
	v2.bag[5] = {"item":"rod","count":1}
	v2.chest[3] = {"item":"gardon","count":1}
	v2.equipped = "rod"
	check(Format.validate(v2, [], {}).profile == v2, "V2 canne et gardon intacts")
	var early := v2.duplicate(true)
	early.bag[2] = {"item":"lantern","count":1}
	check(error(early) == "unknown_item", "objet interdit avant V3")
	early.lantern = null
	check(error(early) == "bad_envelope", "aucun champ de pose anticipé")
	var made := v2.duplicate(true)
	made.version = 3
	made.lantern = null
	check(error(made) == "empty_lantern_upgrade", "pas de V3 sans lanterne")
	made.bag[0] = {"item":"lantern","count":1}
	check(Format.validate(made, [], {}).ok, "fabrication dans sac")
	made.chest[0] = {"item":"lantern","count":1}
	check(error(made) == "duplicate_lantern", "sac et coffre jamais simultanés")
	made.chest[0] = null
	made.lantern = {"gx":-2,"gz":9,"turn":1}
	check(error(made) == "duplicate_lantern", "sac et terrain jamais simultanés")
	made.bag[0] = null
	var read := Format.decode(JSON.stringify(made), [], {})
	check(read.ok and read.profile.lantern.gx is int and read.profile.lantern.turn == 1, "pose et orientation après JSON")
	check(read.profile.bag[5].item == "rod" and read.profile.chest[3].item == "gardon", "pose ne perd ni prise ni canne")
	check(not v2.has("lantern"), "pas de migration mutante")
	for placement in [{"gx":1.5,"gz":1,"turn":1},{"gx":9999,"gz":1,"turn":0},{"gx":1,"gz":1,"turn":true},{"gx":1,"gz":1,"turn":2},{"gx":1,"gz":1,"turn":1,"preview":true}]:
		made.lantern = placement
		check(error(made) == "invalid_lantern_placement", "pose invalide : %s" % str(placement))
	made.version = Format.VERSION + 1
	check(error(made) == "unsupported_version", "version ultérieure toujours refusée")
	print("LANTERNE_FORMAT_V3 %d/%d" % [passed, passed+failed])
	quit(0 if failed == 0 else 1)

func error(doc: Dictionary) -> String:
	return Format.validate(doc, [], {}).get("error","")

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1
