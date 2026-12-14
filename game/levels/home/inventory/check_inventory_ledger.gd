extends SceneTree
const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
const BAG := Ledger.Storage.BAG
const CHEST := Ledger.Storage.CHEST
var total := 0
var failed := 0

func _initialize() -> void:
	var bag := Ledger.new(2, 2)
	verify(bag.snapshot(BAG) == [null, null], "état initial vide")
	verify(bag.exchange({}, {&"wood": 20, &"stone": 1}), "deux piles initiales")
	verify(not bag.exchange({}, {&"gardon": 1}), "sac plein : pas de pêche ajoutée")
	var before := bag.snapshot(BAG)
	verify(not bag.exchange({&"wood": 2}, {&"axe": 1}) and bag.snapshot(BAG) == before, "pas de débit si la recette laisse deux piles et manque de place")
	verify(not bag.exchange({&"wood": 21}, {&"axe": 1}) and bag.snapshot(BAG) == before, "stock insuffisant atomique")
	verify(bag.can_exchange({&"wood": 2, &"stone": 1}, {&"axe": 1}) and bag.snapshot(BAG) == before, "prévision après débit sans mutation")
	verify(bag.exchange({&"wood": 2, &"stone": 1}, {&"axe": 1}) and bag.count(BAG, &"wood") == 18 and bag.count(BAG, &"stone") == 0, "fabrication utilise le gabarit libéré et débite une fois")
	verify(bag.select_tool(&"axe") and bag.selected_tool() == &"axe", "outil porté sélectionnable")
	verify(bag.transfer(BAG, 1, CHEST, 0) == 1 and bag.selected_tool() == &"", "outil transféré au coffre et déséquipé")
	verify(not bag.exchange({}, {&"axe": 1}), "outil déjà au coffre non dupliqué")
	verify(not bag.select_tool(&"axe"), "outil au coffre non sélectionnable")
	verify(bag.transfer(CHEST, 0, BAG, 1) == 1, "outil récupérable et unique")
	verify(bag.transfer(BAG, 0, CHEST, 0, 7) == 7 and bag.count(BAG, &"wood") == 11 and bag.count(CHEST, &"wood") == 7, "transfert partiel")
	verify(bag.exchange({}, {&"wood": 8}), "pile rechargée à 19")
	before = bag.snapshot(CHEST)
	verify(bag.transfer(CHEST, 0, BAG, 1) == 0 and bag.snapshot(CHEST) == before, "type incompatible refusé sans perte")
	verify(bag.transfer(CHEST, 0, BAG, 0) == 1 and bag.count(BAG, &"wood") == 20 and bag.count(CHEST, &"wood") == 6, "fusion plafonnée")
	verify(bag.transfer(CHEST, 0, BAG, 0) == 0 and bag.count(CHEST, &"wood") == 6, "pile pleine sans mutation")
	verify(bag.transfer(CHEST, 0, CHEST, 0) == 0 and bag.transfer(CHEST, -1, BAG, 0) == 0, "même case et index hors limites ignorés")
	verify(not bag.exchange({}, {&"wood": 0}) and not bag.exchange({}, {&"inconnu": 1}) and not bag.exchange({}, {&"wood": 1.5}), "entrées invalides sans mutation")
	var view := bag.snapshot(CHEST)
	view[0].count = 9999
	verify(bag.count(CHEST, &"wood") == 6, "la vue ne peut pas altérer le modèle")
	var fuzz := Ledger.new(5, 6)
	verify(fuzz.exchange({}, {&"wood": 41, &"gardon": 17, &"stone": 12}), "préparation du test de conservation")
	var rng := RandomNumberGenerator.new()
	rng.seed = 34003
	var applied := 0
	var consistent := true
	for sample: int in range(500):
		var a := rng.randi_range(0, 1)
		var b := rng.randi_range(0, 1)
		var from_slot := rng.randi_range(-1, fuzz.snapshot(a).size())
		var to_slot := rng.randi_range(-1, fuzz.snapshot(b).size())
		var number := rng.randi_range(0, 25)
		applied += 1 if fuzz.transfer(a, from_slot, b, to_slot, number) > 0 else 0
		for pair: Array in [[&"wood", 41], [&"gardon", 17], [&"stone", 12]]:
			consistent = consistent and (fuzz.count(BAG, pair[0]) + fuzz.count(CHEST, pair[0]) == pair[1])
		for c: int in [BAG, CHEST]:
			for stack in fuzz.snapshot(c):
				if stack != null and (stack.count < 1 or stack.count > int(Ledger.LIMITS[stack.item])):
					consistent = false
	verify(consistent and applied > 25, "500 transferts pseudo-aléatoires, quantités et plafonds conservés")
	print("LANTERNE_INVENTAIRE %d/%d (%d transferts effectifs)" % [total-failed, total, applied])
	quit(0 if failed == 0 else 1)

func verify(ok: bool, subject: String) -> void:
	total += 1
	if not ok:
		failed += 1
	print(("PASS " if ok else "FAIL ") + subject)
