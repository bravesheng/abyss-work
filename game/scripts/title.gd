class_name Title extends Node3D
## Title: a big fish inside a golden 魚環 above the sand, as drawn on the sheet for 1.5.0, then the other collected grades in turn.
signal chosen(id: String)
var cam: Camera3D
var ring: RingFx
var glow: OmniLight3D
var ui: Control
var cap: Label
var fishes: Array[Dictionary] = []
var t := 0.0
var g := 6
var pool: Array[int] = [6] ## gold first, then the grades already collected
var hero: Node3D
var hold := false
func _ready() -> void:
	var env := Environment.new(); var sky := Sky.new(); sky.sky_material = Mats.make("abyss_sky", {k = 0.9}); sky.radiance_size = Sky.RADIANCE_SIZE_128; env.sky = sky; env.background_mode = Environment.BG_SKY; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 0.6; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; env.glow_enabled = Quality.tier > 0; env.glow_intensity = 0.7; env.glow_bloom = 0.05; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true; env.fog_light_color = Color(0.010, 0.082, 0.132); env.fog_density = 0.075; env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; add_child(we); cam = Camera3D.new(); cam.fov = 45.0; cam.far = 200.0; add_child(cam); cam.make_current(); cam.look_at_from_position(Vector3(0, 1.25, 8.6), Vector3(0, 0.45, 0))
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(150, 86); q.mesh = qm; q.material_override = Mats.make("abyss_bg", {noise_t = Mats.noise, rays = 0.5, fall = 4.2, src = Vector2(0.44, 1.10), top = Color(0.10, 0.44, 0.56), mid = Color(0.012, 0.105, 0.165), bot = Color(0.008, 0.07, 0.115), hor = 0.72}); q.material_override.render_priority = -100; q.position = Vector3(0, 0, -100); cam.add_child(q)
	var k := DirectionalLight3D.new(); k.light_color = Color(0.62, 0.92, 1.0); k.light_energy = 0.95; k.rotation = Vector3(-1.05, 0.35, 0); add_child(k)
	ring = RingFx.create(6, 1.02, true); add_child(ring); ring.position = Vector3(0, -1.72, 1.6); ring.rotation = Vector3(0.42, 0, 0.05); glow = OmniLight3D.new(); glow.omni_range = 7.0; glow.light_energy = 2.4; glow.position = Vector3(0, -1.2, 1.9); add_child(glow); hero = Fishing.fish_model("bream"); add_child(hero); hero.scale = Vector3.ONE * 1.58; hero.position = Vector3(0, -1.62, 1.6); (hero.get_meta("mat") as ShaderMaterial).set_shader_parameter("wag_speed", 3.2)
	var hz := MeshInstance3D.new(); var hq := QuadMesh.new(); hq.size = Vector2(60, 5.5); hz.mesh = hq; var gt := GradientTexture2D.new(); gt.gradient = Fx.ramp([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)]); gt.fill_from = Vector2(0, 0); gt.fill_to = Vector2(0, 1)
	var hm := StandardMaterial3D.new(); hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hm.albedo_texture = gt; hm.albedo_color = Color(0.018, 0.115, 0.175); hm.disable_fog = true; hz.material_override = hm; hz.position = Vector3(0, -1.9, -9.5); add_child(hz)
	var rk: Node3D = (load("res://assets/models/rocks.glb") as PackedScene).instantiate(); var ms: Array[Mesh] = []
	for mi in Mats.find_meshes(rk): ms.append(mi.mesh)
	rk.free(); var rng := RandomNumberGenerator.new(); rng.seed = 5
	for i in 22:
		var x := rng.randf_range(-10.5, 10.5); var z := rng.randf_range(-7.0, 3.0); var s := rng.randf_range(0.5, 1.5) * (1.0 + absf(x) * 0.13); if absf(x) < 2.4 and z > -2.5: s *= 0.35
		var mi := MeshInstance3D.new(); mi.mesh = ms[i % 4]; mi.material_override = Mats.lib.rock; mi.position = Vector3(x, -2.55 - s * 0.25, z); mi.rotation.y = rng.randf() * TAU; mi.scale = Vector3.ONE * s; add_child(mi)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(44, 26); fl.mesh = pm; var sm := StandardMaterial3D.new(); sm.albedo_texture = Mats.t("sand_a"); sm.albedo_color = Color(0.42, 0.52, 0.55); sm.normal_enabled = true; sm.normal_texture = Mats.t("sand_n"); sm.uv1_scale = Vector3(9, 6, 1); sm.roughness = 1.0; fl.material_override = sm; fl.position = Vector3(0, -2.6, -4); add_child(fl)
	var pl: Node3D = (load("res://assets/models/plants.glb") as PackedScene).instantiate(); var km: Mesh = null
	for mi in Mats.find_meshes(pl): if mi.name == "Kelp": km = mi.mesh
	pl.free()
	for i in 16: var sd := -1.0 if i % 2 else 1.0; var mi := MeshInstance3D.new(); mi.mesh = km; mi.material_override = Mats.lib.leaf; mi.position = Vector3(sd * rng.randf_range(3.7, 8.5), -2.6, rng.randf_range(-5.5, 1.5)); mi.rotation.y = rng.randf() * TAU; mi.scale = Vector3.ONE * rng.randf_range(0.6, 1.0); add_child(mi)
	var sn := Fx.parts("dot", 130, 14.0, 0.035, [Color(0.75, 0.95, 1, 0), Color(0.75, 0.95, 1, 0.5), Color(0.75, 0.95, 1, 0)], {box = Vector3(8, 4.2, 5), v0 = 0.03, v1 = 0.12, spread = 90.0, s0 = 0.4, s1 = 1.5}); sn.preprocess = 12.0; add_child(sn)
	var bb := Fx.parts("ring", 26, 6.0, 0.07, [Color(0.8, 1, 1, 0), Color(0.8, 1, 1, 0.7), Color(0.8, 1, 1, 0)], {box = Vector3(1.6, 0.1, 1.0), v0 = 0.5, v1 = 1.0, spread = 8.0, s0 = 0.3, s1 = 1.3}); bb.position = Vector3(0, -2.0, 0); add_child(bb)
	for i in 11: _fish("mackerel", 2.7 + rng.randf() * 1.7, rng.randf_range(-0.5, 1.6), i * 0.19 + rng.randf() * 0.12, 0.30, rng.randf_range(0.55, 0.75))
	_fish("bream", 3.1, -0.65, 3.4, -0.17, 1.15); _fish("bream", 4.6, 0.7, 0.4, -0.13, 1.0); _fish("shrimp", 2.0, -1.35, 2.0, 0.12, 0.42); _fish("flounder", 3.7, -1.65, 5.2, 0.14, 1.0)
	for i in range(1, 16): if i != 6 and Game.codex.ring.has(str(i)): pool.append(i)
	_ui(); _grade(6); Sfx.music("title")
func _fish(sp: String, r: float, y: float, a: float, v: float, s: float) -> void:
	var n := Fishing.fish_model(sp); add_child(n); n.scale = Vector3.ONE * s; var m: ShaderMaterial = n.get_meta("mat"); m.set_shader_parameter("wag_speed", 9.0 if sp == "mackerel" else 5.0); m.set_shader_parameter("phase", a * 9.0); fishes.append({n = n, r = r, y = y, a = a, v = v, s = s, sp = sp})
func _ui() -> void:
	var L := CanvasLayer.new(); L.layer = 1; add_child(L); ui = Control.new(); Ui.full(ui); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; L.add_child(ui)
	var lg := Ui.tex("res://assets/ui/logo.png", Vector2.ZERO); lg.material = Mats.make("ui_logo"); lg.set_anchors_preset(Control.PRESET_CENTER_TOP); lg.size = Vector2(1120, 362); lg.position = Vector2(-560, 52); ui.add_child(lg)
	var box := VBoxContainer.new(); box.add_theme_constant_override("separation", 26); box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); box.grow_horizontal = Control.GROW_DIRECTION_BOTH; box.offset_top = 440; ui.add_child(box); var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 40); row.alignment = BoxContainer.ALIGNMENT_CENTER; box.add_child(row)
	var low := HBoxContainer.new(); low.add_theme_constant_override("separation", 40); low.alignment = BoxContainer.ALIGNMENT_CENTER; box.add_child(low)
	for b: Array in [["存檔", "paper", "save"], ["開始", "red", "start"], ["圖鑑", "paper", "codex"], ["排行", "paper", "board"], ["朋友", "paper", "friends"]]:
		var bt := Ui.btn(b[0], b[1], func() -> void: chosen.emit(b[2]), 54 if b[2] == "start" else 42); bt.name = b[2]; bt.custom_minimum_size = Vector2(320, 136) if b[2] == "start" else Vector2(250, 112); bt.size_flags_vertical = Control.SIZE_SHRINK_CENTER; (low if b[2] in ["board", "friends"] else row).add_child(bt); if b[2] == "friends": pals = bt; Net.friends_changed.connect(_mail); _mail()
	cap = Ui.shade(Ui.lab("", 28, Ui.FOAM), 6); cap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); cap.offset_top = -78; cap.offset_bottom = -36; cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ui.add_child(cap)
	var st := Button.new(); st.name = "gear"; st.focus_mode = Control.FOCUS_NONE; st.position = Vector2(40, 40); st.size = Vector2(112, 112); st.pressed.connect(func() -> void: Sfx.play("click"); chosen.emit("settings")); st.draw.connect(_gear.bind(st)); ui.add_child(st)
	for k in ["normal", "hover", "pressed"]: st.add_theme_stylebox_override(k, Ui.box(Color(0.02, 0.12, 0.18, 0.45 if k != "pressed" else 0.8), Color(Ui.FOAM, 0.55), 2, 20, 8))
	who = VBoxContainer.new(); who.add_theme_constant_override("separation", 4); who.position = Vector2(46, 164); who.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(who); Net.changed.connect(_who); _who()
	var ver := Ui.shade(Ui.lab(Ui.version(), 26, Color(Ui.FOAM, 0.85)), 6); ver.name = "version"; ver.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); ver.offset_left = -340; ver.offset_top = -78; ver.offset_right = -44; ver.offset_bottom = -36; ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; ui.add_child(ver)
	ui.modulate.a = 0.0; create_tween().tween_property(ui, "modulate:a", 1.0, 1.0).set_delay(0.3)
var who: VBoxContainer
func _who() -> void: ## whose save 開始 will open
	Ui.clear(who); var d := Game.slot_info(Net.slot); if d.is_empty() and not Net.named(): return
	if Net.named(): who.add_child(Ui.shade(Ui.lab(Net.my_name(), 40, Color("#fff3c4"), true), 8))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; who.add_child(h)
	if not d.is_empty(): h.add_child(Ui.shade(Ui.lab("%sLV %d" % ["%d轉 " % int(d.get("turns", 0)) if int(d.get("turns", 0)) > 0 else "", int(d.get("lv", 1))], 32, Ui.FOAM, true), 8))
	if Net.badge() > 0: h.add_child(Online.badge(Net.badge(), 24))
var pals: Button ## 朋友, with a number when somebody asked or wrote
var _look := 2.0
func _mail() -> void:
	for c in pals.get_children(): if c.has_meta("dot"): c.queue_free()
	if Net.mail() > 0: var d := Online.dot(Net.mail()); d.set_meta("dot", true); pals.add_child(d); d.position = Vector2(pals.custom_minimum_size.x - 34.0, -16.0)
func _gear(c: Control) -> void: ## the wheel of a ship
	var o := c.size * 0.5; var b := Color(0.03, 0.17, 0.24)
	for i in 8: var d := Vector2.from_angle(i * TAU / 8.0 + TAU / 16.0); c.draw_line(o + d * 9.0, o + d * 37.0, Ui.FOAM, 6.0, true); c.draw_line(o + d * 36.0, o + d * 45.0, Ui.FOAM, 9.5, true); c.draw_circle(o + d * 45.5, 5.2, Ui.FOAM, true, -1, true)
	c.draw_arc(o, 27.0, 0.0, TAU, 48, Ui.FOAM, 8.0, true); c.draw_arc(o, 27.0, 0.0, TAU, 48, Color(b, 0.55), 1.6, true); c.draw_circle(o, 11.0, Ui.FOAM, true, -1, true); c.draw_circle(o, 4.6, b, true, -1, true)
func _grade(n: int) -> void: g = n; ring.set_grade(n); var c := Color(Db.RINGS[n - 1].a).lerp(Color(Db.RINGS[n - 1].b), 0.4); glow.light_color = c.lightened(0.15) if n not in [4, 15] else Color("#b98f3c") if n == 15 else Color("#6d64a8"); cap.text = "魚環第 %d 級　%s" % [n, Db.RINGS[n - 1].name] if Game.codex.ring.has(str(n)) else ""
func _process(dt: float) -> void:
	if Net.named(): _look -= dt; if _look < 0.0: _look = 45.0; Net.fetch_friends()
	t += dt; var c := fmod(t, 6.0); var f := smoothstep(0.0, 0.9, c) * (1.0 - smoothstep(5.4, 6.0, c)); var n := pool[int(t / 6.0) % pool.size()]; if n != g and not hold: _grade(n)
	if hold: f = 1.0
	hero.position.y = -1.24 + sin(t * 0.8) * 0.05; hero.rotation.y = sin(t * 0.35) * 0.22; ring.position.y = hero.position.y - 0.12; ring.setp("fade", f * (0.72 if g == 1 else 0.92)); ring.setp("burst", clampf(c / 1.4, 0.0, 1.0) if c < 1.4 else 0.0); glow.light_energy = 2.4 * f; cap.modulate.a = f; ring.rotation.y = t * 0.05
	cam.position = Vector3(sin(t * 0.13) * 0.35, 1.25 + sin(t * 0.17) * 0.12, 8.6); cam.look_at(Vector3(0, 0.45, 0))
	for o in fishes: var a: float = o.a + t * o.v; var w := sin(t * 0.5 + o.a * 5.0); var r: float = o.r + w * 0.18; o.n.position = Vector3(cos(a) * r * 1.25, o.y + sin(t * 0.7 + o.a * 3.0) * 0.12, sin(a) * r * 0.8); var d := Vector3(-sin(a) * 1.25, w * 0.05, cos(a) * 0.8).normalized() * signf(o.v); var z := (-d).cross(Vector3.UP).normalized(); o.n.basis = Basis(-d, z.cross(-d), z).scaled(Vector3.ONE * o.s) if o.sp != "flounder" else Basis(-d, z.cross(-d), z).rotated(d, 1.32).scaled(Vector3.ONE * o.s)
