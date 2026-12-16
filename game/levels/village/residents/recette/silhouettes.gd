extends RefCounted
## Acteurs génériques pour les recettes, sans média externe, non utilisés en jeu normal.

static func make_fixture(idx: int) -> Node3D:
	var actor := Node3D.new()
	var shape := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = 1.05
	shape.mesh = capsule
	shape.position.y = .53
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.from_hsv(float(idx)/24.0,.38,.72)
	shape.material_override = material
	actor.add_child(shape)
	var a := AnimationPlayer.new()
	a.name = "AnimationPlayer"
	var clips := AnimationLibrary.new()
	for clip in [&"Idle", &"Walk", &"Run", &"Wave"]:
		var anim := Animation.new()
		anim.length = 1.0
		clips.add_animation(clip, anim)
	a.add_animation_library(&"", clips)
	actor.add_child(a)
	return actor
