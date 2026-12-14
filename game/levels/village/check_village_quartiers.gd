extends SceneTree
var village
var player: CharacterBody3D
var passes := 0
var checks := 0
const ACTS := ["lanterne_left","lanterne_right","lanterne_forward","lanterne_back"]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	village=load("res://levels/village/village_quartiers.tscn").instantiate()
	root.add_child(village)
	player=village.player
	for i in 6: await physics_frame
	_assert(village.buildings == 16, "seize bâtiments disposés en quatre quartiers")
	_assert(village.batches > 15 and village.batches * 8 < village.source_surfaces, "décor regroupé : %d maillages statiques vers %d lots" % [village.source_surfaces,village.batches])
	_assert(village.roads.weight(Vector2(2,5.5))>.8 and village.roads.weight(Vector2(2,6.6))>.8 and village.roads.weight(Vector2(2,7.8))>.8, "jointure place et rue continue dans le même masque")
	_assert(village.roads.weight(Vector2(2,-8))>.8 and village.roads.weight(Vector2(10,-8))>.8 and village.roads.weight(Vector2(-16,-8))>.8, "carrefours peints sans couture")
	_assert(village.roads.weight(Vector2(-24,17))<.2, "le sol hors sentier garde son herbe")
	_assert(await walk(2,7), "entrée sud vers le marché")
	_assert(await walk(3.55,3) and await walk(3.55,-4), "marché traversé entre puits et étals")
	_assert(await walk(3.55,-8) and await walk(7,-8) and await walk(7,-13.1), "chemin accessible vers la bibliothèque")
	_assert(await walk(7,-8) and await walk(-16,-8) and await walk(-16,3), "ruelle des artisans accessible")
	_assert(await walk(-16,-8) and await walk(13.55,-8), "rue nord jusqu’au canal")
	_assert(await walk(21,-8), "passage par le pont nord")
	_assert(await walk(22,-8) and await walk(22,9.25) and await walk(23,10), "détour par les jardins")
	_assert(await walk(13,10), "retour par l’autre pont")
	_assert(await walk(13,7.2), "rive accessible")
	_assert(not await walk(17,7.2,110), "pas de traversée en dehors des ponts")
	_assert(player.position.x < 14.5 and player.is_on_floor(), "rive physique et appui conservés")
	_assert(await walk(13,4) and await walk(2,4) and await walk(2,18), "boucle complète jusqu’à l’entrée")
	print("LANTERNE_VILLAGE_QUARTIERS ",passes,"/",checks)
	quit(0 if passes==checks else 1)

func walk(x: float,z: float, frames: int=550) -> bool:
	for i in frames:
		var step := Vector3(x-player.position.x,0,z-player.position.z)
		release()
		if step.length()<.22:
			return true
		var b: Basis=village.cam.global_basis
		var east := Vector3(b.x.x,0,b.x.z).normalized()
		var south := Vector3(b.z.x,0,b.z.z).normalized()
		var input := Vector2(step.normalized().dot(east),step.normalized().dot(south))
		var damping := minf(1.0,step.length()*2.9)
		if input.x<0: Input.action_press(ACTS[0],-input.x*damping)
		if input.x>0: Input.action_press(ACTS[1],input.x*damping)
		if input.y<0: Input.action_press(ACTS[2],-input.y*damping)
		if input.y>0: Input.action_press(ACTS[3],input.y*damping)
		await physics_frame
	release()
	print("Position ",player.position," cible ",Vector2(x,z))
	return false

func release() -> void:
	for a in ACTS: Input.action_release(a)

func _assert(ok: bool,label: String) -> void:
	passes+=int(ok)
	checks+=1
	print(("PASS " if ok else "FAIL ")+label)
