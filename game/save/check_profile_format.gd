extends SceneTree
const Format := preload("res://save/profile_format.gd")
const PICKUPS := ["p.wood", "p.stone"]
const TREES := {"tree.a": 3, "tree.b": 2}
var count := 0
var failed := 0

func _initialize() -> void:
	var doc := {"version":1,"bag":[],"chest":[],"equipped":"axe","collected":["p.wood"],"felled":["tree.a"],"pending_wood":{"tree.a":3},"pending_fish":true}
	doc.bag.resize(12)
	doc.chest.resize(16)
	doc.bag[4] = {"item":"axe","count":1}
	doc.chest[9] = {"item":"gardon","count":2}
	var loaded := Format.decode(JSON.stringify(doc), PICKUPS, TREES)
	check(loaded.ok, "profil complet")
	if loaded.ok:
		check(loaded.profile.bag[4].item == "axe" and loaded.profile.chest[9].count == 2 and loaded.profile.pending_fish, "cases et gardon en attente distincts")
		loaded.profile.bag[4].item = "wood"
		check(doc.bag[4].item == "axe", "validation non mutante")
	var bad: Dictionary
	bad = doc.duplicate(true); bad.version = Format.VERSION + 1
	check(Format.validate(bad, PICKUPS, TREES).error == "unsupported_version", "version future")
	bad = doc.duplicate(true); bad.bag.pop_back()
	check(Format.validate(bad, PICKUPS, TREES).error == "bad_container", "taille des cases")
	bad = doc.duplicate(true); bad.chest[2] = {"item":"axe","count":1}
	check(Format.validate(bad, PICKUPS, TREES).error == "duplicate_axe", "hache unique entre sac et coffre")
	bad = doc.duplicate(true); bad.chest[2] = {"item":"rod","count":1}
	check(Format.validate(bad, PICKUPS, TREES).error == "unknown_item", "canne empruntée exclue")
	bad = doc.duplicate(true); bad.chest[9].count = 1.5
	check(Format.validate(bad, PICKUPS, TREES).error == "bad_quantity", "pas de quantités fractionnaires")
	bad.chest[9].count = true
	check(Format.validate(bad, PICKUPS, TREES).error == "bad_quantity", "booléen refusé en quantité")
	bad.chest[9].count = 21
	check(Format.validate(bad, PICKUPS, TREES).error == "bad_quantity", "plafond du registre")
	bad = doc.duplicate(true); bad.bag[4] = null
	check(Format.validate(bad, PICKUPS, TREES).error == "invalid_tool", "outil porté seulement s’il est au sac")
	bad = doc.duplicate(true); bad.collected.append("p.ghost")
	check(Format.validate(bad, PICKUPS, TREES).error == "world_ids", "ramassage inconnu")
	bad = doc.duplicate(true); bad.felled.append("tree.a")
	check(Format.validate(bad, PICKUPS, TREES).error == "world_ids", "arbre répété")
	bad = doc.duplicate(true); bad.pending_wood["tree.b"] = 2
	check(Format.validate(bad, PICKUPS, TREES).error == "invalid_wood", "pas de bois en attente pour un arbre intact")
	bad = doc.duplicate(true); bad.pending_wood["tree.a"] = 4
	check(Format.validate(bad, PICKUPS, TREES).error == "invalid_wood", "plafond propre à la souche")
	bad = doc.duplicate(true); bad.pending_fish = 2
	check(Format.validate(bad, PICKUPS, TREES).error == "pending_type", "une seule prise en attente")
	check(Format.decode("{", PICKUPS, TREES).error == "invalid_json", "fichier tronqué rejeté")
	check(Format.decode(" ".repeat(65537), PICKUPS, TREES).error == "too_large", "taille bornée")
	print("LANTERNE_FORMAT_PROFIL %d/%d" % [count-failed, count])
	quit(1 if failed else 0)

func check(ok: bool, subject: String) -> void:
	count += 1
	if not ok:
		failed += 1
	print(("PASS " if ok else "FAIL ") + subject)
