extends RefCounted
## Etat de session de la première recette. Le stock reste propriété du ramassage.

const WOOD_COST := 2
const STONE_COST := 1
var crafted := false
var equipped := false

func can_craft(wood: int, stone: int) -> bool:
	return not crafted and wood >= WOOD_COST and stone >= STONE_COST

func craft(wood: int, stone: int) -> Vector2i:
	if not can_craft(wood, stone):
		return Vector2i(wood, stone)
	crafted = true
	return Vector2i(wood - WOOD_COST, stone - STONE_COST)

func set_axe_equipped(value: bool) -> bool:
	if value and not crafted:
		return false
	equipped = value
	return true