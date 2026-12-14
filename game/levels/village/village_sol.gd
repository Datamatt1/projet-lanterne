extends RefCounted
## Masque commun à toute la carte. Les chemins et la place sont des empreintes
## fusionnées dans le même canal, sans maillages ni bordures de raccord.
const INK := preload("res://levels/village/village_sol_papier.gdshader")
const SIZE := Vector2i(528,376)
const ORIGIN := Vector2(-28,-22)
const EXTENT := Vector2(62,44)
const FEATHER := .68
var stamps := PackedByteArray()

func _init() -> void:
	stamps.resize(SIZE.x*SIZE.y)

func segment(a: Vector2, b: Vector2, width: float) -> void:
	var along := b-a
	if along.length_squared()<.0001:
		return
	var radius := width*.5
	var rect := Rect2(a.min(b)-Vector2.ONE*(radius+FEATHER),(a-b).abs()+Vector2.ONE*(radius+FEATHER)*2.0)
	var bounds := _limits(rect)
	for y in range(bounds.position.y,bounds.end.y):
		var z:=ORIGIN.y+(float(y)+.5)*EXTENT.y/SIZE.y
		for x in range(bounds.position.x,bounds.end.x):
			var p:=Vector2(ORIGIN.x+(float(x)+.5)*EXTENT.x/SIZE.x,z)
			var ratio:=clampf((p-a).dot(along)/along.length_squared(),0,1)
			var distance:=p.distance_to(a+along*ratio)-radius
			_stamp(x,y,distance)

func clearing(center: Vector2, radius: Vector2) -> void:
	var rect := Rect2(center-radius-Vector2.ONE*FEATHER,(radius+Vector2.ONE*FEATHER)*2)
	var bounds := _limits(rect)
	for y in range(bounds.position.y,bounds.end.y):
		var z:=ORIGIN.y+(float(y)+.5)*EXTENT.y/SIZE.y
		for x in range(bounds.position.x,bounds.end.x):
			var p:=Vector2(ORIGIN.x+(float(x)+.5)*EXTENT.x/SIZE.x,z)
			var delta: Vector2=p-center
			var angle:=delta.angle()
			var shape:=1.0+.065*sin(angle*5.0)+.036*cos(angle*9.0)
			_stamp(x,y,((delta/radius).length()-shape)*minf(radius.x,radius.y))

func _limits(rect: Rect2) -> Rect2i:
	var a:=((rect.position-ORIGIN)/EXTENT*Vector2(SIZE)).floor().max(Vector2.ZERO)
	var b:=((rect.end-ORIGIN)/EXTENT*Vector2(SIZE)).ceil().min(Vector2(SIZE))
	return Rect2i(Vector2i(a),Vector2i(b-a))

func _stamp(x: int,y: int,distance: float) -> void:
	var pixel:=y*SIZE.x+x
	var incoming:=roundi(clampf(.54-distance/FEATHER,0,1)*255)
	stamps[pixel]=maxi(stamps[pixel],incoming)

func weight(at: Vector2) -> float:
	var p:=Vector2i(((at-ORIGIN)/EXTENT*Vector2(SIZE)).floor()).clamp(Vector2i.ZERO,SIZE-Vector2i.ONE)
	return float(stamps[p.y*SIZE.x+p.x])/255.0

func paint() -> ShaderMaterial:
	var bitmap:=Image.create_from_data(SIZE.x,SIZE.y,false,Image.FORMAT_L8,stamps)
	var layer:=ShaderMaterial.new()
	layer.shader=INK
	layer.set_shader_parameter("plan",ImageTexture.create_from_image(bitmap))
	return layer
