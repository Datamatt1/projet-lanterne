extends SceneTree
## Entrée de recette explicite. Aucun branchement depuis la scène du jeu.
const Home := preload("res://levels/home/first_evening.tscn")
const Silhouettes := preload("res://levels/village/residents/recette/silhouettes.gd")
const TEST_FLAG := "--lanterne-test-pli"
const VERIFY_FLAG := "--verifier"
const PROFILE_PREFIX := "lanterne-profile-test-manuel-"

func _initialize() -> void:
	_start.call_deferred()

func _start() -> void:
	var args := OS.get_cmdline_user_args()
	if not OS.has_feature("editor") or TEST_FLAG not in args or "--lanterne-no-profile" not in args:
		push_error("Recette inactive : utiliser l’éditeur Godot et les deux options documentées.")
		quit(2)
		return
	var scratch := _new_profile_dir()
	if scratch.is_empty():
		push_error("Recette inactive : dossier temporaire isolé indisponible.")
		quit(2)
		return
	var home: Node3D = Home.instantiate()
	root.add_child(home)
	current_scene = home
	if home.has_node("HomeProfile"):
		push_error("Recette interrompue : un profil existait déjà au démarrage.")
		quit(2)
		return
	var profile: Node = home.enable_profile(scratch)
	var bank: Node3D = home.get_node("RiverTransit")
	var transit: Node3D = bank.village_transit
	if "--silhouettes" in args:
		transit._resident_fixture_factory = Silhouettes.make_fixture
	root.title = "Projet Lanterne · Recette du pli (partie de test)"
	var layer := CanvasLayer.new()
	layer.layer = 12
	home.add_child(layer)
	var badge := Label.new()
	badge.text = "RECETTE · Sauvegarde de test"
	badge.position = Vector2(26, 15)
	badge.add_theme_constant_override("outline_size", 5)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(badge)
	if VERIFY_FLAG in args:
		await _verify(home, profile, bank, transit, scratch)

func _new_profile_dir() -> String:
	for name in ["TEMP", "TMPDIR", "TMP"]:
		var base := OS.get_environment(name).simplify_path()
		if base.is_absolute_path() and DirAccess.dir_exists_absolute(base):
			var path := base.path_join(PROFILE_PREFIX + "%s-%s" % [OS.get_process_id(), Time.get_ticks_usec()])
			return path if DirAccess.make_dir_absolute(path) == OK else ""
	if OS.get_name() != "Windows" and DirAccess.dir_exists_absolute("/tmp"):
		var path := "/tmp".path_join(PROFILE_PREFIX + "%s-%s" % [OS.get_process_id(), Time.get_ticks_usec()])
		return path if DirAccess.make_dir_absolute(path) == OK else ""
	return ""

func _verify(home: Node3D, profile: Node, bank: Node3D, transit: Node3D, scratch: String) -> void:
	await physics_frame
	var player: CharacterBody3D = home.get_node("Player")
	var decor: Node3D = home.get_node("Decoration")
	var ok: bool = profile.store.directory == scratch and profile.pli_state() == "a_proposer"
	ok = ok and scratch.get_file().begins_with(PROFILE_PREFIX) and not decor.facade_balise.balise_visible()
	player.global_position = bank.entrance.global_position
	bank.cross()
	player.global_position = transit.entrance.global_position
	transit.cross()
	ok = ok and bank.on_bank and transit.active and is_instance_valid(transit.inhabitants)
	if ok:
		ok = transit.inhabitants.actors.size() == 24 and transit.inhabitants.actors.has("mina")
		ok = ok and transit.inhabitants.ui.journal.text.is_empty() and not FileAccess.file_exists(scratch.path_join("profil.json"))
	if not ok:
		push_error("Échec du démarrage isolé de la recette du pli.")
		quit(1)
		return
	print("LANTERNE_RECETTE_PLI_MANUELLE OK")
	quit(0)
