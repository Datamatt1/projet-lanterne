class_name LanterneForageSpot
extends Node3D
## Cet identifiant reste stable si le décor ou la position changent.

enum MaterialKind { WOOD, STONE, FIBRE }

@export var pickup_id: StringName
@export var material_kind: MaterialKind = MaterialKind.WOOD

func material_label() -> String:
	return ["Bois", "Pierre", "Fibre de roseau"][material_kind]

func item_id() -> StringName:
	return [&"wood", &"stone", &"fibre"][material_kind]
