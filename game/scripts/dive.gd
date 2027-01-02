class_name Dive extends Node3D
## 下潛: a diver with 潛水鏡 and 魚叉 (from 1 m), or a 潛水艇 with its 機械魚叉 (needed below 200 m).
## Uses real sea coordinates, y = -depth. Pressure grows with depth; past the limit the gauge fills and forces a return.
signal landed(fish: Dictionary)
signal over(why: String)
var p: Player; var world: World; var hud: Hud
var sub := -1 ## index in Db.SUBS, -1 = diver
var state := "idle" ## idle, shoot, fight, land, over
var t := 0.0
var age := 0.0
var tug: Tug
var sp := ""
var me: float: get = _me
var surge: float: get = _sg
var pos := Vector3.ZERO; var vel := Vector3.ZERO
var strain := 0.0 ## 0..1 while pulling, for camera and pose
var press := 0.0 ## 水壓 gauge 0..1
var limit := 30.0
var deepest := 0.0
var aim := {} ## fish under the crosshair
var fishes: Array[Dictionary] = []
var items: Array[Dictionary] = [] ## 垃圾, 寶箱 and eyeballs that can be picked up
var env: Environment; var key: DirectionalLight3D; var bg: MeshInstance3D; var ground: MeshInstance3D; var surf: MeshInstance3D; var snow: CPUParticles3D; var mist: CPUParticles3D; var bub: CPUParticles3D; var shafts: Node3D; var beds: Node3D
var body: Node3D; var rig: Rig; var gun: Node3D; var bolt: Node3D; var line: MeshInstance3D; var lamps: Array[SpotLight3D] = []; var beams: Array[ShaderMaterial] = []; var fill: OmniLight3D
var _S := {}; var _hit := {}; var _from := Vector3.ZERO; var _to := Vector3.ZERO; var _cool := 0.0; var _cell := Vector2i(99999, 0); var _face := PI; var _tilt := 0.0; var _cp := Vector3.ZERO; var _cl := Vector3.ZERO; var _snap := true; var _warn := 0.0; var _breath := 1.5; var _dread := 18.0; var _laugh := 4.0; var _bell := 5.0; var _cry := 2.0; var _dark := 0.0; var _d0 := 6.0; var _mesh := {}; var _next := 0.0; var _inext := 0.5; var _layer := -1; var _said := {}; var _eye := Vector3.ZERO ## point the camera orbits: things in front of it are mid-screen
const DIVER := 4.4
const LIGHT_AT := {bones = Vector3(-0.06, 0.0, 0.14), barrel = Vector3(-0.28, 0.16, 0.14), loosejaw = Vector3(-0.28, 0.02, 0.14), pelican = Vector3(-0.40, 0.0, 0.10), tubeworm = Vector3(0.0, 0.0, 0.16), warden = Vector3(-0.44, 0.0, 0.12)}
const DIM := {ghost = 0.40, bones = 0.55, isopod = 0.60, eyeel = 0.60, scope = 0.34, urchin = 0.80, swallower = 0.52, barrel = 0.50, sail = 0.38, pelican = 0.30, loosejaw = 0.36, ares = 0.36, lizard = 0.34, tubeworm = 0.26, clapper = 0.34, voice = 0.34, anchor = 0.42, warden = 0.32, tremor = 0.36} ## pale skins would burn out in the lamps
const RIM := {ghost = 0.16, bones = 0.12, isopod = 0.26, eyeel = 0.24, scope = 0.12, urchin = 0.30, swallower = 0.30, barrel = 0.30, sail = 0.16, pelican = 0.13, loosejaw = 0.16, ares = 0.22, lizard = 0.20, tubeworm = 0.14, clapper = 0.20, voice = 0.20, anchor = 0.22, warden = 0.20, tremor = 0.22}
func _me() -> float: return tug.me if tug else 0.0
func _sg() -> float: return tug.surge if tug else 0.0
func depth() -> float: return -pos.y
func lit() -> float: return depth() + 175.0 * world.night ## at night the shallows are as dark as the deep
func armed() -> bool: return sub >= 0 or Game.s.spear >= 0
func reach() -> float: return _S.reach if sub >= 0 else (Db.SPEARS[Game.s.spear].reach if Game.s.spear >= 0 else 0.0)
func power() -> float: return (_S.power if sub >= 0 else Db.SPEARS[Game.s.spear].power) * Game.strength()
static func water(d: float) -> Color: ## never fully black, shapes must stay readable. 溺流黑潮 swallows the blue and glows a dull red near the bottom
	return Color(0.055 * exp(-d / 14.0) + 0.030, 0.265 * exp(-d / 78.0) + 0.112, 0.300 * exp(-d / 112.0) + 0.170).lerp(Color(0.030, 0.088, 0.138), smoothstep(930.0, 1120.0, d)).lerp(Color(0.230, 0.050, 0.066), 0.88 * smoothstep(1330.0, 1620.0, d)).lerp(Color(0.205, 0.225, 0.238), smoothstep(1730.0, 1880.0, d)).lerp(Color(0.078, 0.196, 0.150), smoothstep(3120.0, 3290.0, d)).lerp(Color(0.300, 0.058, 0.050), 0.92 * smoothstep(3620.0, 4020.0, d)) # 死音盲區: grey, nothing in it. 沉鐘海溝: green like an old bell, and below that the colour of blood

func setup(pl: Player, k: int, at: Vector3) -> void:
	p = pl; world = p.world; hud = p.hud; sub = k; pos = at; process_priority = 1; if sub >= 0: _S = Db.SUBS[sub]
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; env.fog_enabled = true; env.fog_sky_affect = 0.0; env.glow_enabled = Quality.tier > 0; env.glow_intensity = 0.7; env.glow_bloom = 0.04; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE; env.adjustment_enabled = true; env.adjustment_contrast = 1.04; env.adjustment_saturation = 1.06
	key = DirectionalLight3D.new(); key.rotation = Vector3(-1.25, 0.4, 0); add_child(key)
	bg = MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 120.0; sm.height = 240.0; sm.radial_segments = 24; sm.rings = 12; bg.mesh = sm; bg.material_override = Mats.make("deep_bg"); bg.material_override.render_priority = -100; bg.top_level = true; add_child(bg)
	ground = MeshInstance3D.new(); ground.mesh = _grid(); var gm := Mats.make("seabed", {height_tex = Sea.tex, noise_t = Mats.noise, caustic_t = Mats.t("caustic")}); for n: String in ["sand", "rock"]: gm.set_shader_parameter(n + "_a", Mats.t(n + "_a")); gm.set_shader_parameter(n + "_n", Mats.t(n + "_n"))
	ground.material_override = gm; add_child(ground)
	surf = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(220, 220); pm.subdivide_width = 40; pm.subdivide_depth = 40; surf.mesh = pm; surf.material_override = Mats.make("undersea", {nrm_tex = Mats.t("sea_n")}); add_child(surf)
	snow = Fx.parts("dot", [60, 90, 130][Quality.tier], 9.0, 0.03, [Color(0.8, 1, 1, 0), Color(0.8, 1, 1, 0.42), Color(0.8, 1, 1, 0)], {box = Vector3(11, 7, 11), v0 = 0.02, v1 = 0.12, spread = 180.0, g = Vector3(0, -0.01, 0), s0 = 0.3, s1 = 1.4}); snow.preprocess = 8.0; add_child(snow)
	mist = Fx.parts("dot", [9, 14, 20][Quality.tier], 11.0, 4.6, [Color(0.34, 0.012, 0.010, 0), Color(0.30, 0.010, 0.010, 0.20), Color(0.24, 0.006, 0.008, 0)], {add = false, box = Vector3(10, 6, 10), v0 = 0.05, v1 = 0.22, spread = 180.0, s0 = 0.6, s1 = 1.5, curve = [0.6, 1.3, 1.9]}); mist.preprocess = 10.0; mist.visible = false; add_child(mist) # the water is not only dirty down there
	bub = Fx.parts("ring", 16, 3.2, 0.07, [Color(0.85, 1, 1, 0), Color(0.85, 1, 1, 0.75), Color(0.85, 1, 1, 0)], {sphere = 0.12, v0 = 0.7, v1 = 1.4, spread = 16.0, s0 = 0.3, s1 = 1.4, curve = [0.6, 1.5]}); add_child(bub)
	shafts = Node3D.new(); add_child(shafts); var qm := QuadMesh.new(); qm.size = Vector2(12, 40); qm.center_offset = Vector3(0, -20, 0); var sh := Mats.make("shaft", {noise_t = Mats.noise}); shafts.set_meta("m", sh)
	for i in 14: var s := MeshInstance3D.new(); s.mesh = qm; s.material_override = sh; s.extra_cull_margin = 60.0; shafts.add_child(s)
	beds = Node3D.new(); add_child(beds); _load_beds()
	line = MeshInstance3D.new(); line.mesh = ImmediateMesh.new(); line.top_level = true; var lm := StandardMaterial3D.new(); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lm.albedo_color = Color(0.85, 0.95, 1.0, 0.8); lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; lm.cull_mode = BaseMaterial3D.CULL_DISABLED; line.material_override = lm; add_child(line)
	bolt = Mats.model("bolt"); bolt.top_level = true; bolt.visible = false; add_child(bolt); _build_body(); _face = p.yaw; p.cam.environment = env; p.cam.far = 190.0; world.submerge(true, [self, p, p.boat] if p.aboard else [self, p]); limit = _S.depth if sub >= 0 else Game.tolerance(); _look(0.0); Sfx.play("plop"); Sfx.play("splash", 0.8, 0.7)
	for i in 40: _spawn(true)
func _build_body() -> void:
	body = Node3D.new(); add_child(body); gun = Node3D.new(); body.add_child(gun)
	if sub < 0:
		rig = Rig.new(); rig.setup("player"); body.add_child(rig); rig.mode = "dive"; var m := Mats.model("mask"); rig.j.Head.add_child(m); m.position = Vector3(0, 0.335, -0.215); m.scale = Vector3.ONE * 1.75; if Game.s.spear >= 0: gun.add_child(Mats.model("spear%d" % (Game.s.spear + 1)))
	var om := OmniLight3D.new(); om.light_color = Color(0.78, 0.94, 1.0); om.omni_range = 11.0 if sub < 0 else 22.0 + _S.L; om.omni_attenuation = 0.9; om.light_specular = 0.2; om.position = Vector3(0, 1.5, 0.6) if sub < 0 else Vector3(0, _S.R + 2.2, _S.L * 0.45); body.add_child(om); fill = om
	if sub < 0: _lamp(Vector3(0.0, 0.2, -0.5), 8.0, 38.0, 34.0, 0.05); return
	var L: float = _S.L; var rd: float = _S.R * _S.dome; var tw: float = _S.get("twin", 0.0); body.add_child(Mats.model(_S.model)); rig = Rig.new(); rig.setup("player"); body.add_child(rig); rig.mode = "sit"; rig.scale = Vector3.ONE * 0.74 * minf(rd / 0.9, 1.15); rig.position = Vector3(-tw, -rd * 0.66, -(L * 0.2 + rd * 0.30))
	gun.position = Vector3(_S.R + tw + 0.18, -_S.R * 0.62, -(L * 0.2 + 0.12 + 1.1 * lerpf(0.7, 1.25, sub / 9.0))); for x: float in [-0.5, 0.5]: _lamp(Vector3(x * rd, rd * 1.02 + 0.1, -(L * 0.2 + rd * 0.25)), 9.0 + sub * 0.5, 60.0 + sub * 2.0, 42.0, 0.20)
func _lamp(at: Vector3, e: float, r: float, ang: float, k: float) -> void:
	var s := SpotLight3D.new(); s.position = at; s.rotation.x = -0.10; s.light_color = Color(0.86, 0.97, 1.0); s.light_energy = e; s.spot_range = r; s.spot_angle = ang; s.spot_attenuation = 0.55; s.spot_angle_attenuation = 0.7; s.light_specular = 0.6; s.set_meta("e", e); body.add_child(s); lamps.append(s)
	var c := MeshInstance3D.new(); var cm := CylinderMesh.new(); var h := r * 0.42; cm.top_radius = 0.07; cm.bottom_radius = tan(deg_to_rad(minf(ang, 34.0) * 0.62)) * h; cm.height = h; cm.cap_top = false; cm.cap_bottom = false; cm.radial_segments = 28; cm.rings = 1; c.mesh = cm; c.position = Vector3(0, 0, -h * 0.5); c.rotation.x = PI * 0.5; var m := Mats.make("beam", {noise_t = Mats.noise, k = k}); m.set_meta("k", k); c.material_override = m; s.add_child(c); beams.append(m)
static func _grid() -> ArrayMesh:
	var h := PackedFloat32Array([0.0]); var st := 1.0
	while h[-1] < 125.0: h.append(h[-1] + st); st = st if h[-1] < 18.0 else st * 1.13
	var ax := PackedFloat32Array(); for i in range(h.size() - 1, 0, -1): ax.append(-h[i])
	ax.append_array(h); var n := ax.size(); var v := PackedVector3Array(); var ix := PackedInt32Array()
	for z in ax: for x in ax: v.append(Vector3(x, 0, z))
	for j in n - 1: for i in n - 1: var a := j * n + i; ix.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.custom_aabb = AABB(Vector3(-130, -4400, -130), Vector3(260, 4410, 260)); return m

# ---- sea-bed scenery: one MultiMesh per kind, refilled from a hash of the cell so it never moves
func _load_beds() -> void:
	for f: String in ["reef", "rocks", "plants", "tolls"]:
		var r: Node3D = (load("res://assets/models/%s.glb" % f) as PackedScene).instantiate(); var i := 0
		for mi in Mats.find_meshes(r):
			var n := String(mi.name) if f != "rocks" else "Rock%d" % i; i += 1; if f == "plants" and n != "Kelp" or f == "rocks" and i > 2: continue
			var m: Mesh = mi.mesh.duplicate(); for q in m.get_surface_count(): var mt := m.surface_get_material(q); m.surface_set_material(q, Mats.lib.get("rock" if f == "rocks" else ("leaf" if f == "plants" else (mt.resource_name if mt else "vcol")), Mats.lib.vcol))
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = m; mm.instance_count = 90; mm.visible_instance_count = 0; var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-5300, -4500, -5300), Vector3(10600, 4600, 10600)); beds.add_child(o); _mesh[n] = mm
		r.free()
func _fill_beds() -> void:
	var c := Vector2i(floori(pos.x / 10.0), floori(pos.z / 10.0)); var near := pos.y - Sea.floor_y(pos.x, pos.z) < 70.0; beds.visible = near; if c == _cell or not near: return
	_cell = c; var n := {}; for k: String in _mesh: n[k] = 0
	var o := Vector2i(floori(pos.x / 5.0), floori(pos.z / 5.0)); var rad: int = [7, 9, 11][Quality.tier]; var rng := RandomNumberGenerator.new()
	for j in range(-rad, rad + 1):
		for i in range(-rad, rad + 1):
			var q := o + Vector2i(i, j); rng.seed = hash(q) ; var r := rng.randf(); if r > 0.52 or i * i + j * j > rad * rad: continue
			var x := (q.x + rng.randf()) * 5.0; var z := (q.y + rng.randf()) * 5.0; var y := Sea.floor_y(x, z); var d := -y; if d < 1.6: continue
			var k := ""; var s := rng.randf_range(0.8, 1.7); var u := rng.randf()
			if d < 55.0: k = "Kelp" if u < 0.13 and d > 5.0 and d < 24.0 else ("Sgrass" if u < 0.30 else ("Fan" if u < 0.42 else ("Brain" if u < 0.54 else ("Tubes" if u < 0.64 else ("Plate" if u < 0.74 else ("Star" if u < 0.80 else "Rock0"))))))
			elif d < 210.0: k = "Rock0" if u < 0.42 else ("Rock1" if u < 0.66 else ("Tubes" if u < 0.78 else ("Star" if u < 0.86 else ("Fan" if u < 0.94 else "Wreck"))))
			elif d > 3180.0: k = "Rock0" if u < 0.30 else ("Rock1" if u < 0.52 else ("Worms" if u < 0.61 else ("Ribs" if u < 0.71 else ("Bell" if u < 0.79 else ("Grave" if u < 0.94 else "Wreck")))))
			else: k = "Rock0" if u < 0.38 else ("Rock1" if u < 0.68 else ("Worms" if u < 0.84 else ("Chimney" if u < 0.925 else ("Ribs" if u < 0.965 else "Wreck"))))
			if k.begins_with("Rock"): s *= rng.randf_range(0.4, 1.7)
			if k == "Kelp": s = minf(1.0, d / 5.2)
			var mm: MultiMesh = _mesh[k]; if n[k] >= mm.instance_count: continue
			mm.set_instance_transform(n[k], Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, y - 0.06, z))); n[k] += 1
	for k: String in n: _mesh[k].visible_instance_count = n[k]

# ---- creatures
func _pick(d: float, bottom: float) -> String:
	var cs := Db.pick_cross(d) if Game.s.caught >= 5 else ""; if cs != "" and Db.FISH[cs].swim != "floor" and cs not in ["diver", "mermaid", "bones"]: _stray = true; return cs
	_stray = false; var bag := []; var tot := 0.0
	for s: String in Db.FISH_ORDER:
		var f: Dictionary = Db.FISH[s]; var ok: bool
		if f.swim == "floor": ok = bottom >= f.d[0] and bottom <= f.d[1] + 30.0 and bottom - depth() < 34.0
		elif f.layer == 1: ok = bottom >= f.d[0] and d >= minf(f.d[0] * 0.45, 45.0) and d <= f.d[1]
		else: ok = d >= f.d[0] and d <= f.d[1]
		if ok:
			var w: float = f.w * (1.0 if Game.s.best.has(s) else 1.4); if (s in ["diver", "mermaid", "echo", "bones", "gulper", "warden", "voice"] and _count(s) > 0) or (s == "mimic" and _count(s) > 1): w = 0.0
			tot += w; bag.append([s, w])
	var r := randf() * tot; for b: Array in bag: r -= b[1]; if r <= 0.0 and b[1] > 0.0: return b[0]
	return ""
var _stray := false ## the last pick came from another layer
func _count(s: String) -> int: return fishes.filter(func(f: Dictionary) -> bool: return f.sp == s).size()
func _spawn(first := false) -> void:
	if fishes.size() >= [9, 12, 15][Quality.tier]: return
	var a := p.yaw + randf_range(-1.7, 1.7) if randf() < 0.72 else randf() * TAU; var r := randf_range(7.0, 27.0) if first else randf_range(24.0, 34.0); var c := pos + Vector3(-sin(a) * r, randf_range(-11, 9), -cos(a) * r); var fl := Sea.floor_y(c.x, c.z); if fl > -1.4: return
	c.y = clampf(c.y, fl + 0.7, -0.8); var s := _pick(-c.y, -fl); if s == "" or (first and s in ["diver", "echo", "warden"]): return
	var f: Dictionary = Db.FISH[s]; var lead := {}; for i in int(f.get("school", 1)):
		var u := pow(randf(), 1.5); var mut := Game.mut_now(); var n := Fishing.fish_model(s, mut); add_child(n); var m: ShaderMaterial = n.get_meta("mat"); m.set_shader_parameter("phase", randf() * 9.0); m.set_shader_parameter("dull", 0.7 if f.layer >= 4 else 0.0); m.set_shader_parameter("wag_speed", 5.0 + f.v * 1.6); m.set_shader_parameter("dim", DIM.get(s, 1.0)); m.set_shader_parameter("rim_k", RIM.get(s, 0.42 if f.layer < 3 else 0.62)); var off := Vector3(randf_range(-1.7, 1.7), randf_range(-0.8, 0.8), randf_range(-1.7, 1.7)) if i > 0 else Vector3.ZERO
		var o := {n = n, m = m, mut = mut, sp = s, f = f, u = u, q = snappedf(0.85 + u * 0.75, 0.01), cm = snappedf(lerpf(f.len[0], f.len[1], u) * (1.0 + 0.1 * mut), 0.1), sc = f.show * lerpf(0.82, 1.18, u) * (1.0 + 0.1 * mut) * (1.25 if sub < 0 else 1.5) * (1.2 if s in ["crab", "shrimp"] else 1.0), pos = c + off, dir = Vector3(sin(a * 7.0), 0, cos(a * 7.0)), want = Vector3(cos(a), 0, sin(a)), turn = randf() * 3.0, flee = 0.0, ph = randf() * 9.0, lead = lead, off = off, camo = 1.0 if s == "mimic" else 0.0, seen = 0.0, stray = _stray}
		if f.swim == "floor": o.pos.y = Sea.floor_y(o.pos.x, o.pos.z) + 0.2
		if f.has("light") and _count(s) < 2: var li := OmniLight3D.new(); li.light_color = Color(f.light); li.light_energy = 2.2; li.omni_range = 7.0; li.position = LIGHT_AT.get(s, Vector3(-0.42, 0.0, 0.06)); n.add_child(li); o.li = li
		fishes.append(o); if i == 0: lead = o
func _swim(o: Dictionary, dt: float) -> bool: ## false = gone
	var f: Dictionary = o.f; var to: Vector3 = o.pos - pos; var dist := to.length(); if dist > 58.0: return false
	var v: float = f.v; o.turn -= dt; o.flee = maxf(0.0, o.flee - dt); var fl := Sea.floor_y(o.pos.x, o.pos.z); var shy: float = 4.6 if sub < 0 else 6.5
	if o.turn < 0.0: o.turn = randf_range(2.0, 5.5); var a := randf() * TAU; o.want = Vector3(cos(a), randf_range(-0.22, 0.22), sin(a))
	match String(o.sp):
		"diver": return _stalk(o, dt, dist, to)
		"eel", "echo", "mermaid", "eyeel", "tremor", "warden": var tan := to.cross(Vector3.UP).normalized(); o.want = (tan + (-to.normalized() if dist > (9.0 if o.sp not in ["echo", "warden"] else 15.0) else to.normalized() * 0.4)).normalized() # circles whoever is there
		"mimic":
			if o.camo > 0.02 and (dist < 8.0 or o.flee > 0.0 or o.camo < 0.99): o.camo = maxf(0.0, o.camo - dt * 1.6); if o.camo <= 0.02: o.flee = 2.5; Sfx.play("whoosh", 0.6)
			if o.camo > 0.02: v = 0.0
			o.m.set_shader_parameter("camo", o.camo)
		_:
			if dist < shy and o.flee <= 0.0 and o.sp not in ["angler", "crab", "grouper", "isopod", "seadevil", "ghost", "coela", "gulper", "bones", "urchin", "swallower", "pelican", "scope", "loosejaw", "ares", "lizard", "tubeworm", "voice", "anchor"]: o.flee = randf_range(1.2, 2.2); o.want = (to.normalized() + Vector3(randf_range(-0.4, 0.4), randf_range(-0.1, 0.3), randf_range(-0.4, 0.4))).normalized(); if o.sp == "cuttle": _ink(o.pos)
	if not o.lead.is_empty() and o.flee <= 0.0: var g: Vector3 = o.lead.pos + o.off - o.pos; o.want = (o.lead.dir + g * 0.45).normalized()
	if o.flee > 0.0: v = v * 2.4 + 1.6
	if f.swim == "floor" and not (o.sp == "mimic" and o.flee > 0.0): o.want.y = 0.0
	o.dir = (o.dir as Vector3).lerp(o.want, 1.0 - exp(-dt * (3.5 if o.flee > 0.0 else 1.3))).normalized(); o.pos += o.dir * v * dt; fl = Sea.floor_y(o.pos.x, o.pos.z)
	if f.swim == "floor" and not (o.sp == "mimic" and o.flee > 0.0): o.pos.y = lerpf(o.pos.y, fl + {crab = 0.20, flounder = 0.06, shrimp = 0.20, mimic = 0.42, isopod = 0.17, urchin = 0.30, lizard = 0.22, tubeworm = 0.47}.get(o.sp, 0.2) * o.sc, 1.0 - exp(-dt * 5.0))
	else: o.pos.y = clampf(o.pos.y, fl + 0.5, -0.5); if f.layer >= 2 and not o.get("stray", false) and o.pos.y > -f.d[0]: o.want.y = -0.4
	o.n.position = o.pos; o.n.basis = (_lean(o.dir, to) if f.has("flat") else _pose(o.sp, o.dir if o.sp != "eyeel" else (o.dir * 0.95 - to.normalized()).normalized()) if f.swim != "floor" or o.flee > 0.0 and o.sp == "mimic" else _pose_floor(o.sp, o.dir, o.pos)).scaled(Vector3.ONE * o.sc); if o.has("li"): o.li.light_energy = 2.2 * (0.75 + 0.25 * sin(Sea.time * 2.3 + o.ph))
	return true
static func _pose_floor(s: String, d: Vector3, at: Vector3) -> Basis: ## lies along the slope
	var e := 0.6; var u := Vector3(Sea.floor_y(at.x - e, at.z) - Sea.floor_y(at.x + e, at.z), e * 2.0, Sea.floor_y(at.x, at.z - e) - Sea.floor_y(at.x, at.z + e)).normalized(); var h := (d - u * d.dot(u)).normalized(); if h.length() < 0.5: h = u.cross(Vector3.BACK).normalized()
	match s:
		"flounder": return Basis(-h, u.cross(-h), u)
		"crab": return Basis(h, u.cross(h), u)
	return Basis(-h, u, (-h).cross(u))
static func _lean(d: Vector3, to: Vector3) -> Basis: ## rays bank, so that the face on their back is always turned towards whoever is there
	var x := -d.normalized(); var z := Vector3.UP * 0.45 - to.normalized(); z = (z - x * z.dot(x)).normalized(); return Basis(x, z.cross(x), z)
static func _pose(s: String, d: Vector3) -> Basis: ## models face -X
	if s == "flounder" or s != "" and Db.FISH[s].has("flat"): var h := Vector3(d.x, 0, d.z).normalized(); return Basis(-h, Vector3.UP.cross(-h), Vector3.UP)
	if s == "crab": var h := Vector3(d.x, 0, d.z).normalized(); return Basis(h, Vector3.UP.cross(h), Vector3.UP)
	var z := (-d).cross(Vector3.UP).normalized(); if z.length() < 0.5: z = Vector3.BACK
	return Basis(-d, z.cross(-d), z)
## 怪談: it only comes closer while nobody is looking
func _stalk(o: Dictionary, dt: float, dist: float, to: Vector3) -> bool:
	var f := -p.cam.global_basis.z; var seen := f.dot(to.normalized()) > 0.72 and dist < 30.0; o.dir = (o.dir as Vector3).lerp(-to.normalized(), 1.0 - exp(-dt * 2.0)).normalized()
	if state == "idle":
		if seen:
			o.seen += dt; if o.seen > 5.0: o.pos += to.normalized() * dt * 1.2 # stared at long enough, it backs away
		else: o.pos -= to.normalized() * dt * (4.6 if dist > 5.0 else 1.5)
	if not seen and dist < 15.0: _dark = maxf(_dark, 0.35 if fmod(Sea.time * 3.1, 1.0) < 0.3 else 0.0); if not _said.has("near"): _said["near"] = 1; Sfx.play("whisper", 0.9)
	if not seen and dist < 3.4 and state == "idle":
		_dark = 1.6; press = minf(0.96, press + 0.30); Sfx.play("knock", 1.0); Sfx.play("whisper", 1.0, 0.8); Game.toast.emit("有人在外面敲艙門……外面不應該有人" if sub >= 0 else "有人拍了拍你的肩膀……回頭卻什麼都沒有", "bad"); _said.erase("near"); if Game.settings.vibrate: Input.vibrate_handheld(320)
		return false
	o.n.position = o.pos + Vector3(0, sin(Sea.time * 0.7 + o.ph) * 0.15, 0); o.n.basis = _pose("", o.dir).rotated(o.dir, sin(Sea.time * 0.5) * 0.1).scaled(Vector3.ONE * o.sc); return dist < 56.0
func _ink(at: Vector3) -> void: ## 墨汁拼成人臉
	Sfx.play("ink"); var c := Fx.parts("dot", 26, 3.2, 1.5, [Color(0.0, 0.0, 0.01, 0.0), Color(0.0, 0.0, 0.015, 0.75), Color(0.0, 0.0, 0.02, 0.0)], {add = false, sphere = 0.5, v0 = 0.2, v1 = 0.9, spread = 180.0, damp = 0.5, curve = [0.5, 1.3, 2.0], once = true, expl = 0.8}); add_child(c); c.global_position = at; c.emitting = true
	var hz := MeshInstance3D.new(); var hm := QuadMesh.new(); hm.size = Vector2.ONE * 1.7; hz.mesh = hm; var hmat := StandardMaterial3D.new(); hmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; hmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hmat.albedo_texture = Fx.soft("dot"); hmat.albedo_color = Color(0.40, 0.36, 0.52, 0.0); hmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; hmat.billboard_keep_scale = true; hmat.disable_fog = true; hmat.render_priority = 4; hz.material_override = hmat # pale haze lit by the lamps, so the ink face reads in the dark
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2.ONE; q.mesh = qm; q.add_child(hz); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = load("res://assets/textures/ink_face.png"); m.albedo_color = Color(0.0, 0.0, 0.01, 0.0); m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true; m.disable_fog = true; m.render_priority = 5; q.material_override = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); q.global_position = at; q.scale = Vector3.ONE * 1.2
	var tw := q.create_tween().set_parallel(); tw.tween_property(q, "scale", Vector3.ONE * 4.6, 3.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); tw.tween_property(m, "albedo_color:a", 0.95, 0.9).set_delay(0.35); tw.tween_property(hmat, "albedo_color:a", 0.75, 0.8); tw.chain().tween_property(m, "albedo_color:a", 0.0, 1.8); tw.tween_property(hmat, "albedo_color:a", 0.0, 1.8); tw.chain().tween_callback(q.queue_free); get_tree().create_timer(6.0).timeout.connect(c.queue_free)

# ---- things to pick up: they lie on the bottom or sink past, and in 死音盲區 some of them look back
func _drift(dt: float) -> void:
	_inext -= dt
	if _inext < 0.0:
		_inext = randf_range(0.8, 1.8); if items.size() < [4, 5, 7][Quality.tier]: _drop()
	for i in range(items.size() - 1, -1, -1):
		var o := items[i]; var to: Vector3 = o.pos - pos; var dist := to.length(); if dist > 50.0: o.n.queue_free(); items.remove_at(i); continue
		var fl: float = Sea.floor_y(o.pos.x, o.pos.z) + 0.30 * float(o.sc); o.pos.y = maxf(o.pos.y - dt * 0.16, fl); if o.pos.y > fl + 0.05: o.pos.x += sin(Sea.time * 0.5 + o.ph) * dt * 0.12
		o.n.position = o.pos; o.glow.material_override.albedo_color.a = 0.13 + 0.07 * sin(Sea.time * 3.0 + o.ph)
		if o.sp == "junk:eye": var q := Basis.looking_at((p.cam.global_position - o.pos).normalized(), Vector3.UP).get_rotation_quaternion(); o.q = (o.q as Quaternion).slerp(q, 1.0 - exp(-dt * (2.4 if dist < 16.0 else 0.4))); o.n.basis = Basis(o.q).scaled(Vector3.ONE * o.sc)
		else: o.n.basis = Basis.from_euler(Vector3(0.35 * sin(Sea.time * 0.6 + o.ph), o.ph + Sea.time * 0.35, 0.25 * cos(Sea.time * 0.5 + o.ph))).scaled(Vector3.ONE * o.sc)
		if state == "idle" and dist < (2.0 if sub < 0 else _S.R + _S.get("twin", 0.0) + 2.6): _grab(o); return
func _drop() -> void:
	var a := p.yaw + randf_range(-1.2, 1.2) if randf() < 0.75 else randf() * TAU; var r := randf_range(13.0, 30.0); var c := pos + Vector3(-sin(a) * r, randf_range(-5.0, 9.0), -cos(a) * r); var fl := Sea.floor_y(c.x, c.z); if fl > -1.4: return
	if c.y - fl < 26.0 and randf() < 0.65: c.y = fl + 0.3
	c.y = clampf(c.y, fl + 0.3, -1.0); var l := Db.layer_of(-c.y) + 1; put_item("%s:%d" % [Game.chest_kind(), l] if randf() < 0.07 else "junk:" + Db.pick_junk(l), c)
func put_item(k: String, c: Vector3) -> Dictionary:
	var I := Db.info(k); var n := Mats.unit(I.model); add_child(n); var meat: bool = Db.JUNK.get(k.trim_prefix("junk:"), {}).has("keep"); if not meat: _lit(n)
	else: _calm(n)
	n.position = c; var gl := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2.ONE * 1.9; gl.mesh = qm; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.albedo_texture = Fx.soft("dot"); m.albedo_color = Color(1.0, 0.86, 0.45, 0.4) if not meat else (Color(0.70, 0.92, 1.0, 0.4) if k == "junk:eye" else Color(1.0, 0.45, 0.36, 0.4)); m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true; m.disable_fog = true; gl.material_override = m; gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(gl)
	var o := {n = n, glow = gl, item = k, sp = k, pos = c, sc = float(I.show) * (1.25 if sub < 0 else 1.9), camo = 0.0, ph = randf() * 9.0, q = Quaternion(Vector3.UP, randf() * TAU)}; n.position = c; items.append(o); return o
static var _eye_m: ShaderMaterial
func _calm(n: Node3D) -> void: ## the white of an eye would burn out in the lamps
	if _eye_m == null: _eye_m = Mats.lib.wet.duplicate(); _eye_m.set_shader_parameter("emit", 0.10); _eye_m.set_shader_parameter("dim", 0.34)
	for mi in Mats.find_meshes(n): for i in mi.mesh.get_surface_count(): if mi.get_surface_override_material(i) == Mats.lib.wet: mi.set_surface_override_material(i, _eye_m)
static var _bright := {}
func _lit(n: Node3D) -> void: ## a little light of their own, or nobody would find them down here
	for mi in Mats.find_meshes(n):
		for i in mi.mesh.get_surface_count():
			var m: ShaderMaterial = mi.get_surface_override_material(i); if m == null or m.get_shader_parameter("emit") == null and m.shader != Mats.lib.vcol.shader: continue
			if not _bright.has(m): var c: ShaderMaterial = m.duplicate(); c.set_shader_parameter("emit", maxf(0.42, float(m.get_shader_parameter("emit") if m.get_shader_parameter("emit") != null else 0.0))); _bright[m] = c
			mi.set_surface_override_material(i, _bright[m])
func _grab(o: Dictionary) -> void:
	items.erase(o); o.n.queue_free(); _puff(o.pos); var k: PackedStringArray = String(o.item).split(":"); if Game.settings.vibrate: Input.vibrate_handheld(40)
	if k[0] in ["chest", "coffin"]: var f := Game.open_chest(int(k[1])); Game.save_game(); landed.emit(f); return
	var f := Game.add_junk(k[1]); hud.pop("＋%s" % Db.JUNK[k[1]].name); Sfx.play("squish" if Db.JUNK[k[1]].has("keep") else "pickup"); if f.new: Game.toast.emit(Db.JUNK[k[1]].name + "：" + Db.JUNK[k[1]].desc, "info")
	if f.has("organ"): Game.toast.emit("泡進福馬林罐了" if f.jar else "沒有福馬林罐，5 分鐘後就會爛掉", "good" if f.jar else "bad")

# ---- harpoon
func press_btn() -> void: ## the 叉 button
	if state != "idle" or _cool > 0.0: return
	if not armed(): Game.toast.emit("還沒有魚叉，先去跟商人買一支", "bad"); Sfx.play("deny"); return
	state = "shoot"; t = 0.0; _hit = aim; _from = gun.global_position; var f := -p.cam.global_basis.z; _to = p.cam.global_position + f * (reach() + p.cam.global_position.distance_to(pos)); bolt.visible = true; bolt.scale = Vector3.ONE * (1.0 if sub < 0 else 1.5 + sub * 0.08); Sfx.play("harpoon", 1.0, 1.0 if sub < 0 else 0.75); if Game.settings.vibrate: Input.vibrate_handheld(30)
func tap() -> void:
	if state != "fight": return
	var crit := tug.tap(); if rig: rig.kick = 1.0
	Sfx.play("tap", 0.5 + tug.me * 0.5, 0.9 + tug.me * 0.5); if crit: hud.pop("爆發！")
	if Game.settings.vibrate: Input.vibrate_handheld(14)
func dodge() -> void: ## 閃
	if state != "fight" or not tug.danger: return
	if tug.dodge(): hud.pop("閃過！"); Sfx.play("dodge"); vel += Basis(Vector3.UP, p.yaw) * Vector3(randf_range(-1, 1), 0.2, 0.4) * 2.0; rig.kick = 1.0
	else: Sfx.play("click", 0.5)
func _bitten() -> void:
	_puff(pos); Sfx.play("hurt"); if sub >= 0: Sfx.play("knock", 0.8, 0.7)
	_dark = maxf(_dark, 0.5); if Game.settings.vibrate: Input.vibrate_handheld(260)
	if Game.hurt(): strain = 0.0; _hit.n.queue_free(); _hit = {}; tug = null; bolt.visible = false; line.visible = false; state = "over"; Game.fainted.emit()
func _begin() -> void:
	state = "fight"; t = 0.0; sp = _hit.sp; tug = Tug.new(sp, power(), Game.s.caught == 0); _d0 = maxf(3.5, _hit.pos.distance_to(gun.global_position)); Sfx.play("hook"); Sfx.music("fight" if not tug.boss() else "boss"); if tug.boss(): Sfx.play("scream" if sp == "echo" else "toll", 0.9, 0.9)
	if sp == "voice": Sfx.play(["shriek", "clown"].pick_random(), 0.9)
	if tug.danger: Game.s.hearts = true
	fishes.erase(_hit); _hit.m.set_shader_parameter("camo", 0.0); _hit.m.set_shader_parameter("wag_speed", 17.0); _hit.m.set_shader_parameter("wag", {crab = 0.0, isopod = 0.02, echo = 0.07, bones = 0.05, coela = 0.07, urchin = 0.0, pelican = 0.07, swallower = 0.06, tubeworm = 0.03, warden = 0.05, ares = 0.06}.get(sp, 0.10)); _puff(_hit.pos)
	if sp == "cuttle": _ink(_hit.pos)
	if _hit.get("stray", false): hud.pop("跨級！"); Sfx.play("ding", 0.7, 0.75)
func _puff(at: Vector3) -> void: var c := Fx.parts("ring", 14, 1.4, 0.10, [Color(0.85, 1, 1, 0.8), Color(0.85, 1, 1, 0.0)], {sphere = 0.2, v0 = 0.6, v1 = 1.8, spread = 70.0, once = true}); add_child(c); c.global_position = at; c.emitting = true; get_tree().create_timer(2.0).timeout.connect(c.queue_free)
func _end_fight(win: bool) -> void:
	strain = 0.0; _music()
	if win:
		state = "land"; t = 0.0; _from = _hit.n.global_position; Sfx.play("reel"); if Game.settings.vibrate: Input.vibrate_handheld(90)
	else: Game.toast.emit("%s掙脫了……再試一次" % Db.FISH[sp].name, "bad"); Sfx.play("lost"); _puff(_hit.pos); _hit.n.queue_free(); _hit = {}; tug = null; state = "idle"; _cool = 1.0; bolt.visible = false
func _harpoon(dt: float) -> void:
	_cool = maxf(0.0, _cool - dt); line.visible = false; var g := gun.global_position
	match state:
		"shoot":
			var tgt: Vector3 = _hit.pos if not _hit.is_empty() and is_instance_valid(_hit.n) else _to; var d := maxf(_from.distance_to(tgt), 0.5); var u := t * 46.0 / d; bolt.global_position = _from.lerp(tgt, minf(u, 1.0)); _point(bolt, (tgt - _from).normalized()); _draw(g, bolt.global_position)
			if u >= 1.0:
				if _hit.has("item") and is_instance_valid(_hit.n): state = "idle"; _cool = 0.4; bolt.visible = false; Sfx.play("reel", 0.5); _grab(_hit); _hit = {}
				elif not _hit.is_empty() and is_instance_valid(_hit.n): _begin()
				else: state = "idle"; _cool = 0.55; bolt.visible = false; Sfx.play("reel", 0.5)
		"fight":
			var r := tug.step(dt)
			match tug.ev:
				"warn": Sfx.play("warn", 0.9, 0.8 if tug.boss() else 1.0)
				"hit":
					_bitten(); if state != "fight": return
				"phase": Sfx.play("scream" if sp == "echo" else "toll", 0.95, 1.12 - 0.08 * tug.segs); hud.pop(tug.left_text()); _puff(_hit.pos)
			var lunge := smoothstep(0.35, 0.0, tug.hit_in) if tug.hit_in > 0.0 else 0.0
			if tug.burst: _puff(_hit.pos); Sfx.play("whoosh", 0.8); if sp == "cuttle": hud.ink()
			strain = lerpf(strain, tug.strain(), 1.0 - exp(-dt * 6.0)); var f := Vector3(-sin(p.yaw) * cos(p.pitch), sin(p.pitch), -cos(p.yaw) * cos(p.pitch)); var s := f.cross(Vector3.UP).normalized(); var far := lerpf(minf(_d0, 5.5) + 1.0, 2.4, clampf(tug.me, 0, 1)) if sub < 0 else lerpf(minf(_d0, 9.0) + 3.0, 5.0 + _S.L * 0.4, clampf(tug.me, 0, 1)); far = (far + maxf(0.0, _hit.sc - 3.0) * 0.8) * (1.0 - 0.42 * lunge); var c := _eye + f * far + s * (sin(t * 1.5) * (0.6 + 0.6 * strain) + (0.55 if sub < 0 else 0.0)) + Vector3.UP * (cos(t * 2.1) * 0.35 + 0.15); c.y = clampf(c.y, Sea.floor_y(c.x, c.z) + 0.5, -0.4)
			_hit.pos = (_hit.pos as Vector3).lerp(c, 1.0 - exp(-dt * 5.0)); var away: Vector3 = (_hit.pos - g).normalized(); var h := (away + s * sin(t * 7.0) * 0.5).normalized(); _hit.n.position = _hit.pos; _hit.n.basis = _pose("" , h).rotated(h, sin(t * 9.0) * 0.4).scaled(Vector3.ONE * _hit.sc * 1.15); bolt.global_position = _hit.pos; _point(bolt, away); _draw(g, _hit.pos)
			if r != 0: _end_fight(r > 0)
		"land":
			var u := clampf(t / 0.65, 0, 1); _hit.pos = _from.lerp(g + (g - pos).normalized() * 0.4, u * u); _hit.n.position = _hit.pos; _hit.n.scale = Vector3.ONE * _hit.sc * (1.0 - u * 0.5); bolt.global_position = _hit.pos; _draw(g, _hit.pos)
			if u >= 1.0: var fsh := Game.add_fish(sp, _hit.q, _hit.cm, _hit.get("mut", 0)); fsh.cross = _hit.get("stray", false); _hit.n.queue_free(); _hit = {}; tug = null; state = "idle"; _cool = 0.4; bolt.visible = false; Game.save_game(); landed.emit(fsh)
func _point(n: Node3D, d: Vector3) -> void: var s := n.scale; n.global_basis = Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.98 else Vector3.RIGHT).scaled(s)
func _draw(a: Vector3, b: Vector3) -> void:
	line.visible = true; line.global_transform = Transform3D.IDENTITY; var im: ImmediateMesh = line.mesh; im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var cp := p.cam.global_position; var sag := 0.0 if state == "fight" else 0.3
	for i in 13: var u := i / 12.0; var c := a.lerp(b, u) - Vector3(0, sin(u * PI) * sag, 0); var dv := (b - a).cross(cp - c).normalized(); var w := 0.003 + c.distance_to(cp) * 0.0007; im.surface_add_vertex(c - dv * w); im.surface_add_vertex(c + dv * w)
	im.surface_end()
func _aim() -> void:
	aim = {}; if state != "idle": return
	var cp := p.cam.global_position; var f := -p.cam.global_basis.z; var best := 9.0; var R := reach()
	for o: Dictionary in fishes + items:
		var v: Vector3 = o.pos - cp; var d := v.length(); if o.pos.distance_to(pos) > R or o.camo > 0.5: continue
		var a := f.angle_to(v); if a < 0.085 + 0.42 * o.sc / d and a < best: best = a; aim = o

# ---- frame
func _music() -> void: Sfx.music("toll" if depth() >= 3200.0 else "dead" if depth() >= 1800.0 else "tide" if depth() >= 1000.0 else ("deep" if depth() > 150.0 else "calm"))
func flow() -> Vector3: var k := smoothstep(985.0, 1090.0, depth()) * (1.0 - smoothstep(1780.0, 1860.0, depth())); return Vector3(sin(Sea.time * 0.05), -0.16, cos(Sea.time * 0.05)) * 0.55 * k ## 溺流: the black current never lets go
func step(dt: float) -> void: ## called by Player every frame while diving
	if state == "over": return
	t += dt; age += dt; var st := hud.stick() if state == "idle" or state == "shoot" else Vector2.ZERO; var b := Basis(Vector3.UP, p.yaw) * Basis(Vector3.RIGHT, p.pitch); var v := 0.0
	if state == "idle" or state == "shoot": v = (1.0 if hud.b_jump.held or Input.is_key_pressed(KEY_SPACE) else 0.0) - (1.0 if hud.b_run.held or Input.is_key_pressed(KEY_C) else 0.0)
	var top: float = (_S.speed if sub >= 0 else DIVER) * (1.0 + Game.stat("agile") / 100.0); vel = vel.lerp(b * Vector3(st.x, 0, st.y) * top + Vector3.UP * v * top * (1.7 if sub >= 0 else 1.35), 1.0 - exp(-dt * (1.5 if sub >= 0 else 2.6)))
	var n := pos + (vel + flow()) * dt; var cl: float = _S.R + 0.45 if sub >= 0 else 0.50; var roof: float = -(_S.R + 0.35) if sub >= 0 else -0.42
	if Sea.floor_y(n.x, n.z) + cl > roof - 0.05: n.x = pos.x; n.z = pos.z; vel.x = 0.0; vel.z = 0.0
	if Vector2(n.x, n.z).length() > (Sea.EDGE if p.aboard else maxf(86.0, Vector2(pos.x, pos.z).length())): n.x = pos.x; n.z = pos.z; if not p.aboard: _tell("沒有船接應，不能再往外游了")
	var fy := Sea.floor_y(n.x, n.z) + cl; if n.y < fy: n.y = lerpf(n.y, fy, 0.5) if n.y > fy - 0.5 else fy; vel.y = maxf(vel.y, 0.0)
	n.y = minf(n.y, roof); pos = n; deepest = maxf(deepest, depth()); if depth() > Game.s.deepest: Game.s.deepest = snappedf(depth(), 0.1)
	_pressure(dt); _pose_body(dt, st); _look(dt); _aim(); _harpoon(dt); _fill_beds(); _drift(dt); _next -= dt; if _next < 0.0: _next = 0.35; _spawn()
	for i in range(fishes.size() - 1, -1, -1): var o := fishes[i]; if not _swim(o, dt): o.n.queue_free(); fishes.remove_at(i)
	_sound(dt); var ly := Db.layer_of(depth())
	if ly != _layer:
		if _layer >= 0: hud.banner(Db.LAYERS[ly].name, "水深 %d～%d 公尺" % [Db.LAYERS[ly].a, Db.LAYERS[ly].b])
		_layer = ly; _music()
	if state == "idle" and pos.y >= roof - 0.06 and deepest > -roof + 0.3 and v >= 0.0: _quit("")
func _quit(why: String) -> void: if state != "over": state = "over"; over.emit(why)
func surface() -> void: _quit("")
func _pressure(dt: float) -> void:
	var d := depth(); var k := 0.25 if state == "fight" or state == "land" else 1.0; _warn = maxf(0.0, _warn - dt)
	if sub < 0 and d > 200.0: press += dt * 0.42 * k; _tell("200 公尺以下要搭潛水艇才撐得住")
	elif d > limit: press += dt * (0.05 + 0.34 * (d / limit - 1.0)) * k; _tell("超過耐壓深度 %d 公尺，水壓越來越大" % int(limit))
	else: press = maxf(0.0, press - dt * 0.22)
	if press >= 1.0 and state in ["idle", "shoot"]: Sfx.play("lost"); Sfx.play("knock", 1.0, 0.5); _quit("水壓太大，緊急浮回水面")
func _tell(s: String) -> void: if _warn <= 0.0: _warn = 7.0; Game.toast.emit(s, "bad"); Sfx.play("groan", 0.9)
func _pose_body(dt: float, st: Vector2) -> void:
	var sp2 := vel.length(); var f := Vector3(-sin(p.yaw) * cos(p.pitch), sin(p.pitch), -cos(p.yaw) * cos(p.pitch)); body.position = pos + Vector3(0, sin(Sea.time * 1.1) * 0.04, 0)
	if sub >= 0: _face = lerp_angle(_face, p.yaw, 1.0 - exp(-dt * 2.2)); _tilt = lerpf(_tilt, clampf(p.pitch * 0.55, -0.5, 0.4), 1.0 - exp(-dt * 2.0)); body.rotation = Vector3(_tilt, _face, clampf(wrapf(_face - p.yaw, -PI, PI) * 0.35, -0.3, 0.3))
	else:
		_face = lerp_angle(_face, p.yaw, 1.0 - exp(-dt * 7.0)); _tilt = lerpf(_tilt, clampf(p.pitch, -1.2, 1.0) * 0.8, 1.0 - exp(-dt * 5.0)); body.rotation = Vector3(_tilt, _face, -st.x * 0.18); rig.speed = sp2; rig.position = Vector3(0, -0.55, 0.25); rig.mode = "dive"; rig.pull = strain
		gun.global_position = rig.hand.global_position + f * 0.10; _point(gun, f if state != "fight" else (_hit.pos - rig.hand.global_position).normalized())
	fill.visible = _dark <= 0.0 or fmod(Sea.time * 11.0, 1.0) > 0.6; fill.light_energy = (1.8 if sub < 0 else 4.2) * smoothstep(3.0, 45.0, lit())
	for i in lamps.size(): var s := lamps[i]; var flick := (0.0 if fmod(Sea.time * 11.0, 1.0) < 0.6 else 0.6) if _dark > 0.0 else 1.0; var on := smoothstep(18.0, 70.0, lit()) * 0.85 + 0.15; s.light_energy = s.get_meta("e") * on * flick; beams[i].set_shader_parameter("k", beams[i].get_meta("k") * on * flick)
	_dark = maxf(0.0, _dark - dt); bub.position = pos + (Vector3(0, 0.35, 0) - Vector3(-sin(_face), 0, -cos(_face)) * -0.3 if sub < 0 else Basis(Vector3.UP, _face) * Vector3(0, 0.2, _S.L * 0.5)); bub.emitting = true if sub >= 0 and sp2 > 1.0 else (_breath < 1.6 and sub < 0)
func _look(dt: float) -> void:
	var d := depth(); var n := lit(); var w := water(n); var b := Basis(Vector3.UP, p.yaw) * Basis(Vector3.RIGHT, p.pitch); var back: float = 3.1 if sub < 0 else _S.L * 1.15 + 2.4 + _S.get("twin", 0.0) * 1.6; var up: float = 0.62 if sub < 0 else _S.R * 1.75 + 1.3; var side: float = 0.62 if sub < 0 else 0.0
	var at := pos + Vector3.UP * up * cos(p.pitch) + b * Vector3(side, 0, 0); _eye = at; var want := at + b * Vector3(0, 0, back - strain * 0.3); if state == "fight": want += Vector3(sin(Sea.time * 31.0), cos(Sea.time * 27.0), 0) * 0.014 * strain
	want.y = clampf(want.y, Sea.floor_y(want.x, want.z) + 0.45, -0.25); var k := 1.0 if _snap else 1.0 - exp(-dt * 11.0); _cp = _cp.lerp(want, k); _cl = _cl.lerp(at + b * Vector3(0, 0, -12.0), 1.0 if _snap else 1.0 - exp(-dt * 16.0)); _snap = false; var cam := p.cam; cam.global_position = _cp; if _cp.distance_to(_cl) > 0.1: cam.look_at(_cl)
	cam.fov = lerpf(cam.fov, 62.0 - strain * 3.0, 1.0 - exp(-dt * 4.0)); var dread := 1.0 - 0.45 * smoothstep(0.4, 1.0, press); env.background_color = w; env.fog_light_color = w * dread; env.fog_density = lerpf(0.030, 0.024, smoothstep(0.0, 250.0, d)) + press * 0.02
	env.ambient_light_color = Color(w.r * 1.5 + 0.045 + 0.16 * exp(-n / 12.0), w.g * 1.25 + 0.075, w.b * 1.2 + 0.105); env.ambient_light_energy = lerpf(1.25, 0.95, smoothstep(60.0, 420.0, n)) * dread; key.light_color = Color(0.96, 1.0, 0.94).lerp(Color(0.58, 0.94, 1.0), smoothstep(1.0, 26.0, n)).lerp(Color(0.25, 0.55, 1.0), smoothstep(5.0, 90.0, n)); key.light_energy = 1.7 * exp(-n / 70.0) + 0.16
	var m: ShaderMaterial = bg.material_override; m.set_shader_parameter("mid", w * dread); m.set_shader_parameter("up", (water(maxf(n - 24.0, 0.0)) * 1.45 + Color(0.05, 0.12, 0.10) * exp(-n / 22.0)) * dread); m.set_shader_parameter("down", water(n + 60.0) * 0.45); bg.global_position = _cp
	ground.position = Vector3(snappedf(pos.x, 2.0), 0, snappedf(pos.z, 2.0)); ground.visible = pos.y - Sea.floor_y(pos.x, pos.z) < 115.0; surf.visible = d < 95.0; surf.position = Vector3(pos.x, 0, pos.z); surf.material_override.set_shader_parameter("water", water(d * 0.5 + n - d)); snow.position = _cp + b * Vector3(0, 0, -6.0); var fl := flow(); snow.gravity = Vector3(0, -0.01, 0) + fl * 0.55; snow.color = Color(1, 1, 1).lerp(Color(1.0, 0.42, 0.36), smoothstep(1250.0, 1550.0, d)).lerp(Color(0.80, 0.84, 0.86), smoothstep(1740.0, 1860.0, d)).lerp(Color(0.62, 0.95, 0.74), smoothstep(3120.0, 3280.0, d)).lerp(Color(1.0, 0.26, 0.20), smoothstep(3600.0, 3950.0, d)); var bl := smoothstep(3300.0, 3900.0, d); mist.visible = bl > 0.02; mist.color = Color(1, 1, 1, bl); mist.position = snow.position
	shafts.visible = d < 48.0 and Quality.tier > 0; if shafts.visible: (shafts.get_meta("m") as ShaderMaterial).set_shader_parameter("k", 0.34 * exp(-n / 26.0)); for i in shafts.get_child_count(): var h := hash(Vector2i(i, 7)); var gx := fposmod(float(h % 977) - _cp.x, 60.0) - 30.0; var gz := fposmod(float((h / 977) % 991) - _cp.z, 60.0) - 30.0; shafts.get_child(i).position = Vector3(_cp.x + gx, 0.0, _cp.z + gz)
func _sound(dt: float) -> void:
	var d := depth(); var hush := 1.0 - 0.9 * smoothstep(1770.0, 1860.0, d) * (1.0 - smoothstep(3130.0, 3260.0, d)); Sfx.loop("amb_under", lerpf(0.55, 0.28, smoothstep(40.0, 300.0, d)) * hush); Sfx.loop("amb_deep", smoothstep(90.0, 420.0, d) * 0.7 * hush); if sub >= 0: Sfx.loop("sub_hum", 0.22 + 0.25 * clampf(vel.length() / 8.0, 0, 1), 0.85 + vel.length() * 0.02)
	if press > 0.35: Sfx.loop("heart", smoothstep(0.35, 0.9, press) * 0.9, 0.9 + press * 0.5)
	_breath -= dt; if _breath < 0.0: _breath = randf_range(3.6, 5.0) if sub < 0 else randf_range(7.0, 10.0); Sfx.play("bubble" if sub < 0 else "ping", 0.35 if sub < 0 else 0.30 * hush); if d > 1860.0 and d < 3100.0 and sub >= 0 and not _said.has("mute"): _said["mute"] = 1; Game.toast.emit("聲納送出去的聲音，沒有回來", "bad")
	if state == "idle": # the 魔王 calls with stolen voices, louder the closer it is
		_cry -= dt
		if _cry < 0.0:
			_cry = 1.0; for o in fishes: if o.sp == "echo": _cry = randf_range(3.2, 5.5); Sfx.play(["cry1", "cry2", "cry3"][randi() % 3], clampf(1.1 - o.pos.distance_to(pos) / 46.0, 0.18, 0.95), randf_range(0.86, 1.0)); if not _said.has("cry"): _said["cry"] = 1; Game.toast.emit("這麼深的地方，有人在喊救命", "bad")
		_laugh -= dt
		if _laugh < 0.0:
			_laugh = 1.0; for o in fishes: if o.sp == "voice": _laugh = randf_range(9.0, 17.0); Sfx.play("shriek" if randf() < 0.5 else "clown", clampf(1.1 - o.pos.distance_to(pos) / 46.0, 0.16, 0.85), randf_range(0.92, 1.04)); if not _said.has("laugh"): _said["laugh"] = 1; Game.toast.emit("水裡有人在笑，越笑越近", "bad")
		if d > 3200.0: _bell -= dt; if _bell < 0.0: _bell = randf_range(15.0, 27.0); Sfx.play("toll", randf_range(0.35, 0.7), randf_range(0.82, 1.06)); if not _said.has("bell"): _said["bell"] = 1; Game.toast.emit("很深的地方，有一口鐘響了", "info")
	if d < 320.0 or state != "idle": return
	_dread -= dt; if _dread < 0.0: _dread = randf_range(16.0, 38.0); var n: String = ["groan", "call", "knock", "whisper", "groan", "call"][randi() % 6] if d < 1400.0 or randf() > 0.35 else "cry2"; Sfx.play(n, 0.55 if n != "cry2" else 0.22, randf_range(0.75, 1.0)); if n == "knock" and sub >= 0 and not _said.has("knock"): _said["knock"] = 1; Game.toast.emit("艇殼傳來三下敲擊聲", "info")
func close() -> void: ## put the surface world back
	p.cam.environment = null; p.cam.far = 2800.0; world.submerge(false, []); Sfx.music(world.mood()); queue_free()
