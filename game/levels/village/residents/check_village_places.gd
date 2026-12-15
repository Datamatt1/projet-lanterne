extends SceneTree
const Dialogues := preload("res://levels/village/residents/rencontres.gd")
const Graph := preload("res://levels/village/residents/sentiers.gd")
const Village := preload("res://levels/village/village_quartiers.tscn")
const Places := preload("res://levels/village/residents/places_habitants.gd")
const MIN_STOP_SPACING := 0.599
var physics: PhysicsDirectSpaceState3D
var shape := PhysicsShapeQueryParameters3D.new()
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func clear_step(p: Vector3) -> bool:
	shape.transform.origin = p + Vector3.UP * .66
	var floor_ray := PhysicsRayQueryParameters3D.create(p + Vector3.UP * .23, p - Vector3.UP * .33)
	var floor := physics.intersect_ray(floor_ray)
	return shape.shape != null and physics.intersect_shape(shape,1).is_empty() and not floor.is_empty() and floor.normal.y > .85

func run() -> void:
	var local := Village.instantiate() as Node3D
	local.embedded = true
	root.add_child(local)
	for i in 8:
		await physics_frame
	physics=local.get_world_3d().direct_space_state
	var ball := SphereShape3D.new()
	ball.radius=.33
	shape.shape=ball
	var dialogue := Dialogues.new()
	dialogue.paths = Graph.new(local)
	var locs := PackedVector3Array()
	var unsafe := []
	var missing := []
	var off_route := []
	var covered := 0
	var traversals := 0
	var discontinuities := []
	var ids := dialogue.roster.keys()
	for id: String in ids:
		var record: Dictionary = dialogue.roster[id]
		var used := {}
		for stop: String in record.stops:
			if used.has(stop): continue
			used[stop]=true
			if not Places.OFFSETS.get(stop,{}).has(id):
				missing.append([id,stop])
				continue
			covered += 1
			var point := dialogue.place_for(id,stop)
			locs.append(point)
			var center: Vector3 = dialogue.paths.spot(stop)
			var steps := maxi(1,ceili(point.distance_to(center)/.15))
			for i in range(steps+1):
				if not clear_step(point.lerp(center,float(i)/steps)):
					unsafe.append([id,stop,point])
					break
		var cycle: Array = record.stops.duplicate()
		cycle.append(record.stops[2])
		for i in range(cycle.size()):
			var f: String = cycle[posmod(i-1,cycle.size())]
			var d: String = cycle[i]
			if f==d: continue
			var zero := dialogue._target(id,{"from":f,"to":d,"travel":0.0})
			var end := dialogue._target(id,{"from":f,"to":d,"travel":1.0})
			var almost := dialogue._target(id,{"from":f,"to":d,"travel":0.99999})
			if zero.distance_to(dialogue.place_for(id,f)) > .002 or end.distance_to(almost) > .003:
				discontinuities.append([id,f,d])
			traversals += 1
			var route: PackedVector3Array = dialogue.route_cache.get("%s:%s>%s"%[id,f,d],PackedVector3Array())
			for k in range(1,route.size()):
				var a := route[k-1]
				var b := route[k]
				var steps := maxi(1,ceili(a.distance_to(b)/.2))
				for j in range(steps+1):
					if not clear_step(a.lerp(b,float(j)/steps)):
						off_route.append([id,f,d,a,b])
						break
	verify(covered==57 and missing.is_empty(),"57 places présentes : %s"%[missing])
	verify(unsafe.is_empty(),"place, sol et raccord contrôlés : %s"%[unsafe])
	var closest := INF
	for i in locs.size():
		for j in range(i+1,locs.size()):
			closest=minf(closest,locs[i].distance_to(locs[j]))
	verify(closest>=MIN_STOP_SPACING,"écart minimal %.3f m entre deux places"%closest)
	verify(traversals==57 and discontinuities.is_empty(),"trajets continus (%d) : %s"%[traversals,discontinuities])
	verify(off_route.is_empty(),"aucune traversée de décor ni vide sous le trajet : %s"%[off_route.slice(0,6)])
	var contacts := 0
	for tick in 2880:
		var stopped := PackedVector3Array()
		for id: String in ids:
			var status := dialogue.rules.whereabouts(dialogue.roster[id],float(tick)*.5)
			if status.travel>=1.0:
				stopped.append(dialogue._target(id,status))
		for i in stopped.size():
			for j in range(i+1,stopped.size()):
				if stopped[i].distance_squared_to(stopped[j])<.48*.48:
					contacts += 1
	verify(contacts==0,"aucune proximité entre deux habitants à l’arrêt sur 2 880 sondages")
	dialogue.free()
	print("LANTERNE_PLACES %d/%d"%[checks-failures,checks])
	quit(0 if failures==0 else 1)

func verify(ok: bool, message: String) -> void:
	checks += 1
	failures += int(not ok)
	print(("PASS " if ok else "FAIL ")+message)
