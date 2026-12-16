extends Node3D
## Visuel en lecture seule : affiche la balise au foyer lorsque le pli a ete livre.
const MODELE := preload("res://props/balise_saules/balise_saules.gd")
const POSITION_FACADE := Vector3(-1.27, 1.3, 1.535)
var _balise: Node3D

func synchroniser(profil: Node, foyer_visible: bool) -> void:
	var visible_ici: bool = foyer_visible and is_instance_valid(profil) and profil.has_method("pli_state") and profil.call("pli_state") == "livre"
	if visible_ici and not is_instance_valid(_balise):
		_balise = MODELE.new()
		_balise.name = "BaliseDesSaules"
		_balise.position = POSITION_FACADE
		add_child(_balise)
	if is_instance_valid(_balise):
		_balise.visible = visible_ici

func balise_visible() -> bool:
	return is_instance_valid(_balise) and _balise.visible
