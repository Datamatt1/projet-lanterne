extends SceneTree
var total := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	total += 1
	checks += int(ok)
	print("PASS " if ok else "FAIL ",label)

func count_named(bank: Node, prefix: String) -> int:
	var n := 0
	for child in bank.get_children():
		if str(child.name).begins_with(prefix):
			n += 1
	return n

func run() -> void:
	var bank := (load("res://levels/home/river/river_bank.tscn") as PackedScene).instantiate()
	root.add_child(bank)
	var water := bank.get_node("EauCourante") as MeshInstance3D
	var material := water.material_override as ShaderMaterial
	check(material.shader.resource_path.ends_with("berge_eau.gdshader"),"courant peint dans le shader de la surface")
	check(water.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"surface d’eau sans ombre opaque")
	check(count_named(bank,"SauleEnFeuilles")==5,"cinq silhouettes de saules")
	var crowns := bank.get_children().filter(func(n: Node) -> bool: return str(n.name).begins_with("SauleEnFeuilles"))
	check(crowns.size() == 5 and crowns.all(func(m: MeshInstance3D) -> bool: return m.mesh.get_surface_count()==1),"un maillage de feuillage par saule")
	check(count_named(bank,"SentierContinu")==3,"trois sentiers continus")
	check(bank.has_node("RoselierePlis") and bank.has_node("NenupharsDuCourant") and bank.has_node("MassifsDeRive"),"strates botaniques")
	check(bank.find_children("*","StaticBody3D",true,false).size()==92,"aucun volume de décor ajouté aux collisions")
	check(bank.get_node("FishingView").position.is_equal_approx(Vector3(4.5,0,-2.35)),"point de pêche intact")
	check(bank.get_node("Bridge").position.is_equal_approx(Vector3(0,0,1.65)),"axe du pont intact")
	check(is_equal_approx(bank.water_point(-2.35,.74).y,-.09),"flotteur conserve le niveau de la rivière")
	check(bank.find_children("*","OmniLight3D",true,false).size()==4,"quatre lanternes à lumière chaude")
	print("LANTERNE_BERGE_ART %d/%d" % [checks,total])
	quit(0 if total==checks else 1)
