extends Node3D
## Le déplacement garde le même joueur, la même caméra et la même partie.
const VillageScene := preload("res://levels/village/village_quartiers.tscn")
const FAR_SIDE := Vector3(400,0,46)
const REACH := 0.94
var bank: Node3D
var player: LanternePlayer
var village: Node3D
var entrance: Marker3D
var prompt: Label
var heading: Label
var active := false
var previous_yaw: float
var previous_size: float

func _ready() -> void:
	player=bank.player
	entrance=Marker3D.new()
	entrance.name="VersLeVillage"
	bank.river.add_child(entrance)
	entrance.position=Vector3(8.35,.04,1.64)
	bank.river.signpost(Vector3(8.52,0,2.52),"Village des Saules",bank.river.matte("#62483d"),bank.river.matte("#b68a62"),bank.river.matte("#f4d197"))
	var layer := CanvasLayer.new()
	layer.layer=3
	add_child(layer)
	var screen := Control.new()
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	prompt=bank.make_label(screen,"",false)
	heading=bank.make_label(screen,"",true)
	prompt.hide()
	heading.hide()
	bank.forage.empty_interact_requested.connect(cross)

func _physics_process(_dt: float) -> void:
	prompt.visible=can_cross()
	if prompt.visible:
		prompt.text="F · Revenir à la Berge" if active else "F · Entrer au Village des Saules"
	if active and is_instance_valid(village):
		heading.text=village.ward(village.to_local(player.global_position))

func can_cross() -> bool:
	if not bank.on_bank or bank.cabin.inside or bank.craft.panel.visible or player.controls_suspended:
		return false
	var marker: Marker3D= village.markers.get_node("Exit") if active else entrance
	var difference := player.global_position-marker.global_position
	return Vector2(difference.x,difference.z).length_squared() <= REACH*REACH and absf(difference.y)<0.70

func cross() -> void:
	if not can_cross():
		return
	if active:
		bank.place(entrance.global_position + Vector3(-1.48,0,0),previous_yaw,previous_size)
		village.hide()
		village.process_mode=Node.PROCESS_MODE_DISABLED
		bank.river.show()
	else:
		if not is_instance_valid(village):
			village=VillageScene.instantiate() as Node3D
			village.embedded=true
			village.position=FAR_SIDE
			add_child(village)
		village.process_mode=Node.PROCESS_MODE_INHERIT
		village.show()
		previous_yaw=bank.rig.yaw_goal
		previous_size=bank.rig.size_goal
		var point: Marker3D=village.markers.get_node("Arrival")
		bank.place(point.global_position,-0.38,11.6)
		bank.river.hide()
	active=not active
	heading.visible=active
	bank.heading.visible=not active
	bank.prompt.hide()
	prompt.hide()
