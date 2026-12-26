class_name RingFx extends Node3D
## 魚環: scale-toothed band + four fin petals, built from one shader driven by the grade table in Db.
var grade := 1
var stars := 0
var mats: Array[ShaderMaterial] = []
static var _disc: ArrayMesh; static var _wall: ArrayMesh
static func disc_mesh() -> ArrayMesh:
	if _disc: return _disc
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var n := 72; var rs := [0.62, 0.86, 1.12, 1.62]
	for r: float in rs:
		for i in n + 1: var a := TAU * i / n; v.append(Vector3(cos(a) * r, 0, sin(a) * r)); uv.append(Vector2(cos(a) * r, sin(a) * r))
	for k in rs.size() - 1:
		for i in n: var a := k * (n + 1) + i; var b := a + n + 1; ix.append_array([a, b, a + 1, a + 1, b, b + 1])
	_disc = _mk(v, uv, ix); return _disc
static func wall_mesh() -> ArrayMesh:
	if _wall: return _wall
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var n := 72; var hs := 4
	for j in hs + 1:
		for i in n + 1: var a := TAU * i / n; var h := float(j) / hs; var r := 1.0 + 0.10 * h * h; v.append(Vector3(cos(a) * r, h * 0.42, sin(a) * r)); uv.append(Vector2(float(i) / n, h))
	for j in hs:
		for i in n: var a := j * (n + 1) + i; var b := a + n + 1; ix.append_array([a, b, a + 1, a + 1, b, b + 1])
	_wall = _mk(v, uv, ix); return _wall
static func _mk(v: PackedVector3Array, uv: PackedVector2Array, ix: PackedInt32Array) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
static func create(g: int, radius := 1.0, wall := true, st := 0) -> RingFx:
	var r := RingFx.new(); r.grade = g; r.scale = Vector3.ONE * radius
	for k in (2 if wall else 1):
		var mi := MeshInstance3D.new(); mi.mesh = disc_mesh() if k == 0 else wall_mesh(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/ring.gdshader"); m.set_shader_parameter("is_wall", float(k)); m.set_shader_parameter("noise_t", Mats.noise); m.render_priority = 4 + k
		mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.add_child(mi); r.mats.append(m)
	r.set_grade(g, st); return r
func set_grade(g: int, st := 0) -> void:
	grade = g; stars = st; mats[0].set_shader_parameter("stars", float(st)); var d: Dictionary = Db.RINGS[g - 1]
	for m in mats:
		for k: String in ["dark", "sheen", "crack", "twist", "aurora", "glitch", "void_k", "metal", "broken"]: m.set_shader_parameter(k, d.fx.get(k, 0.0))
		m.set_shader_parameter("gain", d.fx.get("gain", 1.0)); m.set_shader_parameter("col_a", Color(d.a)); m.set_shader_parameter("col_b", Color(d.b)); m.set_shader_parameter("col_edge", Color(d.e))
func setp(k: String, v: Variant) -> void:
	for m in mats: m.set_shader_parameter(k, v)
