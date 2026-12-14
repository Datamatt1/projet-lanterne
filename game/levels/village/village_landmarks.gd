extends RefCounted
## Detail pass only: no bodies, navigation geometry or changes to building bounds.
const WATER_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 deep_tint : source_color = vec3(.12,.31,.35);
uniform vec3 lit_tint : source_color = vec3(.52,.72,.68);
uniform float phase = 0.0;
void fragment() {
	vec2 p = (UV - vec2(.5))*2.;
	float d = length(p);
	float pulse = sin(d*33.-TIME*3.1+phase+sin(p.x*11.+TIME*.8)*.21);
	float foil = smoothstep(.60,1.,pulse)*(.32+.42*(1.-d));
	float fold = .12*sin(dot(p,vec2(9.1,14.4))+TIME*.55);
	ALBEDO = mix(deep_tint,lit_tint,clamp(.19+foil+fold,0.,1.));
	ROUGHNESS = .47;
	SPECULAR = .54;
	EMISSION = lit_tint*foil*.13;
}
"""
const JET_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform float phase = 0.0;
void fragment() {
	float ripple=sin(UV.y*24.+TIME*12.+phase);
	ALBEDO = mix(vec3(.20,.49,.53),vec3(.59,.80,.75),.5+.38*ripple);
	ROUGHNESS=.42;
	EMISSION=vec3(.08,.14,.12)*max(0.,ripple);
}
"""

static func decorate_house(village: Node3D, kind: String, walls: String, tiles: String) -> void:
	var dark := Color(tiles).darkened(.25).to_html()
	var color := Color(walls).lightened(.15).to_html()
	match kind:
		"MAIRIE":
			village.box(Vector3(-.25,3.98,-.10),Vector3(1.34,.83,1.10),color)
			village.box(Vector3(-.25,4.42,-.10),Vector3(1.49,.12,1.22),dark)
			_cap(village,Vector3(-.25,4.49,-.10),.94,.76,4,tiles)
			_cap(village,Vector3(-.25,5.27,-.10),.065,.24,7,"#bf8c52")
			_dial(village,Vector3(-.25,4.01,.49),.30)
			for x in [-.89,.39]:
				village.box(Vector3(x,4.01,.47),Vector3(.07,.82,.08),"#706167")
		"ÉCOLE":
			for x in [-.37,.37]:
				village.box(Vector3(x,4.09,.15),Vector3(.081,1.03,.095),"#7e6155")
			village.box(Vector3(0,4.5,.15),Vector3(.92,.10,.46),dark)
			_cap(village,Vector3(0,4.55,.15),.62,.49,4,tiles)
			var bell: MeshInstance3D = village.cylinder(Vector3(0,4.13,.16),.221,.31,12,"#bc8b53")
			bell.material_override = village.paper(Color("#aa734e"),Color("#e0af66"),true)
			village.cylinder(Vector3(0,3.97,.16),.245,.075,14,"#d1a063")
			village.cylinder(Vector3(0,3.90,.16),.048,.13,7,"#694c47")
		"BIBLIOTHÈQUE":
			for x in [-.92,.74]:
				_dormer(village,x,3.43,.78,.70,tiles,color)
				for s in [-1,1]:
					village.box(Vector3(x+s*.18,3.56,1.01),Vector3(.04,.33,.045),"#8e7965")
			village.box(Vector3(-.11,4.05,-.10),Vector3(.90,.13,.27),dark)
		"BOULANGERIE":
			_dormer(village,-.93,3.40,.73,.60,tiles,color)
			for i in 5:
				village.box(Vector3(1.13,3.29+i*.126,-.48),Vector3(.48,.044,.53),"#9c7069")
			_cap(village,Vector3(1.13,4.16,-.48),.36,.30,4,dark)
		"AUBERGE":
			for x in [-1.12,-.08,.96]:
				_dormer(village,x,3.42,.80,.74,tiles,color)
		"HORLOGER":
			_dormer(village,-.22,3.50,.64,.98,tiles,color)
			_dial(village,Vector3(-.22,3.88,1.055),.306)
		"POTERIE":
			_cap(village,Vector3(-1.18,3.52,-.21),.34,.42,8,"#a1776c")
			village.cylinder(Vector3(-1.18,4.01,-.21),.19,.24,8,"#95695f")
			village.cylinder(Vector3(-1.18,4.14,-.21),.24,.083,8,"#b58a78")
		"MENUISERIE":
			_dormer(village,-1.03,3.29,.94,.64,tiles,color)
			for x in [-1.34,-1.13,-.92,-.71]:
				village.box(Vector3(x,3.48,1.02),Vector3(.068,.34,.041),"#876257")
		"FLEURISTE", "HERBORISTERIE":
			_dormer(village,-.30,3.40,1.05,.82,tiles,color)
			for i in 5:
				var p := Vector3(-.70+i*.19,3.49,.97)
				village.cylinder(p,.077,.136,7,"#906056")
				var stem := p+Vector3.UP*(.108+.014*(i%3))
				village.cylinder(stem,.038,.12,5,"#6b8d71")
				village.cylinder(stem+Vector3.UP*.071,.080,.045,7,"#d5a185" if kind=="FLEURISTE" else "#a5b38a")
		_:
			_dormer(village,-.58,3.38,.75,.66,tiles,color)

static func _cap(village: Node3D, p: Vector3, radius: float, height: float, sides: int, tint: String) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius=.012
	mesh.bottom_radius=radius
	mesh.height=height
	mesh.radial_segments=sides
	var part := MeshInstance3D.new()
	part.mesh=mesh
	part.position=p+Vector3.UP*height*.50
	part.rotation.y=PI*.25 if sides==4 else 0.
	part.material_override=village.paper(Color(tint).darkened(.15),Color(tint).lightened(.14))
	village.add_child(part)

static func _dormer(village: Node3D, x: float,y: float, width: float, height: float,tile: String, wall: String) -> void:
	village.box(Vector3(x,y+height*.31,.63),Vector3(width,height*.76,.69),wall).material_override=village.wood(wall)
	var face: MeshInstance3D=village.box(Vector3(x,y+height*.34,.993),Vector3(width*.54,height*.48,.029),"#e6b275",false,.37)
	face.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	village.box(Vector3(x,y+height*.35,1.017),Vector3(.041,height*.51,.035),"#77605e")
	village.box(Vector3(x,y+height*.12,1.018),Vector3(width*.66,.047,.075),"#b18367")
	for side: float in [-1.,1.]:
		var edge: MeshInstance3D=village.box(Vector3(x+side*width*.26,y+height*.87,.64),Vector3(width*.60,.091,.87),tile)
		edge.rotation.z=-side*.44
		edge.material_override=village.paper(Color(tile).darkened(.08),Color(tile).lightened(.2))
	village.box(Vector3(x,y+height*1.01,.64),Vector3(.105,.077,.91),tile)

static func _dial(village: Node3D,p: Vector3,r: float) -> void:
	var f: MeshInstance3D=village.cylinder(p,r,.051,24,"#dcc497")
	f.rotation.x=PI*.5
	for i in 12:
		var theta:=i*TAU/12.
		var v:=p+Vector3(sin(theta),cos(theta),0.)*r*.77+Vector3.FORWARD*(-.039)
		var pin: MeshInstance3D=village.box(v,Vector3(.017,.041,.018),"#786159")
		pin.rotation.z=-theta
	for i in 2:
		var arm: MeshInstance3D=village.box(p+Vector3(-.025,.062, .047) if i==0 else p+Vector3(.055,.007,.054),Vector3(.022,r*(.62 if i==0 else .52),.02),"#604d51")
		arm.rotation.z=.38 if i==0 else -PI*.54

static func fountain(village: Node3D, at: Vector3, scale: float=1.0, variant: int=0) -> void:
	var parent := Node3D.new()
	parent.name="FontaineCivique" if variant else "FontaineMarche"
	parent.scale=Vector3.ONE*scale
	parent.position=at
	village.add_child(parent)
	var stone: Material=village.paper(Color("#777987"),Color("#ac9da0"))
	var stone_light: Material=village.paper(Color("#9890a0"),Color("#c1adb0"))
	var copper: Material=village.paper(Color("#8d665a"),Color("#bf926f"),true)
	var w := Shader.new()
	w.code = WATER_SHADER
	var wet := ShaderMaterial.new()
	wet.shader=w
	wet.set_shader_parameter("phase",float(variant)*1.3)
	var shimmer:= Shader.new()
	shimmer.code=JET_SHADER
	var drops:=ShaderMaterial.new()
	drops.shader=shimmer
	drops.set_shader_parameter("phase",float(variant))
	_band(parent,.115,.98,0.,.20,stone)
	_band(parent,.933,.99,.20,.37,stone)
	_band(parent,.871,1.014,.375,.435,stone_light)
	_basin_water(parent,.865,.347,wet)
	_band(parent,.08,.28,.344,.45,copper)
	_band(parent,.035,.153,.44,.89,stone)
	_band(parent,.296,.364,.868,.968,copper)
	_basin_water(parent,.296,.939,wet)
	for i in 6:
		var theta := TAU*float(i)/6.
		var radial := Vector3(cos(theta),0.,sin(theta))
		var v := Vector3.UP*.969+radial*.315
		var trace := PackedVector3Array()
		for j in 17:
			var u := float(j)/16.
			trace.push_back(v + radial*.39*u + Vector3.UP*(sin(u*PI)*.072-.625*u*u))
		_thread(parent,trace,.016,drops)
		var drop := Vector3.UP*.351+radial*.705
		_band(parent,.069,.083,.0,.013,copper,drop)
	_band(parent,.0,.104,.963,1.105,copper)
	var trace:=PackedVector3Array([Vector3(0,1.09,0), Vector3(0,1.31,0),Vector3(.035,1.35,.03),Vector3(.09,1.31,.04),Vector3(.18,1.18,.06),Vector3(.23,.94,.08)])
	_thread(parent,trace,.026,drops)

static func _band(parent: Node3D, inner: float, outer: float, bottom: float, top: float, material: Material, shift:Vector3=Vector3.ZERO) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	for i in 24:
		var a:=TAU*float(i)/24.
		var b:=TAU*float(i+1)/24.
		var d:=Vector3(cos(a),0,sin(a))
		var e:=Vector3(cos(b),0,sin(b))
		var p:= Vector3.UP*top+shift
		var q:= Vector3.UP*bottom+shift
		var tl:=p+d*outer
		var tr:=p+e*outer
		var il:=p+d*inner
		var ir:=p+e*inner
		for v in [tl,tr,il,tr,ir,il,tl,q+d*outer,tr,tr,q+d*outer,q+e*outer,il,ir,q+d*inner,ir,q+e*inner,q+d*inner]:
			st.add_vertex(v)
	st.generate_normals()
	var node:=MeshInstance3D.new()
	node.mesh=st.commit()
	parent.add_child(node)

static func _basin_water(parent: Node3D,radius:float,height:float,wet:ShaderMaterial) -> void:
	var st:= SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(wet)
	for i in 36:
		var a:=TAU*float(i)/36.
		var b:=TAU*float(i+1)/36.
		for uv:Vector2 in [Vector2.ZERO,Vector2(cos(a),sin(a)),Vector2(cos(b),sin(b))]:
			st.set_uv(uv*.5+Vector2(.5,.5))
			st.add_vertex(Vector3(uv.x*radius,height,uv.y*radius))
	st.generate_normals()
	var node:=MeshInstance3D.new()
	node.mesh=st.commit()
	parent.add_child(node)

static func _thread(parent:Node3D,path:PackedVector3Array,radius:float,material:Material)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	for j in (path.size()-1):
		for i in 5:
			var a:=TAU*float(i)/5.
			var b:=TAU*float(i+1)/5.
			var left:=Vector3(cos(a),0,sin(a))*radius
			var right:=Vector3(cos(b),0,sin(b))*radius
			var t:=float(j)/float(path.size()-1)
			var m:=float(j+1)/float(path.size()-1)
			for uv:Vector2 in [Vector2(0,t),Vector2(1,t),Vector2(0,m),Vector2(1,t),Vector2(1,m),Vector2(0,m)]:
				st.set_uv(uv)
				st.add_vertex((path[j] if uv.y==t else path[j+1])+(left if uv.x==0. else right))
	st.generate_normals()
	var node:=MeshInstance3D.new()
	node.mesh=st.commit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
