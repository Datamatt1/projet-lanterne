extends Node3D
## Le village utilise les modèles locaux disponibles ou les figurines publiques.
const Figurines := preload("res://levels/village/residents/figurines.gd")
const Dialogues := preload("res://levels/village/residents/rencontres.gd")
const Sentiers := preload("res://levels/village/residents/sentiers.gd")
const MODEL_DIR := "res://levels/village/residents/_assets_prives"
var transit: Node3D
var profile: Node
var ui: CanvasLayer
var paths: RefCounted
var actors := {}
var previous: Callable

static func assets_ready() -> bool:
	for i in range(1,25):
		if not ResourceLoader.exists("%s/PNJ%02d.glb" % [MODEL_DIR,i], "PackedScene"):
			return false
	return true

func setup(owner_transit: Node3D, save: Node, fixture_factory: Callable) -> bool:
	transit = owner_transit
	profile = save
	var village: Node3D = transit.village
	paths = Sentiers.new(village)
	ui = Dialogues.new()
	for id: String in ui.roster:
		var record: Dictionary = ui.roster[id]
		var idx: int = record.model_index
		var art: Node3D
		if fixture_factory.is_valid():
			art = fixture_factory.call(idx)
		else:
			var asset := "%s/PNJ%02d.glb" % [MODEL_DIR, idx]
			var scene := load(asset) as PackedScene if ResourceLoader.exists(asset, "PackedScene") else null
			if scene != null:
				art = scene.instantiate() as Node3D
			var art_path := "%s/PNJ%02d.png" % [MODEL_DIR, idx]
			if ResourceLoader.exists(art_path, "Texture2D"):
				ui.portraits[id] = load(art_path)
		if art == null:
			art = Figurines.make_resident(idx)
		if art == null:
			ui.free()
			ui = null
			return false
		var actor := Node3D.new()
		actor.name = "Habitant_" + id
		add_child(actor)
		art.scale *= 1.04
		actor.add_child(art)
		actors[id] = actor
	ui.name = "Rencontres"
	add_child(ui)
	ui.bind_village(transit.player, actors, paths)
	if is_instance_valid(profile):
		ui.bind_progress(_commit, {"id":"pli_du_soir","state":profile.pli_state()})
	var forage: Node = transit.bank.forage
	previous = forage.interaction_override
	forage.interaction_override = _interact
	return true

func on_exit() -> void:
	ui._close()
	ui.visible = false

func on_enter() -> void:
	ui.visible = true

func _interact() -> bool:
	if previous.is_valid() and previous.call():
		return true
	if not transit.active or transit.can_cross() or transit.bank.craft.panel.visible or transit.player.controls_suspended:
		return false
	return ui.try_talk()

func _commit(data: Dictionary, reward: bool) -> bool:
	var result: String = profile.commit_pli(data, reward)
	match result:
		"bag_full":
			ui.failure_detail = "Ton sac est plein. Fais une place pour la récompense et reparle à Mina : tu as toujours la lettre."
		"save_unavailable":
			ui.failure_detail = "La remise n’a pas pu être confirmée. Si la sauvegarde est bloquée, ferme cette fenêtre et relance le jeu."
	return result == "ok"
