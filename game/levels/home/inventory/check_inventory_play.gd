extends SceneTree
const Ledger := preload("res://levels/home/inventory/inventory_ledger.gd")
const BAG := Ledger.Storage.BAG
const CHEST := Ledger.Storage.CHEST
var total := 0
var failed := 0
var player: LanternePlayer
var rig: LanterneOrbitCamera
var ui: CanvasLayer
var session: LanterneForageSession
var ledger: RefCounted

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if change_scene_to_file(str(ProjectSettings.get_setting("application/run/main_scene"))) != OK:
		quit(1)
		return
	await scene_changed
	var home := current_scene
	player = home.get_node("Player")
	rig = home.get_node("OrbitCamera")
	ui = home.get_node("InventoryUI")
	session = home.get_node("Forage")
	ledger = session.inventory
	var craft := home.get_node("CraftWorkbench")
	var cottage := home.get_node("CottageTransit")
	var river := home.get_node("RiverTransit")
	var fishing := home.get_node("FishingSpot")
	await tap(KEY_I)
	var premier: bool = root.gui_get_focus_owner() == ui.bag_buttons[0] and ui.hints.text.contains("case vide")
	await tap(KEY_TAB, false, true)
	var retour: bool = root.gui_get_focus_owner() == ui.close_button
	await tap(KEY_TAB)
	verify(ui.panel.visible and not ui.chest_group.visible and player.controls_suspended and premier and retour and root.gui_get_focus_owner() == ui.bag_buttons[0], "I ouvre le sac ; Tab et Maj+Tab ignorent le coffre masqué")
	var first_pos := player.global_position
	Input.action_press(&"lanterne_forward")
	await frames(9)
	Input.action_release(&"lanterne_forward")
	verify(player.global_position.distance_squared_to(first_pos) < 0.02, "le personnage ne marche pas pendant le sac")
	await tap(KEY_ESCAPE)
	verify(not ui.panel.visible and not player.controls_suspended, "Échap rend les commandes")
	verify(ledger.exchange({}, {&"wood": 4, &"stone": 2, &"rod": 1}), "stock d'essai préparé")
	await position(craft.bench.global_position + Vector3(0, 0.02, 0.88))
	await tap(KEY_F)
	verify(craft.panel.visible, "F ouvre l'établi")
	craft.craft_button.pressed.emit()
	craft.craft_button.pressed.emit()
	verify(session.wood == 2 and session.stone == 1 and ledger.count(BAG, &"axe") == 1, "une seule fabrication, aucun double débit")
	await tap(KEY_ESCAPE)
	await tap(KEY_1, true)
	verify(ledger.selected_tool() == &"axe" and craft.recipe.equipped, "1 équipe la hache AZERTY")
	await position(river.entrance.global_position + Vector3(-0.25, 0, 0))
	await tap(KEY_F)
	verify(river.on_bank, "le sac ne gêne pas le passage vers la berge")
	await position(river.river.fishing_view.global_position)
	await tap(KEY_2, true)
	verify(fishing.rod_selected and not craft.axe.visible and ledger.count(BAG, &"rod") == 1, "2 selectionne la canne fabriquee, sans dupliquer l outil")
	await tap(KEY_F)
	await bite(fishing)
	await tap(KEY_F)
	await win_fight(fishing)
	verify(fishing.cast.fish_count == 1 and ledger.count(BAG, &"gardon") == 1, "le gardon apparaît exactement une fois dans le sac")
	await wait_reveal(fishing)
	verify(ledger.exchange({}, {&"stone": 139}), "sac presque plein préparé")
	var empty_slots: int = ledger.snapshot(BAG).count(null)
	verify(empty_slots == 1 and ledger.can_exchange({}, {&"gardon": 1}), "reste une case libre")
	verify(ledger.exchange({&"gardon": 1}, {&"gardon": 20}), "le gardon remplit sa pile")
	await tap(KEY_F)
	verify(fishing.cast.phase == fishing.Cast.Phase.WAITING, "lance tant que le dernier emplacement est disponible")
	verify(ledger.exchange({}, {&"stone": 20}), "la dernière case devient pleine pendant le lancer")
	await bite(fishing)
	await tap(KEY_F)
	await win_fight(fishing)
	verify(fishing.pending_catch and ledger.count(BAG, &"gardon") == 20, "une prise de sac plein reste en attente")
	verify(fishing.gesture.reeling and not fishing.catch_card.visible and fishing.victory_play_count == 2, "remontee avant carte, jingle unique par victoire")
	verify(ledger.exchange({&"stone": 20}, {}), "une case est liberee AVANT la revelation")
	await tap(KEY_F)
	verify(fishing.gesture.reeling and not fishing.catch_card.visible and fishing.pending_catch and ledger.count(BAG, &"gardon") == 20, "F pendant la remontee ne transfere rien malgre la place libre")
	await wait_reveal(fishing)
	verify(fishing.catch_card.visible and not fishing.catch_card.get("_in_bag") and fishing.pending_catch, "carte correcte : prise a recuperer sur la berge")
	await tap(KEY_F)
	verify(not fishing.pending_catch and ledger.count(BAG, &"gardon") == 21, "F apres la revelation transfere exactement un gardon")
	verify(fishing.catch_card.visible and not fishing.catch_card.get("_in_bag") and fishing.victory_play_count == 2, "rangement sans deuxieme carte ni jingle")
	await tap(KEY_F)
	verify(ledger.count(BAG, &"gardon") == 21 and fishing.victory_play_count == 2 and not fishing.pending_catch, "un appui de plus ne duplique pas la prise")
	verify(ledger.exchange({&"stone": 139, &"gardon": 20}, {}), "retour à un stock réduit pour tester le coffre")
	await position(river.river.return_marker.global_position)
	await tap(KEY_F)
	verify(not river.on_bank and craft.recipe.equipped, "le retour conserve la hache et le sac")
	await position(cottage.entrance + Vector3(0, 0.02, 0.18))
	await tap(KEY_F)
	verify(cottage.inside and not ui.panel.visible, "F ouvre la porte, pas le coffre")
	var chest_pos: Vector3 = cottage.room.chest.global_position + Vector3(-0.92, 0, 0.65)
	verify(await walk(chest_pos), "coffre accessible à pied depuis l'arrivée du foyer")
	await tap(KEY_F)
	verify(ui.panel.visible and ui.chest_group.visible and cottage.inside, "F près du coffre ouvre sac et coffre")
	await shot("01-sac-et-coffre.png")
	var wood_slot := find_slot(BAG, &"wood")
	var fish_slot := find_slot(BAG, &"gardon")
	if wood_slot < 0 or fish_slot < 0:
		quit(1)
		return
	var cible_bois: bool = await focus_by_tabs(ui.bag_buttons[wood_slot])
	var bois_lisible: bool = cible_bois and ui.hints.text.contains("Bois × 2")
	await tap(KEY_ENTER)
	var cible_coffre: bool = await focus_by_tabs(ui.chest_buttons[3])
	var transfert_lisible: bool = cible_coffre and ui.hints.text.contains("Coffre 4 : case vide") and ui.hints.text.contains("À déplacer : Bois")
	await tap(KEY_ENTER)
	verify(bois_lisible and transfert_lisible and ledger.count(CHEST, &"wood") == 2 and ledger.count(BAG, &"wood") == 0 and ui.hints.text.contains("Coffre 4 : Bois × 2"), "Tab/Entrée transfèrent le bois sans souris ou déplacement forcé du focus")
	if DisplayServer.get_name() == "headless":
		var payload: Dictionary = {"box": BAG, "index": fish_slot, "item": &"gardon"}
		verify(ui.chest_buttons[4]._can_drop_data(Vector2.ZERO, payload), "le coffre accepte un glissement compatible")
		ui.chest_buttons[4]._drop_data(Vector2.ZERO, payload)
	else:
		await drag(ui.bag_buttons[fish_slot], ui.chest_buttons[4])
		verify(ledger.count(CHEST, &"gardon") == 1, "déplacement réel par événements souris")
	verify(ledger.count(CHEST, &"gardon") == 1 and ledger.count(BAG, &"gardon") == 0, "gardon transféré une seule fois")
	await shot("02-garde-au-coffre.png")
	await tap(KEY_I)
	verify(not ui.panel.visible and not player.controls_suspended, "I ferme le coffre sans rejouer F")
	await position(cottage.room.exit_marker.global_position - Vector3(0, -0.04, 0.2))
	await tap(KEY_F)
	verify(not cottage.inside, "ressortir du foyer")
	await position(cottage.entrance + Vector3(0, 0.02, 0.18))
	await tap(KEY_F)
	await position(chest_pos)
	await tap(KEY_F)
	verify(cottage.inside and ui.panel.visible and ledger.count(CHEST, &"wood") == 2 and ledger.count(CHEST, &"gardon") == 1, "l'aller-retour conserve bois et gardon")
	var bag_free: int = ledger.snapshot(BAG).find(null)
	var cible_gardon: bool = await focus_by_tabs(ui.chest_buttons[4], true)
	var gardon_lisible: bool = cible_gardon and ui.hints.text.contains("Coffre 5 : Gardon × 1")
	await tap(KEY_ENTER)
	var bag_visible: bool = await focus_by_tabs(ui.bag_buttons[bag_free], true)
	await tap(KEY_ENTER)
	verify(gardon_lisible and bag_visible and ledger.count(CHEST, &"gardon") == 0 and ledger.count(BAG, &"gardon") == 1, "Maj+Tab/Entrée récupèrent le gardon au clavier")
	await tap(KEY_ESCAPE)
	var origin: Vector3 = session._spots.front().global_position
	await position(cottage.room.exit_marker.global_position - Vector3(0, -0.04, 0.2))
	await tap(KEY_F)
	verify(ledger.exchange({&"stone": 1}, {&"stone": 180}), "remplit le sac pour les vérifications de refus")
	verify(ledger.snapshot(BAG).count(null) == 0, "aucune place restante")
	await position(origin + Vector3(0.26, 0, 0))
	var spot := session.target_at(player.global_position)
	if spot == null:
		verify(false, "ramassage d'essai accessible")
	else:
		await tap(KEY_F)
		verify(not session.was_collected(spot.pickup_id) and spot.visible, "sac plein : le ramassage reste en place")
		var woodcut := home.get_node("WoodcutSession")
		woodcut._credit_drop(&"home.tree.east", 2)
		verify(woodcut.pending.get(&"home.tree.east", 0) == 2 and not woodcut.credited.has(&"home.tree.east"), "bois d’abattage gardé à la souche quand le sac est plein")
	print("LANTERNE_INVENTAIRE_JEU %d/%d" % [total-failed, total])
	quit(0 if failed == 0 else 1)

func find_slot(box: int, item: StringName) -> int:
	var rows: Array = ledger.snapshot(box)
	for i: int in rows.size():
		if rows[i] != null and rows[i].item == item:
			return i
	return -1

func bite(fishing: Node) -> void:
	for i: int in range(190):
		if fishing.cast.phase == fishing.Cast.Phase.BITE:
			return
		await frames(1)

func walk(goal: Vector3) -> bool:
	for i: int in range(150):
		var difference := goal - player.global_position
		difference.y = 0
		if difference.length() < 0.14:
			for action: StringName in [&"lanterne_left", &"lanterne_right", &"lanterne_forward", &"lanterne_back"]:
				Input.action_release(action)
			await frames(3)
			return true
		var basis := rig.camera.global_basis
		var right := Vector3(basis.x.x, 0, basis.x.z).normalized()
		var back := Vector3(basis.z.x, 0, basis.z.z).normalized()
		var strength := minf(1.0, difference.length() * 2.8)
		var x := difference.normalized().dot(right) * strength
		var y := difference.normalized().dot(back) * strength
		for action: StringName in [&"lanterne_left", &"lanterne_right", &"lanterne_forward", &"lanterne_back"]:
			Input.action_release(action)
		if x < -0.03: Input.action_press(&"lanterne_left", -x)
		if x > 0.03: Input.action_press(&"lanterne_right", x)
		if y < -0.03: Input.action_press(&"lanterne_forward", -y)
		if y > 0.03: Input.action_press(&"lanterne_back", y)
		await frames(1)
	for action: StringName in [&"lanterne_left", &"lanterne_right", &"lanterne_forward", &"lanterne_back"]:
		Input.action_release(action)
	return false

func position(where: Vector3) -> void:
	player.global_position = where
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	await frames(5)

func frames(n: int) -> void:
	for i: int in n:
		await physics_frame

func tap(key: Key, physical: bool = false, shift: bool = false) -> void:
	for state: bool in [true, false]:
		var event := InputEventKey.new()
		if physical:
			event.physical_keycode = key
		else:
			event.keycode = key
		event.shift_pressed = shift
		event.pressed = state
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await frames(3)

func focus_by_tabs(control: Control, inverse: bool = false) -> bool:
	for i: int in 32:
		if root.gui_get_focus_owner() == control:
			return true
		await tap(KEY_TAB, false, inverse)
	return root.gui_get_focus_owner() == control

func choose(control: Control) -> void:
	control.grab_focus()
	await tap(KEY_ENTER)

func drag(from: Control, to: Control) -> void:
	var begin := from.get_global_rect().get_center()
	var end := to.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = begin
	motion.global_position = begin
	Input.parse_input_event(motion)
	await frames(2)
	mouse(begin, true)
	await frames(2)
	var previous := begin
	for i: int in [1, 2, 3, 4, 5]:
		var next := begin.lerp(end, float(i)/5.0)
		motion = InputEventMouseMotion.new()
		motion.position = next
		motion.global_position = next
		motion.relative = next - previous
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(motion)
		Input.flush_buffered_events()
		previous = next
		await frames(2)
	mouse(end, false)
	await frames(4)

func mouse(at: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = at
	event.global_position = at
	event.button_index = MOUSE_BUTTON_LEFT
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func shot(filename: String) -> void:
	var folder := OS.get_environment("LANTERNE_INVENTORY_CAPTURE")
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	await frames(4)
	await RenderingServer.frame_post_draw
	verify(root.get_texture().get_image().save_png(folder.path_join(filename)) == OK, "capture " + filename)

func verify(ok: bool, subject: String) -> void:
	total += 1
	if not ok:
		failed += 1
	print(("PASS " if ok else "FAIL ") + subject)


func win_fight(fishing: Node) -> void:
	var held := true
	for i in range(1080):
		if fishing.cast.phase != fishing.Cast.Phase.FIGHT:
			break
		if fishing.fight.tension > .57: held = false
		elif fishing.fight.tension < .43: held = true
		if held: Input.action_press(&"lanterne_interact")
		else: Input.action_release(&"lanterne_interact")
		await frames(1)
	Input.action_release(&"lanterne_interact")


func wait_reveal(fishing: Node) -> void:
	for _frame in 105:
		if fishing.catch_card.visible and not fishing.gesture.reeling:
			return
		await frames(1)
