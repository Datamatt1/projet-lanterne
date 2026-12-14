extends RefCounted
## Feuillage à nervure pliée, en un maillage par arbre/décor.
var tool := SurfaceTool.new()

func _init() -> void:
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)

func face(a: Vector3, b: Vector3, c: Vector3, ink: Color) -> void:
	var n := (c-a).cross(b-a).normalized()
	if n.is_zero_approx():
		return
	for p: Vector3 in [a,b,c]:
		tool.set_normal(n)
		tool.set_color(ink)
		tool.add_vertex(p)

func leaf(a: Vector3, b: Vector3, width: float, ink: Color, twist: float = 0.0) -> void:
	var axis := (b-a).normalized()
	var side := axis.cross(Vector3.UP).normalized()
	if side.length_squared() < .5:
		side = Vector3.RIGHT
	side = side.rotated(axis, twist)
	var ridge := side.cross(axis).normalized() * (width * .23)
	var m := a.lerp(b, .43)
	var l := m - side * width
	var r := m + side * width
	face(a, l, m + ridge, ink.darkened(.13))
	face(l, b, m + ridge, ink.darkened(.19))
	face(a, m + ridge, r, ink.lightened(.10))
	face(r, m + ridge, b, ink)

func mesh() -> ArrayMesh:
	tool.index()
	return tool.commit()
