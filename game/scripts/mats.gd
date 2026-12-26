extends Node
## Shared materials. Blender exports only name slots ("wood", "vcol"...); the real shaders are attached here.
var lib := {}
var noise: Texture2D
func t(n: String) -> Texture2D: return load("res://assets/textures/%s.png" % n)
func sh(n: String) -> Shader: return load("res://shaders/%s.gdshader" % n)
func make(shader: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = sh(shader)
	for k in params: m.set_shader_parameter(k, params[k])
	return m
func _ready() -> void:
	noise = t("noise")
	lib = {
		"vcol": make("prop", {rough = 0.55, spec = 0.4}), "wood": make("prop", {tex_a = t("wood_a"), tex_n = t("wood_n"), tex_mix = 1.0, nrm = 0.8, rough = 0.78, spec = 0.3}),
		"cloth": make("prop", {rough = 0.92, spec = 0.15}), "metal": make("prop", {rough = 0.3, metal = 0.55, spec = 0.6}), "glow": make("prop", {rough = 0.4, emit = 1.6}), "glass": make("glass"),
		"rock": make("rock", {tex_a = t("rock_a"), tex_n = t("rock_n"), tint = Vector3(1.05, 1.0, 0.95)}), "leaf": make("leaf", {sway = 0.16}), "grass": make("leaf", {sway = 0.07, small = 1.0}),
		"skin": make("fruit"), "ember": make("fruit", {ember = 1.0, inner = 0.2}), "glitch": make("fruit", {tear = 1.0, rough = 0.4}), "gold": make("prop", {rough = 0.24, metal = 0.55, spec = 0.8, emit = 0.20}), "neon": make("prop", {rough = 0.35, emit = 0.55}),
		"stone": make("rock", {tex_a = t("rock_a"), tex_n = t("rock_n"), tint = Vector3(1.25, 1.24, 1.22), moss = 0.10, scale = 0.42, grey = 0.86}), "rune": make("prop", {rough = 0.4, emit = 0.5}) }
	var dw: ShaderMaterial = lib.wood.duplicate(); dw.set_shader_parameter("wet_below", 0.25); lib["wood_wet"] = dw
func apply(root: Node, swap := {}) -> Node:
	for mi: MeshInstance3D in find_meshes(root):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i); var n := m.resource_name if m else "vcol"; n = swap.get(n, n); mi.set_surface_override_material(i, lib.get(n, lib.vcol))
	return root
func find_meshes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D: out.append(root)
	for c in root.get_children(): out.append_array(find_meshes(c))
	return out
func model(n: String, swap := {}) -> Node3D:
	var s: Node3D = (load("res://assets/models/%s.glb" % n) as PackedScene).instantiate(); return apply(s, swap)
