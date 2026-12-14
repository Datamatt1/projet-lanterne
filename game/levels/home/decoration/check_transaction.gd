extends SceneTree
const Ledger = preload("res://levels/home/inventory/inventory_ledger.gd")
const Tx = preload("res://levels/home/decoration/first_lantern_transaction.gd")
const Preview = preload("res://levels/home/decoration/pose_preview.gd")
var passed := 0
var failed := 0
var events := 0
var no_duplicate := true
var route_open := true
func _initialize() -> void:
	var l := Ledger.new(4, 4)
	var t := Tx.new(l)
	t.pose.playable = Rect2(-5, -5, 10, 10)
	t.pose.protected = [Rect2(-0.5, -0.5, 1, 1)]
	t.committed.connect(func(): events += 1)
	l.changed.connect(func():
		if t.pose.current != null:
			no_duplicate = no_duplicate and l.count(Ledger.Storage.BAG, Tx.ITEM) == 0 and not t.craft()
	)
	check(not t.craft() and events == 0, "pas de matière, pas de débit")
	check(l.exchange({}, {&"wood": 3, &"stone": 2}), "ressources")
	check(t.craft() and events == 1, "fabrication")
	check(l.count(0, &"wood") == 2 and l.count(0, &"stone") == 1, "coût")
	check(not l.select_tool(Tx.ITEM), "la lanterne ne remplace pas l'outil sélectionné")
	check(not t.craft() and events == 1, "aucun doublon sac")
	check(t.pose.inspect_at(Vector2.ZERO, false) == Preview.Result.PROTECTED and not t.confirm(), "protection du seuil")
	check(l.count(0, Tx.ITEM) == 1 and events == 1, "refus sans débit")
	t.pose.inspect_at(Vector2(2.0, 0), false)
	t.cancel()
	check(t.pose.current == null and events == 1, "annulation sans débit")
	t.pose.can_keep_routes = func(_rect: Rect2): return route_open
	t.pose.inspect_at(Vector2(2.0, 0), false)
	route_open = false
	check(not t.confirm() and t.pose.preview.result == Preview.Result.ROUTE_BLOCKED and l.count(0, Tx.ITEM) == 1, "chemin obstrué après aperçu : aucun débit")
	route_open = true
	t.pose.inspect_at(Vector2(2.0, 0), false)
	check(t.confirm() and l.count(0, Tx.ITEM) == 0 and t.pose.current.center == Vector2(2, 0), "sac vers terrain")
	check(no_duplicate and events == 2, "aucun doublon observable")
	check(not t.craft() and events == 2, "aucune seconde fabrication sur le terrain")
	t.pose.inspect_at(Vector2(3.0, 0), true)
	t.cancel()
	check(t.pose.current.center == Vector2(2, 0) and events == 2, "déplacement annulé")
	t.pose.inspect_at(Vector2(3.0, 0), true)
	check(t.confirm() and t.pose.current.rotated and events == 3, "déplacement gratuit avec rotation")
	var other := Ledger.new(3, 3)
	other.exchange({}, {&"wood": 2, &"stone": 1, Tx.ITEM: 1})
	var from := -1
	for i in range(3):
		if other.snapshot(0)[i].item == Tx.ITEM:
			from = i
	check(other.transfer(0, from, 1, 0) == 1 and not Tx.new(other).craft(), "aucun doublon depuis le coffre")
	print("LANTERNE_TRANSACTION %d/%d" % [passed, passed+failed])
	quit(0 if failed == 0 else 1)

func check(ok: bool, subject: String) -> void:
	print(("PASS " if ok else "FAIL ") + subject)
	if ok:
		passed += 1
	else:
		failed += 1
