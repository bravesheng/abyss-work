class_name Fx
## Small particle/mesh effects shared by the world and fishing.
static var _tex := {}
static var lum := 1.0 ## daylight on foam and spray, which are drawn unshaded
static func soft(kind := "dot") -> Texture2D:
	if _tex.has(kind): return _tex[kind]
	var n := 64; var im := Image.create(n, n, true, Image.FORMAT_RGBA8); var fn := FastNoiseLite.new(); fn.frequency = 0.07
	for y in n:
		for x in n:
			var p := Vector2(x + 0.5, y + 0.5) / n * 2.0 - Vector2.ONE; var r := p.length(); var a := 0.0
			match kind:
				"dot": a = pow(clampf(1.0 - r, 0, 1), 1.6)
				"drop": a = smoothstep(1.0, 0.6, r) * (0.45 + 0.55 * smoothstep(0.2, 0.9, r))
				"ring": a = exp(-pow((r - 0.78) * 9.0, 2.0))
				"flame": a = smoothstep(1.0, 0.15, Vector2(p.x * (1.35 + p.y * -0.5), p.y * 0.95 + 0.05).length()) * (0.7 + fn.get_noise_2d(x * 3, y * 2) * 0.5)
				"spark": a = clampf(0.02 / (absf(p.x) + 0.02) * 0.02 / (absf(p.y) + 0.02) * 6.0 * (1.0 - r) + pow(clampf(1.0 - r * 2.2, 0, 1), 2.0), 0, 1) * (1.0 if r <= 1.0 else 0.0)
			im.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0, 1)))
	im.generate_mipmaps(); _tex[kind] = ImageTexture.create_from_image(im); return _tex[kind]
static func mat(kind: String, add := true, stretch := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if add else BaseMaterial3D.BLEND_MODE_MIX
	m.albedo_texture = soft(kind); m.vertex_color_use_as_albedo = true; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true; m.render_priority = 6; m.disable_fog = add; if not add: m.albedo_color = Color(lum, lum, lum)
	return m
static func ramp(cols: Array) -> Gradient:
	var g := Gradient.new(); var o := PackedFloat32Array(); var c := PackedColorArray()
	for i in cols.size(): o.append(float(i) / (cols.size() - 1)); c.append(cols[i])
	g.offsets = o; g.colors = c; return g
static func curve(pts: Array) -> Curve:
	var c := Curve.new(); c.max_value = 4.0
	for i in pts.size(): c.add_point(Vector2(float(i) / (pts.size() - 1), pts[i]))
	return c
static func parts(kind: String, n: int, life: float, size: float, cols: Array, o := {}) -> CPUParticles3D:
	var p := CPUParticles3D.new(); var q := QuadMesh.new(); q.size = Vector2(size, size * float(o.get("aspect", 1.0))); q.material = mat(kind, o.get("add", true)); p.mesh = q; p.amount = n; p.lifetime = life; p.color_ramp = ramp(cols); p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.direction = o.get("dir", Vector3.UP); p.spread = o.get("spread", 20.0); p.initial_velocity_min = o.get("v0", 0.5); p.initial_velocity_max = o.get("v1", 1.0); p.gravity = o.get("g", Vector3.ZERO); p.scale_amount_min = o.get("s0", 0.7); p.scale_amount_max = o.get("s1", 1.3); p.scale_amount_curve = curve(o.get("curve", [1.0, 1.0])); p.local_coords = o.get("local", false)
	p.angle_min = o.get("ang0", 0.0); p.angle_max = o.get("ang1", 0.0); p.angular_velocity_min = -float(o.get("rot", 0.0)); p.angular_velocity_max = float(o.get("rot", 0.0)); p.damping_min = o.get("damp", 0.0); p.damping_max = o.get("damp", 0.0)
	if o.has("sphere"): p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = o.sphere
	if o.has("ring"): p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; p.emission_ring_axis = Vector3.UP; p.emission_ring_radius = o.ring; p.emission_ring_inner_radius = float(o.ring) * 0.85; p.emission_ring_height = 0.02
	if o.has("box"): p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = o.box
	if o.get("once", false): p.one_shot = true; p.explosiveness = o.get("expl", 0.95); p.emitting = false
	return p
static func flame() -> Node3D:
	var r := Node3D.new(); r.add_child(parts("flame", 22, 0.75, 0.42, [Color(1.0, 0.75, 0.25, 0.0), Color(1.0, 0.55, 0.12, 0.75), Color(0.95, 0.22, 0.05, 0.5), Color(0.5, 0.05, 0.02, 0.0)], {sphere = 0.17, v0 = 0.55, v1 = 1.0, curve = [0.7, 1.0, 0.25], ang0 = -12.0, ang1 = 12.0, aspect = 1.5}))
	r.add_child(parts("dot", 12, 1.6, 0.035, [Color(1, 0.8, 0.4, 1), Color(1, 0.4, 0.1, 0.9), Color(1, 0.2, 0.0, 0)], {sphere = 0.2, v0 = 0.7, v1 = 1.5, spread = 28.0})); var s := parts("dot", 14, 3.6, 0.55, [Color(0.6, 0.6, 0.62, 0), Color(0.62, 0.62, 0.65, 0.13), Color(0.7, 0.72, 0.75, 0)], {add = false, sphere = 0.12, v0 = 0.6, v1 = 0.9, spread = 9.0, curve = [0.5, 1.5, 3.0], rot = 20.0, g = Vector3(0.12, 0, 0.08)}); s.position.y = 0.9; r.add_child(s); return r
static func splash(parent: Node, pos: Vector3, k := 1.0) -> void:
	var r := Node3D.new(); parent.add_child(r); r.global_position = pos
	r.add_child(parts("drop", int(26 * k) + 6, 0.85, 0.075 * (0.7 + k * 0.5), [Color(0.95, 1, 1, 0.95), Color(0.85, 0.97, 1, 0.8), Color(0.85, 0.97, 1, 0)], {add = false, dir = Vector3.UP, spread = 34.0, v0 = 1.6 * k + 0.6, v1 = 3.6 * k + 0.9, g = Vector3(0, -9.8, 0), sphere = 0.08 * k, once = true}))
	r.add_child(parts("dot", int(9 * k) + 4, 0.7, 0.5 * k, [Color(0.95, 1, 1, 0.55), Color(0.95, 1, 1, 0)], {add = false, spread = 60.0, v0 = 0.4, v1 = 1.3 * k, g = Vector3(0, -2.0, 0), sphere = 0.12 * k, curve = [0.6, 1.6], once = true}))
	for i in 2: r.add_child(ripple(0.5 + k * (0.9 + i * 0.7), 1.1 + i * 0.4))
	for c in r.get_children():
		if c is CPUParticles3D: c.emitting = true
	r.get_tree().create_timer(2.2).timeout.connect(r.queue_free)
static func ripple(size: float, life: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2.ONE * 2.0; mi.mesh = q; var m := mat("ring", false); m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED; m.albedo_color = Color(0.93 * lum, lum, lum, 0.7); m.vertex_color_use_as_albedo = false; mi.material_override = m; mi.position.y = 0.05; mi.scale = Vector3.ONE * 0.1; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.ready.connect(func() -> void: var tw := mi.create_tween().set_parallel(); tw.tween_property(mi, "scale", Vector3.ONE * size, life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_property(m, "albedo_color:a", 0.0, life)); return mi
