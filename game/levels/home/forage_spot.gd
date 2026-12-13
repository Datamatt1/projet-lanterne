class_name LanterneForageSpot
extends Node3D
## Cet identifiant reste stable si le décor ou la position changent.

enum MaterialKind { WOOD, STONE }

@export var pickup_id: StringName
@export var material_kind: MaterialKind = MaterialKind.WOOD

func material_label() -> String:
	return "Bois" if material_kind == MaterialKind.WOOD else "Pierre"
