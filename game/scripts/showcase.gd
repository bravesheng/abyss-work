class_name Showcase extends TextureRect
## A small lit underwater stage for one specimen or tool. Drag to turn it.
var vp: SubViewport
var pivot: Node3D
var cam: Camera3D
var item: Node3D
var ring: RingFx
var yaw := 0.0
var idle := 1.0 ## auto-turn speed
var sway := false ## swing instead of a full turn
var hold := false
var mark: Label ## the big "?" of an uncollected page
var _v := 0.0; var _pitch := 0.0; var _t := 0.0; var bg: ShaderMaterial; var snow: CPUParticles3D
func _init() -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE; stretch_mode = TextureRect.STRETCH_SCALE; mouse_filter = Control.MOUSE_FILTER_STOP; process_mode = Node.PROCESS_MODE_ALWAYS
	vp = SubViewport.new(); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var env := Environment.new(); var sky := Sky.new(); sky.sky_material = Mats.make("abyss_sky"); sky.radiance_size = Sky.RADIANCE_SIZE_128; env.sky = sky; env.background_mode = Environment.BG_SKY; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 1.5; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; env.glow_enabled = true; env.glow_intensity = 0.6; env.glow_bloom = 0.04; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	cam = Camera3D.new(); cam.fov = 32.0; cam.position = Vector3(0, 0.12, 3.0); vp.add_child(cam); cam.look_at_from_position(cam.position, Vector3.ZERO)
	var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(60, 26); q.mesh = m; bg = Mats.make("abyss_bg", {noise_t = Mats.noise, rays = 0.45}); bg.render_priority = -100; q.material_override = bg; q.position = Vector3(0, 0, -40); cam.add_child(q)
	var k := DirectionalLight3D.new(); k.light_color = Color(1.0, 0.96, 0.88); k.light_energy = 1.9; k.rotation = Vector3(-0.85, 0.55, 0); vp.add_child(k)
	var f := DirectionalLight3D.new(); f.light_color = Color(0.35, 0.75, 1.0); f.light_energy = 0.75; f.rotation = Vector3(0.35, -2.3, 0); vp.add_child(f)
	pivot = Node3D.new(); vp.add_child(pivot); snow = Fx.parts("dot", 36, 7.0, 0.018, [Color(0.8, 1, 1, 0), Color(0.8, 1, 1, 0.55), Color(0.8, 1, 1, 0)], {box = Vector3(1.8, 1.0, 1.2), v0 = 0.02, v1 = 0.07, spread = 80.0}); snow.preprocess = 6.0; vp.add_child(snow)
	mark = Ui.shade(Ui.lab("？", 230, Color(0.78, 0.93, 0.97, 0.80), true), 18, Color(0, 0.05, 0.08, 0.5)); Ui.full(mark); mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; mark.visible = false; add_child(mark)
	texture = vp.get_texture(); resized.connect(_fit)
func _ready() -> void: _fit()
func _fit() -> void:
	if not is_inside_tree() or size.x < 8.0: return
	var k := get_viewport().get_screen_transform().get_scale().x; var s := size * k; var cap := 1400.0; if maxf(s.x, s.y) > cap: s *= cap / maxf(s.x, s.y)
	vp.size = Vector2i(s)
func clear() -> void:
	if item: item.queue_free(); item = null
	if ring: ring.queue_free(); ring = null
	mark.visible = false; hold = false; _t = 0.0; yaw = 0.0; _pitch = 0.0; _v = 0.0
func fish(sp: String, g := 0, sil := false, cooked := false, mut := 0) -> void:
	clear(); sway = true; item = Fishing.fish_model(sp, mut); pivot.add_child(item); var m: ShaderMaterial = item.get_meta("mat"); m.set_shader_parameter("wag_speed", 4.5); m.set_shader_parameter("silhouette", 1.0 if sil else 0.0); m.set_shader_parameter("cooked", 0.85 if cooked else 0.0); if sil: m.set_shader_parameter("rim_k", 0.5)
	for c: Array in [["top", Color(0.10, 0.44, 0.56), Color(0.62, 0.30, 0.12)], ["mid", Color(0.03, 0.20, 0.30), Color(0.22, 0.09, 0.045)], ["bot", Color(0.004, 0.02, 0.045), Color(0.05, 0.02, 0.012)]]: bg.set_shader_parameter(c[0], c[2] if cooked else c[1])
	bg.set_shader_parameter("rays", 0.0 if cooked else 0.45); snow.visible = not cooked
	item.scale = Vector3.ONE * (1.32 if sp != "crab" else 1.05); yaw = -0.25
	if g > 0: ring = RingFx.create(g, 0.60, true); pivot.add_child(ring); ring.rotation = Vector3(0.30, 0, 0.10)
func unknown() -> void: clear(); mark.visible = true; snow.visible = true; for c: Array in [["top", Color(0.10, 0.44, 0.56)], ["mid", Color(0.03, 0.20, 0.30)], ["bot", Color(0.004, 0.02, 0.045)]]: bg.set_shader_parameter(c[0], c[1])
func rings(g: int, st := 0) -> void: clear(); sway = true; ring = RingFx.create(g, 0.62, true, st); pivot.add_child(ring); ring.rotation = Vector3(1.12, 0, 0)
func model(n: String) -> void:
	clear(); sway = false; item = Node3D.new(); pivot.add_child(item); var m := Mats.model(n); item.add_child(m); var bb := AABB(); var first := true
	for mi in Mats.find_meshes(m):
		var x := Transform3D.IDENTITY; var p: Node = mi
		while p != m and p is Node3D: x = (p as Node3D).transform * x; p = p.get_parent()
		var b := x * mi.mesh.get_aabb(); bb = b if first else bb.merge(b); first = false
	var s := 1.25 / maxf(bb.size.x, maxf(bb.size.y, bb.size.z)); m.position = -bb.get_center()
	item.scale = Vector3.ONE * s; yaw = 0.8
	if n.begins_with("rod"): item.basis = Basis(Vector3.BACK, 0.62) * Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(item.scale * 1.55); yaw = 0.0; sway = true
	elif n.begins_with("spear"): item.basis = Basis(Vector3.BACK, 0.35) * Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(item.scale * 1.25); yaw = 0.0; sway = true
	elif n.begins_with("boat"): _pitch = 0.32
	elif n.begins_with("sub"): _pitch = 0.18; yaw = PI + 0.75; item.scale *= 1.08
	elif n.begins_with("fruit"): _pitch = 0.16; item.scale *= 0.86; yaw = PI - 0.35 if n == "fruit13" else 0.35; sway = n == "fruit13"
	elif n.begins_with("house"): _pitch = 0.20; yaw = PI + 0.55; sway = true; item.scale *= 1.05
	elif n == "aqua" or n == "guild": _pitch = 0.14; yaw = PI - 0.35; sway = true; item.scale *= 1.25
	elif n == "reborn": _pitch = 0.34; item.scale *= 0.95
	elif n.begins_with("sushi") and n != "sushi_plate": _pitch = 0.16; yaw = PI - 0.35; sway = true; item.scale *= 1.25
	elif n == "coffin": _pitch = 0.34; yaw = PI + 0.42; sway = true
	elif n.begins_with("g_"): _pitch = 0.16; yaw = PI + 0.30; sway = true; item.scale *= 0.86
	elif n == "chef": yaw = PI + 0.3; sway = true
	elif n == "junk_eye": yaw = PI + 0.25; sway = true; item.scale *= 0.80
	elif n.begins_with("chest"): _pitch = 0.34; yaw = PI + 0.42; sway = true; item.scale *= 0.92
	elif n.begins_with("junk") or n.begins_with("mat_"): _pitch = 0.42; item.scale *= 0.86 if n != "junk_bottle" else 0.72
	elif n == "mask": yaw = PI + 0.4; item.scale *= 0.75
func plate(sp: String) -> void: model("sushi_plate"); _pitch = 0.62; World.tint_plate(item, sp)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: yaw += e.relative.x * 0.009; _v = e.relative.x * 0.009 * 40.0; _pitch = clampf(_pitch + e.relative.y * 0.006, -0.9, 0.9); idle = 0.0; accept_event()
func _process(dt: float) -> void:
	_t += dt; idle = minf(1.0, idle + dt * 0.25) if not hold else lerpf(idle, 0.0, 1.0 - exp(-dt * 6.0)); _v = lerpf(_v, 0.0, 1.0 - exp(-dt * 4.0)); yaw += _v * dt * 0.4
	if not sway: yaw += dt * 0.45 * idle
	var w := sin(_t * 0.55) * 0.42 * idle if sway else 0.0; pivot.rotation = Vector3(_pitch, yaw + w, 0); pivot.position.y = sin(_t * 0.9) * 0.018
