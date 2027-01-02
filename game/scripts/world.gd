class_name World extends Node3D
## Builds the island, sea and sky. Everything heavy is baked or instanced so tablets only pay for drawing.
const SUN := Vector3(0.70, 0.58, -0.24)
var sun: DirectionalLight3D
var env: Environment
var ocean: MeshInstance3D
var ocean_mat: ShaderMaterial
var sky_mat: ShaderMaterial
var leaf_mats: Array[ShaderMaterial] = []
var merchant: Rig
var gulls: Array[Node3D] = []
var buoys: Array[Node3D] = []
var fire: Node3D
var fire_light: OmniLight3D
var grass_root: Node3D
var ctl_img: Image
const STALL := Vector3(-10.0, 1.75, 25.5)
const CAMP := Vector3(9.5, 1.85, 22.5)
const LIGHT := Vector3(19.0, 9.6, -17.0)
const ALTAR := Vector3(9.6, 13.2, -16.6) ## 渡劫臺, the highest ground of the island
const HOUSE := Vector3(-14.5, 2.75, 10.5) ## the plot west of the clearing, its door faces the clearing
const DOOR := Vector3(-10.9, 2.75, 11.9)
const GUILD := Vector3(-16.5, 4.7, -8.5) ## 獵魚公會: an open hall on the western rise, looking at the trail
const GUILD_ROT := -1.733
const AQUA := Vector3(21.5, 2.95, 8.5) ## 水族館, its great window faces the clearing
const AQUA_ROT := 1.845
const SUSHI := Vector3(24.5, 2.45, 23.0) ## 壽司店 next to the camp, its door faces the clearing
const SUSHI_ROT := 1.45
const TANK := [Vector3(-4.0, 0.80, -2.75), Vector3(1.35, 3.45, -0.35)] ## the water inside, same box as in art_src/scripts/m_140.py
static func at_guild(v: Vector3) -> Vector3: return GUILD + v.rotated(Vector3.UP, GUILD_ROT)
static func at_aqua(v: Vector3) -> Vector3: return AQUA + v.rotated(Vector3.UP, AQUA_ROT)
static func at_sushi(v: Vector3) -> Vector3: return SUSHI + v.rotated(Vector3.UP, SUSHI_ROT)
static func desk() -> Vector3: return at_guild(Vector3(-2.95, 0.28, 0.45))
static func reborn_at() -> Vector3: return at_guild(Vector3(2.9, 0.28, 0.9))
static func aqua_door() -> Vector3: return at_aqua(Vector3(3.17, 0.1, -4.3))
const STEPS: Array[Vector2] = [Vector2(17, -20), Vector2(15.2, -21.9), Vector2(12.4, -22.7), Vector2(9.9, -21.9), Vector2(9.6, -19.6)] ## same as art_src/scripts/terrain.py
signal layer_changed(i: int)
const DOCK_Z := 31.5 ## shore end; the pier runs 16 m out along +Z
const MOOR := Vector3(2.55, 0.0, 44.5)

var layer := 0
var night := 0.0 ## 0 day .. 1 night
var dusk := 0.0 ## the red hour around sunrise and sunset
var storm := 0.0 ## 渡劫 clouds, 0..1
var flash := 0.0 ## lightning lights the island for a moment
var moonlit := false
var altar: Node3D
var rune: ShaderMaterial
var lights: Array[OmniLight3D] = [] ## only lit at night and close by
var beam: Node3D
var flies: CPUParticles3D
var vortex: MeshInstance3D
var _bk := Vector3(-9, 0, 0); var _bn := 0
var gloom := 0.0 ## the weather turns as the boat leaves the near sea
var tide := 0.0 ## 溺流黑潮: black water, close fog
var dead := 0.0 ## 死音盲區: white fog, a flat black sea, no sound
var toll := 0.0 ## 沉鐘海溝: green dark, rust in the water, bells
var keeper: Rig; var reborn: Node3D; var aqua: Node3D; var tank: Array[Dictionary] = []; var _aq := -1; var _tk := ""
var trench: Trench; var sushi: Node3D; var sitting := {}; var cooks: Array[Rig] = []; var _su := -2; var host := {} ## how the island of a friend looks while visiting
var house: Node3D; var house_lamp: OmniLight3D; var _built := -1
var _g_shown := 0.0
var under := false
var _hid: Array[Node3D] = []
var ground_mi: Array[MeshInstance3D] = []
func _ready() -> void:
	Sea.load_heights(); _sky(Game.s.clock); _light(); _terrain(); _ocean(); _props(); _plants(); _life(); _altar(); _guild(); _lamps(); _house(); _aqua(); _sushi(); trench = Trench.new(); add_child(trench); trench.setup(self); Game.changed.connect(_house); Game.changed.connect(_aqua); Game.changed.connect(_sushi); Quality.changed.connect(_on_quality); _on_quality()

## Diving hides the whole surface world; the water scene brings its own light, floor and camera environment.
func submerge(on: bool, keep: Array) -> void:
	under = on
	if on:
		for c in get_children():
			if c is Node3D and c.visible and c not in keep: c.visible = false; _hid.append(c)
	else:
		for c in _hid: if is_instance_valid(c): c.visible = true
		_hid.clear()
func _weather(p: Vector3, dt: float) -> void:
	var r := Vector2(p.x, p.z).length(); var l := 4 if r > Sea.DEAD else 3 if r > Sea.TIDE else (2 if r > Sea.SHELF else (1 if r > Sea.LIMIT else 0))
	if l != layer: layer = l; layer_changed.emit(l); if Sfx.track() in ["calm", "tide", "dead", "toll"]: Sfx.music(mood())
	var tk := smoothstep(Sea.DEAD - 50.0, Sea.DEAD + 150.0, r); toll = lerpf(toll, tk, 1.0 - exp(-dt * 0.9)); dead = lerpf(dead, smoothstep(Sea.TIDE - 50.0, Sea.TIDE + 150.0, r) * (1.0 - tk), 1.0 - exp(-dt * 0.9)); tide = lerpf(tide, smoothstep(Sea.SHELF - 60.0, Sea.SHELF + 170.0, r) * (1.0 - smoothstep(Sea.TIDE - 50.0, Sea.TIDE + 150.0, r)), 1.0 - exp(-dt * 0.9))
	gloom = lerpf(gloom, smoothstep(Sea.LIMIT - 40.0, 1000.0, r), 1.0 - exp(-dt * 0.8)); var g := maxf(gloom, storm); flash = maxf(0.0, flash - dt * 3.2)
	env.fog_light_color = Color(0.70, 0.85, 0.92).lerp(Color(0.33, 0.43, 0.49), g).lerp(Color(0.62, 0.42, 0.40), dusk * 0.75).lerp(Color(0.115, 0.105, 0.125), tide * 0.86).lerp(Color(0.022, 0.042, 0.078).lerp(Color(0.040, 0.026, 0.042), tide), night).lerp(Color(0.58, 0.60, 0.61).lerp(Color(0.596, 0.572, 0.564), dusk).lerp(Color(0.098, 0.112, 0.132), night), dead).lerp(Color(0.330, 0.400, 0.350).lerp(Color(0.420, 0.345, 0.270), dusk).lerp(Color(0.085, 0.128, 0.108), night), toll); env.fog_density = lerpf(0.0011, 0.0042, gloom) + 0.0036 * tide + 0.0088 * dead + 0.0030 * toll
	var hs := sin(PI * _day_t(Game.s.clock)); sun.light_energy = lerpf(1.55 * smoothstep(0.0, 0.24, hs) if not moonlit else 0.42 * smoothstep(0.0, 0.22, -hs), 0.30 if moonlit else 0.55 * smoothstep(0.0, 0.24, hs), g) * (1.0 - 0.50 * tide) * (1.0 - 0.65 * dead) * (1.0 - 0.70 * toll) + flash * 2.2; sun.light_color = Color(0.60, 0.74, 1.0) if moonlit or flash > 0.02 else Color(1.0, 0.52, 0.24).lerp(Color(1.0, 0.93, 0.80), smoothstep(0.02, 0.50, hs))
	ocean_mat.set_shader_parameter("toll", toll); RenderingServer.global_shader_parameter_set("sea_toll", toll if toll > 0.004 else 0.0); ocean_mat.set_shader_parameter("dead", dead); RenderingServer.global_shader_parameter_set("sea_dead", dead if dead > 0.004 else 0.0); ocean_mat.set_shader_parameter("tide", tide); RenderingServer.global_shader_parameter_set("sea_tide", tide if tide > 0.004 else 0.0); ocean_mat.set_shader_parameter("gloom", g); RenderingServer.global_shader_parameter_set("sea_gloom", g if g > 0.004 else 0.0)
	# the sky light is re-baked only now and then; in between its strength follows the real brightness
	var br := _level(night, dusk, g); var lb := _level(_bk.x, _bk.y, _bk.z); if br / lb > 1.16 or br / lb < 0.86 or (g < 0.03 and _bk.z > 0.0) or absf(dusk - _bk.y) > 0.34: _bk = Vector3(night, dusk, g if g > 0.03 else 0.0); lb = br; _bn += 1; sky_mat.set_shader_parameter("bake", float(_bn % 2) + 1.0)
	env.ambient_light_energy = br / lb * lerpf(1.0, 2.6, night) * (1.0 - 0.30 * tide * (1.0 - night)) + flash * 0.8
func _tick_now() -> void: if trench: trench._tick = 0.0 ## after a jump
func mood() -> String: return "toll" if layer == 4 else "dead" if layer == 3 else ("tide" if layer == 2 else "calm")
static func _day_t(h: float) -> float: return (h - Game.DAWN) / (Game.DUSK - Game.DAWN) ## 0 sunrise, 1 sunset
static func _level(n: float, d: float, g: float) -> float: return lerpf(1.0, 0.075, n) * (1.0 - 0.30 * d) * (1.0 - 0.45 * g)
static func _arc(az: float, el: float) -> Vector3: var a := deg_to_rad(az); var e := deg_to_rad(el); return Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e))
func _sky(h: float) -> void: ## where sun and moon stand; 6:00 to 18:30 is day
	var u := _day_t(h); var s := sin(PI * u); night = 1.0 - pow(1.0 - smoothstep(0.06, -0.30, s), 2.5); dusk = exp(-pow((s - 0.05) / 0.17, 2.0)); var m := fposmod(h - Game.DUSK, 24.0) / (24.0 - Game.DUSK + Game.DAWN)
	var sv := _arc(lerpf(-58.0, 62.0, clampf(u, -0.05, 1.05)), 46.0 * s); var mv := _arc(lerpf(28.0, 138.0, m), 7.0 + 40.0 * sin(PI * minf(m, 1.0)))
	RenderingServer.global_shader_parameter_set("sea_night", night if night > 0.004 else 0.0); RenderingServer.global_shader_parameter_set("sea_dusk", dusk if dusk > 0.004 else 0.0); RenderingServer.global_shader_parameter_set("sky_sun", sv); RenderingServer.global_shader_parameter_set("sky_moon", mv); Fx.lum = lerpf(1.0 - 0.25 * dusk, 0.20, night)
	moonlit = s <= 0.0; if sun: var v := mv if moonlit else _arc(lerpf(-58.0, 62.0, u), maxf(46.0 * s, 3.0)); sun.look_at_from_position(v * 100.0, Vector3.ZERO)

func _light() -> void:
	sun = DirectionalLight3D.new(); add_child(sun); sun.look_at_from_position(SUN * 100.0, Vector3.ZERO); sun.light_color = Color(1.0, 0.93, 0.80); sun.light_energy = 1.55
	sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sun.directional_shadow_max_distance = 75.0; sun.directional_shadow_split_1 = 0.22; sun.directional_shadow_fade_start = 0.8; sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.4; sun.shadow_opacity = 0.92
	sky_mat = Mats.make("sky", {clouds = load("res://assets/textures/clouds.png")})
	var sky := Sky.new(); sky.sky_material = sky_mat; sky.radiance_size = Sky.RADIANCE_SIZE_256; sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env = Environment.new(); env.background_mode = Environment.BG_SKY; env.sky = sky; env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 1.0; env.ambient_light_sky_contribution = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = 1.0; env.tonemap_white = 5.0
	env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_strength = 1.0; env.glow_bloom = 0.03; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT if false else Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true; env.fog_light_color = Color(0.70, 0.85, 0.92); env.fog_light_energy = 1.0; env.fog_density = 0.0011; env.fog_sky_affect = 0.0; env.fog_sun_scatter = 0.12; env.fog_aerial_perspective = 0.0
	env.adjustment_enabled = true; env.adjustment_saturation = 1.08; env.adjustment_contrast = 1.03
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)

func _terrain() -> void:
	var m := Mats.make("terrain", {ctl = load("res://assets/textures/terrain_ctl.png"), noise_t = Mats.noise, caustic_t = Mats.t("caustic")})
	for k in ["sand", "grass", "rock"]: m.set_shader_parameter(k + "_a", Mats.t(k + "_a")); m.set_shader_parameter(k + "_n", Mats.t(k + "_n"))
	var t: Node3D = (load("res://assets/models/terrain.glb") as PackedScene).instantiate(); add_child(t)
	for mi in Mats.find_meshes(t): mi.material_override = m; mi.lod_bias = 4.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ground_mi.append(mi)
	var hs := HeightMapShape3D.new(); hs.map_width = 241; hs.map_depth = 241; var d := PackedFloat32Array(); d.resize(241 * 241)
	for j in 241:
		for i in 241: d[j * 241 + i] = Sea.heights[j * 2 * Sea.N + i * 2]
	hs.map_data = d; _body(self, hs, Vector3.ZERO)

func _body(parent: Node, s: Shape3D, pos: Vector3, rot := Vector3.ZERO) -> StaticBody3D:
	var b := StaticBody3D.new(); var c := CollisionShape3D.new(); c.shape = s; c.position = pos; c.rotation = rot; b.add_child(c); parent.add_child(b); return b
func _box(parent: Node, size: Vector3, pos: Vector3, rot := Vector3.ZERO) -> void:
	var s := BoxShape3D.new(); s.size = size; _body(parent, s, pos, rot)
func _cyl(parent: Node, r: float, h: float, pos: Vector3) -> void:
	var s := CylinderShape3D.new(); s.radius = r; s.height = h; _body(parent, s, pos)

static func graded_axis() -> PackedFloat32Array:
	var p := PackedFloat32Array([0.0]); var s := 0.75
	while p[-1] < 2600.0: p.append(p[-1] + s); s = s if p[-1] < 20.0 else s * 1.155
	var out := PackedFloat32Array()
	for i in range(p.size() - 1, 0, -1): out.append(-p[i])
	out.append_array(p); return out
func _ocean() -> void:
	var ax := graded_axis(); var n := ax.size(); var v := PackedVector3Array(); var ix := PackedInt32Array()
	for z in ax:
		for x in ax: v.append(Vector3(x, 0, z))
	for j in n - 1:
		for i in n - 1: var a := j * n + i; ix.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.custom_aabb = AABB(Vector3(-3000, -4, -3000), Vector3(6000, 8, 6000))
	ocean_mat = Mats.make("ocean", {height_tex = Sea.tex, nrm_tex = Mats.t("sea_n"), foam_tex = Mats.t("foam")}); ocean_mat.render_priority = -20
	ocean = MeshInstance3D.new(); ocean.mesh = m; ocean.material_override = ocean_mat; ocean.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ocean.layers = 2; add_child(ocean) # layer 2: only the lamps near the water shine on it

func _put(n: String, pos: Vector3, yaw := 0.0, sc := 1.0, swap := {}) -> Node3D:
	var m := Mats.model(n, swap); m.position = pos; m.rotation.y = yaw; m.scale = Vector3.ONE * sc; add_child(m); return m
func _props() -> void:
	var syaw := atan2(-(0.0 - STALL.x), -(15.0 - STALL.z)) # stall front (-Z) faces the clearing
	var st := _put("stall", STALL + Vector3(0, -0.02, 0), syaw)
	_box(st, Vector3(3.9, 0.12, 2.7), Vector3(0, 0.07, 0)); _box(st, Vector3(3.3, 1.0, 0.5), Vector3(0, 0.5, -0.76)); _box(st, Vector3(3.4, 2.0, 0.35), Vector3(0, 1.0, 1.08)); _box(st, Vector3(0.7, 1.0, 1.1), Vector3(-2.2, 0.5, -0.5)); _box(st, Vector3(0.8, 0.8, 1.2), Vector3(2.25, 0.4, -0.3))
	merchant = Rig.new(); merchant.setup("merchant"); st.add_child(merchant); merchant.position = Vector3(0, 0.36, 0.0); merchant.scale = Vector3.ONE * 1.12; merchant.mode = "merchant"
	var dk := _put("dock", Vector3(0, 0, DOCK_Z), PI, 1.0, {"wood": "wood_wet"}); _box(dk, Vector3(2.1, 0.3, 16.2), Vector3(0, 0.89, -8.0)); _box(dk, Vector3(2.1, 0.12, 2.6), Vector3(0, 0.62, 1.1), Vector3(-0.30, 0, 0))
	_put("campfire", CAMP); _cyl(self, 0.62, 0.9, CAMP + Vector3(0, 0.45, 0)); fire = Node3D.new(); fire.position = CAMP + Vector3(0, 0.12, 0); add_child(fire); fire.add_child(Fx.flame())
	fire_light = OmniLight3D.new(); fire_light.position = CAMP + Vector3(0, 0.7, 0); fire_light.light_color = Color(1.0, 0.58, 0.25); fire_light.light_energy = 1.6; fire_light.omni_range = 4.5; add_child(fire_light)
	_put("lighthouse", LIGHT + Vector3(0, -0.1, 0), PI * 0.75); _cyl(self, 1.7, 9.0, LIGHT + Vector3(0, 4.4, 0))
	_put("shells", Vector3(5.5, Sea.ground(5.5, 33.0) + 0.02, 33.0)); _put("shells", Vector3(-19.0, Sea.ground(-19.0, 27.0) + 0.02, 27.0), 2.0)
	var rk: Node3D = (load("res://assets/models/rocks.glb") as PackedScene).instantiate(); var ms: Array[Mesh] = []
	for mi in Mats.find_meshes(rk): ms.append(mi.mesh)
	rk.free(); var rng := RandomNumberGenerator.new(); rng.seed = 12; var spots: Array[Vector3] = []
	for p: Vector3 in [Vector3(47, 2.3, 0), Vector3(52, 3.1, 5), Vector3(44, 1.8, 9), Vector3(55, 2.4, -5), Vector3(50, 1.6, 12), Vector3(59, 1.9, 2), Vector3(-20, 1.6, 33), Vector3(-25, 2.2, 28), Vector3(14, 1.3, 33), Vector3(34, 1.7, 28), Vector3(34, 2.2, 15), Vector3(33, 2.8, 12), Vector3(-34, 2.0, 14), Vector3(-39, 2.6, 2), Vector3(-30, 1.6, -20), Vector3(-17, 1.3, 2), Vector3(12, 1.2, 4), Vector3(24, 1.8, -5), Vector3(4.2, 1.7, -13), Vector3(29, 2.3, -22), Vector3(21, 1.5, -29), Vector3(-6, 1.1, -30)]: spots.append(p)
	for i in 34:
		var a := rng.randf() * TAU; var r := rng.randf_range(34, 47); spots.append(Vector3(cos(a) * r, rng.randf_range(0.25, 0.8), sin(a) * r))
	for i in spots.size():
		var p := spots[i]; if absf(p.x) < 5.0 and p.z > 24.0 or Vector2(p.x - SUSHI.x, p.z - SUSHI.z).length() < 7.6: continue
		var mi := MeshInstance3D.new(); mi.mesh = ms[i % 4]; mi.material_override = Mats.lib.rock; mi.position = Vector3(p.x, Sea.ground(p.x, p.z) - p.y * 0.12, p.z); mi.rotation = Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * TAU, rng.randf_range(-0.2, 0.2)); mi.scale = Vector3.ONE * p.y; add_child(mi)
		if p.y > 1.0: var sp := SphereShape3D.new(); sp.radius = p.y * 0.82; _body(self, sp, mi.position + Vector3(0, p.y * 0.05, 0))
	for i in 8: var a := TAU * i / 8.0 + 0.2; var b := _put("buoy", Vector3(cos(a), 0, sin(a)) * (Sea.LIMIT - 14.0), a, 1.8); buoys.append(b)

func _plants() -> void:
	leaf_mats = [Mats.lib.grass]; ctl_img = (load("res://assets/textures/terrain_ctl.png") as Texture2D).get_image()
	if ctl_img.is_compressed(): ctl_img.decompress()
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for q: Array in [[-15.5, 30.5, 1, .4], [-17.5, 24, 2, 2.], [-4.9, 30.2, 2, 3.4], [6.2, 28.8, 1, 5.6], [13.8, 27.5, 2, .2], [13.6, 25.6, 1, 1.2], [17.2, 29.6, 1, 4.], [29, 15, 2, 3.], [32, 7, 1, 5.1], [-24, 21, 1, 2.2], [-29, 12, 2, 1.], [-34, 3, 1, .7], [-31, -9, 2, 4.4], [-22, -20, 1, 2.9], [-9, -31, 2, 5.5], [-21.5, 4.5, 1, 3.9], [-20, 10, 2, .1], [8.6, 6.0, 2, 2.6], [7, -25, 1, 1.7], [31, -8, 2, 2.4]]:
		var y := Sea.ground(q[0], q[1]); var s := rng.randf_range(0.92, 1.18); _put("palm%d" % q[2], Vector3(q[0], y - 0.05, q[1]), q[3], s); _cyl(self, 0.2, 2.6, Vector3(q[0], y + 1.2, q[1]))
	var pl: Node3D = (load("res://assets/models/plants.glb") as PackedScene).instantiate(); var mesh := {}
	for mi in Mats.find_meshes(pl): mesh[String(mi.name)] = mi.mesh
	pl.free(); grass_root = Node3D.new(); add_child(grass_root); var cells := {}
	for i in 26000:
		var p := Vector2(rng.randf_range(-44, 44), rng.randf_range(-44, 44)); var y := Sea.ground(p.x, p.y); if y < 1.55: continue
		var c := ctl_img.get_pixel(int((p.x / 240.0 + 0.5) * 960), int((p.y / 240.0 + 0.5) * 960)); var nx := c.r * 2 - 1; var nz := c.g * 2 - 1
		if c.a > 0.28 or nx * nx + nz * nz > 0.16 or p.distance_to(Vector2(LIGHT.x, LIGHT.z)) < 2.4 or p.distance_to(Vector2(ALTAR.x, ALTAR.z)) < 3.2 or p.distance_to(Vector2(HOUSE.x, HOUSE.z)) < 4.9 or p.distance_to(Vector2(DOOR.x, DOOR.z)) < 1.7 or p.distance_to(Vector2(GUILD.x, GUILD.z)) < 6.2 or p.distance_to(Vector2(AQUA.x, AQUA.z)) < 5.6 or p.distance_to(Vector2(SUSHI.x, SUSHI.z)) < 7.0: continue
		var d := sin(p.x * 0.31 + 1.0) * cos(p.y * 0.27) + sin(p.x * 0.11 - p.y * 0.17); if rng.randf() > 0.42 + d * 0.32: continue
		var kind := "Grass"; var r := rng.randf(); if r > 0.985: kind = "Bush"
		elif r > 0.95: kind = "Flower"
		elif r > 0.72: kind = "GrassTall"
		var key := [kind, int(floor(p.x / 14.0)), int(floor(p.y / 14.0))]; var s := rng.randf_range(0.75, 1.35); var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.85, 1.2), s)), Vector3(p.x, y - 0.02, p.y))
		if not cells.has(key): cells[key] = []
		cells[key].append(xf)
	for key: Array in cells:
		var a: Array = cells[key]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh[key[0]]; mm.instance_count = a.size()
		for i in a.size(): mm.set_instance_transform(i, a[i])
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = Mats.lib.grass; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if key[0] == "Bush" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_meta("kind", key[0]); grass_root.add_child(mi)
	var km: Mesh = mesh["Kelp"]
	for i in 46:
		var a := rng.randf() * TAU; var r := rng.randf_range(50, 74); var p := Vector3(cos(a) * r, 0, sin(a) * r); p.y = Sea.ground(p.x, p.z); if p.y > -2.6 or p.y < -9.0 or absf(p.x) < 6.0: continue
		var mi := MeshInstance3D.new(); mi.mesh = km; mi.material_override = Mats.lib.leaf; mi.position = p; mi.rotation.y = a * 3.0; mi.scale = Vector3.ONE * minf(1.0, -p.y / 4.6); add_child(mi)

func _altar() -> void: ## 渡劫臺 with its winding steps
	rune = Mats.lib.rune; altar = Mats.model("altar", {"rock": "stone", "glow": "rune", "metal": "gold"}); altar.position = ALTAR + Vector3(0, -0.02, 0); add_child(altar)
	var pts := PackedVector3Array(); for k in 24: var a := TAU * k / 24.0; pts.append(Vector3(cos(a) * 3.35, 0.0, sin(a) * 3.35)); pts.append(Vector3(cos(a) * 2.45, 0.30, sin(a) * 2.45)); pts.append(Vector3(cos(a) * 3.35, -0.5, sin(a) * 3.35))
	var cs := ConvexPolygonShape3D.new(); cs.points = pts; _body(altar, cs, Vector3.ZERO); for k in 4: var a := PI * 0.25 + PI * 0.5 * k; _cyl(altar, 0.34, 3.0, Vector3(cos(a) * 3.12, 1.4, sin(a) * 3.12))
	var st: Node3D = (load("res://assets/models/step.glb") as PackedScene).instantiate(); var mesh: Mesh = Mats.find_meshes(st)[0].mesh; st.free(); var xs: Array[Transform3D] = []; var left := 0.35; var prev := STEPS[0]
	for i in range(1, 121):
		var q := path(i / 120.0); left -= q.distance_to(prev); if left <= 0.0: left = 0.52; var d := (q - prev).normalized(); xs.append(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y) + sin(i * 2.7) * 0.06), Vector3(q.x, Sea.ground(q.x, q.y) + 0.025, q.y)))
		prev = q
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xs.size(); for i in xs.size(): mm.set_instance_transform(i, xs[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = Mats.lib.stone; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = 90.0; add_child(mi)
	for q: Vector2 in [Vector2(16.4, -22.3), Vector2(12.2, -24.0), Vector2(7.95, -20.1), Vector2(11.25, -20.1)]:
		var lp := _put("stone_lamp", Vector3(q.x, Sea.ground(q.x, q.y) - 0.05, q.y), 0.4, 1.0, {"rock": "stone"}); _cyl(self, 0.2, 1.2, Vector3(q.x, Sea.ground(q.x, q.y) + 0.6, q.y)); for x in Mats.find_meshes(lp): x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.visibility_range_end = 60.0
static func path(u: float) -> Vector2: ## the same Catmull-Rom curve the terrain was cut along
	var n := STEPS.size() - 1; var f := clampf(u, 0.0, 0.9999) * n; var i := int(f); var t := f - i; var a := STEPS[maxi(i - 1, 0)]; var b := STEPS[i]; var c := STEPS[i + 1]; var d := STEPS[mini(i + 2, n)]; return 0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t)
func _lamps() -> void: ## lamps that wake up at dusk, the turning light of the lighthouse and fireflies
	for q: Array in [[at_sushi(Vector3(-2.0, 2.9, 0.6)), Color(1.0, 0.80, 0.52), 1.7, 8.8], [at_sushi(Vector3(2.0, 2.9, -2.4)), Color(1.0, 0.74, 0.44), 1.7, 8.9], [STALL + Vector3(0.6, 2.05, -1.2), Color(1.0, 0.72, 0.38), 1.9, 8.5], [Vector3(-1.02, 2.95, 47.4), Color(1.0, 0.74, 0.42), 1.7, 9.0], [ALTAR + Vector3(0, 1.5, 0), Color(0.45, 0.90, 1.0), 1.1, 7.0], [Vector3(14.0, 11.6, -22.0), Color(0.55, 0.92, 1.0), 0.9, 7.0], [at_guild(Vector3(0, 3.0, -0.4)), Color(1.0, 0.76, 0.44), 2.1, 8.9], [at_aqua(Vector3(-1.3, 2.4, -4.6)), Color(0.45, 0.88, 1.0), 1.6, 8.9], [DOOR + Vector3(0.5, 2.1, 0.2), Color(1.0, 0.74, 0.42), 1.8, 8.6]]:
		var o := OmniLight3D.new(); o.position = q[0]; o.light_color = q[1]; o.set_meta("e", q[2]); o.omni_range = q[3]; o.light_specular = 0.4; o.visible = false; if q[3] < 9.0: o.light_cull_mask = 1
		add_child(o); lights.append(o)
	house_lamp = lights[-1]; lights[0].set_meta("day", 0.55); lights[1].set_meta("day", 0.4); lights[-3].set_meta("day", 0.5) # the hall is lit all day
	fire_light.light_cull_mask = 1; beam = Node3D.new(); beam.position = LIGHT + Vector3(0, 8.95, 0); beam.visible = false; add_child(beam)
	for k in 2: var c := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.35; cm.bottom_radius = 6.5; cm.height = 95.0; cm.cap_top = false; cm.cap_bottom = false; cm.radial_segments = 24; cm.rings = 1; c.mesh = cm; c.position = Vector3(0, 0, 47.5 * (1.0 if k == 0 else -1.0)); c.rotation.x = -PI * 0.5 if k == 0 else PI * 0.5; c.material_override = Mats.make("beam", {noise_t = Mats.noise, k = 0.12}); c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; beam.add_child(c)
	flies = Fx.parts("dot", 34, 5.0, 0.045, [Color(0.75, 1.0, 0.35, 0), Color(0.80, 1.0, 0.40, 0.95), Color(0.75, 1.0, 0.35, 0.15), Color(0.80, 1.0, 0.40, 0.9), Color(0.75, 1.0, 0.35, 0)], {box = Vector3(11, 0.9, 11), v0 = 0.08, v1 = 0.35, spread = 180.0, s0 = 0.5}); flies.emitting = false; add_child(flies)
func _night_props(cam: Vector3) -> void:
	var on := smoothstep(0.15, 0.6, night); for o in lights: var d := o.global_position.distance_to(cam); var k := maxf(on, o.get_meta("day", 0.0)); o.visible = k > 0.0 and d < 55.0; o.light_energy = o.get_meta("e") * k * smoothstep(55.0, 40.0, d)
	if _built < 1: house_lamp.visible = false
	if _aq < 1: lights[-2].visible = false
	if _su < 0: lights[0].visible = false; lights[1].visible = false
	Mats.lib.window.set_shader_parameter("emit", lerpf(0.22, 2.1, on))
	beam.visible = on > 0.2 and storm < 0.5; beam.rotation.y = Sea.time * 0.42; for c: MeshInstance3D in beam.get_children(): c.material_override.set_shader_parameter("k", 0.11 * on * on)
	fire_light.omni_range = lerpf(4.5, 9.0, on); rune.set_shader_parameter("emit", lerpf(0.45, 1.5, on) + storm * 1.6 + flash * 2.0)
	var isle := Vector2(cam.x, cam.z).length() < 42.0; flies.emitting = on > 0.6 and isle; if isle: flies.position = Vector3(cam.x, maxf(Sea.ground(cam.x, cam.z), 0.5) + 1.0, cam.z)
	for g in gulls: g.visible = night < 0.5 and storm < 0.3
	if on > 0.0: Sfx.loop("amb_night", on * 0.55 * smoothstep(75.0, 30.0, Vector2(cam.x, cam.z).length()))

## 房子: a sign on an empty plot, then one of five houses
const SOLID := [[], [[3.4, 2.4, 2.8, 0, 0]], [[4.3, 2.6, 3.3, 0, 0]], [[4.8, 3.0, 3.8, 0, 0]], [[5.0, 3.0, 4.0, 0, 0], [2.4, 4.0, 2.4, 2.95, 0.35]], [[5.2, 3.0, 4.1, 0, 0], [2.8, 4.0, 2.8, 3.15, 0.3]], [[5.6, 3.0, 4.4, 0, 0], [1.7, 4.0, 1.7, 3.05, 0.9], [1.7, 4.0, 1.7, -3.05, 0.9]], [[5.8, 3.0, 4.6, 0, 0], [2.2, 4.0, 2.2, 3.55, 0.2], [2.2, 4.0, 2.2, -3.55, 0.2]]]
const POSTS := [[], [], [-1.9, -0.75, 0.75, 1.9], [], [-2.0, -0.85, 0.85, 2.0], [-2.05, -0.9, 0.9, 2.05], [-2.3, -0.95, 0.95, 2.3], [-2.4, -1.0, 1.0, 2.4]]
const HALF := [0.0, 0.0, 1.6, 0.0, 1.9, 1.95, 2.1, 2.2] ## front wall of each house
func _house() -> void:
	var h: int = host.get("home", Game.s.home); if h == _built: return
	var first := _built < 0; _built = h; if house: house.queue_free()
	var dir := DOOR - HOUSE; house = Mats.model("house%d" % h); house.position = HOUSE; house.rotation.y = atan2(-dir.x, -dir.z); add_child(house)
	for b: Array in SOLID[h]: _box(house, Vector3(b[0], b[1], b[2]), Vector3(b[3], b[1] * 0.5, b[4]))
	if h == 0: _box(house, Vector3(1.2, 1.6, 0.2), Vector3(0, 0.8, -2.15)); _box(house, Vector3(1.0, 0.4, 2.0), Vector3(-1.0, 0.2, 0.5))
	for x: float in POSTS[h]: _cyl(house, 0.12, 2.2, Vector3(x, 1.1, -(HALF[h] + 1.3)))
	if h in [2, 4, 5, 6, 7]: _box(house, Vector3(4.4, 0.16, 1.5), Vector3(0, 0.10, -(HALF[h] + 0.75)))
	if not first and h > 0 and host.is_empty(): raise_dust()
## 獵魚公會: floor, walls and roof one can walk under, the keeper behind the counter and 重生臺 on the right
func _guild() -> void:
	var g := Mats.model("guild"); g.position = GUILD; g.rotation.y = GUILD_ROT; add_child(g)
	_box(g, Vector3(10.2, 0.30, 7.5), Vector3(0, 0.13, 0)); _box(g, Vector3(9.4, 0.16, 1.6), Vector3(0, 0.05, -4.42), Vector3(-0.20, 0, 0)); _box(g, Vector3(10.0, 3.8, 0.34), Vector3(0, 2.0, 3.72)); for x: float in [-5.0, 5.0]: _box(g, Vector3(0.34, 3.8, 7.4), Vector3(x, 2.0, 0))
	_box(g, Vector3(10.6, 0.2, 8.4), Vector3(0, 4.05, 0)); for x: float in [-4.98, -1.95, 1.95, 4.98]: _cyl(g, 0.24, 3.6, Vector3(x, 2.0, -3.72))
	_box(g, Vector3(3.4, 1.4, 0.9), Vector3(-2.95, 0.9, 1.55)); keeper = Rig.new(); keeper.setup("keeper"); g.add_child(keeper); keeper.position = Vector3(-2.95, 0.30, 2.45); keeper.scale = Vector3.ONE * 1.12; keeper.mode = "merchant"; keeper.t = 5.0
	reborn = Mats.model("reborn"); g.add_child(reborn); reborn.position = Vector3(2.9, 0.28, 0.9); _cyl(reborn, 1.40, 0.44, Vector3(0, 0.22, 0)); for k in 4: var a := PI * 0.25 + PI * 0.5 * k; _cyl(reborn, 0.16, 2.0, Vector3(cos(a) * 1.28, 1.0, sin(a) * 1.28))
	for x: float in [-3.4, 3.4]: var q := at_guild(Vector3(x, 0, -6.0)); _put("stone_lamp", Vector3(q.x, Sea.ground(q.x, q.z) - 0.05, q.z), 0.4, 1.0, {"rock": "stone"}); _cyl(self, 0.2, 1.2, Vector3(q.x, Sea.ground(q.x, q.z) + 0.6, q.z))
func rebirth_fx() -> void: ## a pillar of light through the roof of the hall
	var at := reborn_at() + Vector3(0, 0.4, 0); var m := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 1.15; cm.bottom_radius = 0.95; cm.height = 40.0; cm.cap_top = false; cm.cap_bottom = false; cm.radial_segments = 36; m.mesh = cm; var mt := Mats.make("ward", {noise_t = Mats.noise, col = Color("#bfe6ff"), k = 0.0}); m.material_override = mt; m.position = at + Vector3(0, 20, 0); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	var li := OmniLight3D.new(); li.light_color = Color(0.70, 0.88, 1.0); li.omni_range = 9.0; li.light_energy = 0.0; li.position = at + Vector3(0, 1.4, 0); add_child(li); var tw := create_tween(); tw.tween_method(func(x: float) -> void: mt.set_shader_parameter("k", x); li.light_energy = x * 5.0, 0.0, 1.0, 0.35); tw.tween_interval(2.0); tw.tween_method(func(x: float) -> void: mt.set_shader_parameter("k", x); li.light_energy = x * 5.0, 1.0, 0.0, 1.8); tw.tween_callback(func() -> void: m.queue_free(); li.queue_free())
	var c := Fx.parts("spark", 60, 2.2, 0.13, [Color(1, 1, 1, 1), Color(0.65, 0.88, 1.0, 0.9), Color(1.0, 0.85, 0.5, 0.0)], {sphere = 0.8, v0 = 1.0, v1 = 3.4, spread = 60.0, g = Vector3(0, 1.4, 0), once = true}); add_child(c); c.position = at; c.emitting = true; get_tree().create_timer(3.0).timeout.connect(c.queue_free)
## 水族館: a sign on an empty plot until it is built, then a tank with the fish that were put in
func _aqua() -> void:
	var on := 1 if host.get("aqua", Game.s.aqua) else 0; var fish_in: Array = host.get("tank", Game.s.tank)
	if on != _aq:
		var first := _aq < 0; _aq = on; if aqua: aqua.queue_free()
		tank.clear(); _tk = ""; aqua = Mats.model("aqua" if on else "house0"); aqua.position = AQUA; aqua.rotation.y = AQUA_ROT; add_child(aqua)
		if on: _box(aqua, Vector3(9.5, 4.2, 6.1), Vector3(0, 2.1, 0)); _box(aqua, Vector3(2.6, 0.16, 1.1), Vector3(3.17, 0.05, -3.5), Vector3(-0.14, 0, 0))
		else: _box(aqua, Vector3(1.2, 1.6, 0.2), Vector3(0, 0.8, -2.15)); _box(aqua, Vector3(1.0, 0.4, 2.0), Vector3(-1.0, 0.2, 0.5))
		if on and not first and host.is_empty(): aqua.scale = Vector3(1.0, 0.05, 1.0); aqua.create_tween().tween_property(aqua, "scale", Vector3.ONE, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); raise_dust(AQUA, 4.4)
	var key := "" if on == 0 else ",".join(fish_in.map(func(f: Dictionary) -> String: return str(f.id))); if key == _tk: return
	_tk = key; for o in tank: o.n.queue_free()
	tank.clear(); var i := 0
	for f: Dictionary in fish_in:
		var n := Fishing.fish_model(f.sp, f.get("mut", 0)); aqua.add_child(n); var m: ShaderMaterial = n.get_meta("mat"); m.set_shader_parameter("wag_speed", 5.0); m.set_shader_parameter("phase", i * 1.7); for mi in Mats.find_meshes(n): mi.visibility_range_end = 46.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tank.append({n = n, f = Db.FISH[f.sp], sp = f.sp, sc = clampf(Db.FISH[f.sp].show * 0.55, 0.46, 1.45), a = i * TAU / 3.0 + i * 0.4, y = fposmod(i * 0.37, 1.0)}); i += 1
## 壽司店: an empty plot, then a shop one can walk into. Guests and cooks are only there to be seen, the numbers live in game.gd
func _sushi() -> void:
	var l: int = host.get("sushi", Game.s.shop.lv); if l == _su and cooks.size() == (Game.s.shop.staff if host.is_empty() else 1 if l >= 0 else 0): return
	var first := _su < -1; var grown := l != _su; _su = l
	if grown:
		if sushi: sushi.queue_free()
		sitting.clear(); cooks.clear(); sushi = Mats.model("house0" if l < 0 else "sushi%d" % l, {"glow": "window"} if l >= 0 else {}); sushi.position = SUSHI; sushi.rotation.y = SUSHI_ROT; add_child(sushi)
		if l < 0: _box(sushi, Vector3(1.2, 1.6, 0.2), Vector3(0, 0.8, -2.15)); _box(sushi, Vector3(1.0, 0.4, 2.0), Vector3(-1.0, 0.2, 0.5)); return
		_box(sushi, Vector3(9.8, 0.30, 7.8), Vector3(0, 0.13, 0)); _box(sushi, Vector3(3.2, 0.16, 1.6), Vector3(0, 0.05, -4.55), Vector3(-0.20, 0, 0)); _box(sushi, Vector3(9.7, 3.6, 0.30), Vector3(0, 2.0, 3.78)); for x: float in [-4.78, 4.78]: _box(sushi, Vector3(0.30, 3.6, 7.5), Vector3(x, 2.0, 0))
		for x: float in [-3.12, 3.12]: _box(sushi, Vector3(3.4, 3.6, 0.30), Vector3(x, 2.0, -3.80))
		_box(sushi, Vector3(9.8, 0.2, 7.8), Vector3(0, 3.95, 0)); _box(sushi, Vector3(7.4, 1.15, 0.8), Vector3(0, 0.70, 0.73)); _box(sushi, Vector3(1.9, 1.2, 0.6), Vector3(-3.0, 0.6, 3.35)); _box(sushi, Vector3(0.7, 1.0, 0.7), Vector3(4.18, 0.5, -3.15))
		if not first and host.is_empty(): sushi.scale = Vector3(1.0, 0.05, 1.0); sushi.create_tween().tween_property(sushi, "scale", Vector3.ONE, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); raise_dust(SUSHI, 4.6)
	while l >= 0 and cooks.size() < (Game.s.shop.staff if host.is_empty() else 1): var c := Rig.new(); c.setup("chef"); sushi.add_child(c); var i := cooks.size(); c.position = Vector3(-2.8 + 1.15 * i, 0.30, 1.75 + 0.35 * (i % 2)); c.scale = Vector3.ONE * 1.1; c.mode = "merchant"; c.t = i * 2.7; cooks.append(c)
static func seat_at(i: int, n: int) -> Vector3: return Vector3((i - (n - 1) * 0.5) * 0.86, 0.30, -0.45)
func _serve(dt: float, cam: Vector3) -> void: ## walk in, sit down, eat, leave
	if _su < 0 or not host.is_empty(): return
	var near := cam.distance_to(SUSHI) < 46.0; var on := {}
	if near:
		for g: Dictionary in Game.guests:
			on[g.id] = true; if not sitting.has(g.id): var r := Rig.new(); r.setup("guest%d" % g.who); sushi.add_child(r); r.scale = Vector3.ONE * 1.08; var q := Ui.shade3(""); r.add_child(q); q.position.y = 1.86; var pl := Mats.model("sushi_plate"); sushi.add_child(pl); pl.scale = Vector3.ONE * 0.46; pl.visible = false; sitting[g.id] = {rig = r, sign = q, plate = pl}
			var o: Dictionary = sitting[g.id]; var seat := seat_at(g.seat, Db.seats(_su)); var door := Vector3(0.3 * signf(seat.x), 0.30, -5.2); var aisle := Vector3(seat.x, 0.30, -1.55); var rig: Rig = o.rig; var u := clampf(float(g.t) / 3.4, 0.0, 1.0)
			if g.state == "go": u = 1.0 - u
			if g.state in ["come", "go"]:
				var a := door.lerp(Vector3(door.x, 0.30, -3.3), smoothstep(0.0, 0.34, u)); var p := a.lerp(aisle, smoothstep(0.34, 0.82, u)).lerp(seat, smoothstep(0.82, 1.0, u)); var d := p - rig.position; rig.mode = "move"; rig.speed = 3.4; if d.length() > 0.004: rig.rotation.y = lerp_angle(rig.rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-dt * 9.0))
				rig.position = p; o.sign.text = "！" if g.get("angry", false) and g.state == "go" else ""
			else: rig.position = seat + Vector3(0, 0.42, 0); rig.rotation.y = lerp_angle(rig.rotation.y, PI, 1.0 - exp(-dt * 9.0)); rig.mode = "eat" if g.state == "eat" else "sit"; rig.pull = 0.0; o.sign.text = "…" if g.state == "wait" and float(g.t) < 40.0 else ("！" if g.state == "wait" else "♪" if float(g.t) > 1.5 else ""); if g.state == "eat": rig.sit = true
			if g.state not in ["wait", "eat"]: rig.sit = false
			o.plate.visible = g.state == "eat" and float(g.t) < 7.0; if o.plate.visible and o.get("sp", "") != g.sp: o.sp = g.sp; o.plate.position = Vector3(seat.x, 1.26, 0.30); tint_plate(o.plate, g.sp)
	for k: int in sitting.keys(): if not on.has(k): sitting[k].rig.queue_free(); sitting[k].plate.queue_free(); sitting.erase(k)
static func tint_plate(n: Node3D, sp: String) -> void: ## the slice on the rice has the colour of the fish
	var t := n.find_child("Top", true, false); if t is MeshInstance3D: var m: ShaderMaterial = Mats.lib.wet.duplicate(); m.set_shader_parameter("tint", Color(Db.FISH[sp].tint).lerp(Color("#ff9a80"), 0.35)); for i in t.mesh.get_surface_count(): t.set_surface_override_material(i, m)
func _swim_tank(dt: float) -> void:
	var lo: Vector3 = TANK[0]; var hi: Vector3 = TANK[1]; var c := (lo + hi) * 0.5
	for o in tank:
		var bed: bool = o.f.swim == "floor"; var rx := maxf(0.3, (hi.x - lo.x) * 0.5 - 0.30 - o.sc * 0.5); var rz := maxf(0.10, (hi.z - lo.z) * 0.5 - 0.25 - o.sc * 0.30); var v: float = 0.25 + 0.16 * float(o.f.v) * (0.3 if bed else 1.0); o.a += dt * v / maxf(rx, 0.6)
		var a: float = o.a; var p := Vector3(c.x + cos(a) * rx, 0.0, c.z + sin(a) * rz); p.y = lo.y + (0.16 if o.sp != "urchin" else 0.34) * o.sc + 0.05 if bed else lerpf(lo.y + 0.22 + o.sc * 0.22, hi.y - 0.20 - o.sc * 0.25, o.y) + sin(a * 1.7 + o.y * 9.0) * 0.10; var d := Vector3(-sin(a) * rx, 0, cos(a) * rz).normalized()
		var n: Node3D = o.n; n.position = p; n.basis = Dive._pose("" if bed and o.sp not in ["flounder", "crab"] else o.sp, d).scaled(Vector3.ONE * o.sc)
func raise_dust(at := HOUSE, rad := 2.6) -> void:
	for k in 7: var a := TAU * k / 7.0; var c := Fx.parts("dot", 14, 1.8, 1.5, [Color(0.86, 0.80, 0.68, 0.0), Color(0.86, 0.80, 0.68, 0.55), Color(0.86, 0.80, 0.68, 0.0)], {add = false, sphere = 0.7, v0 = 0.5, v1 = 1.8, spread = 70.0, curve = [0.5, 1.2, 1.8], once = true, expl = 0.7}); add_child(c); c.position = at + Vector3(cos(a) * rad, 0.5, sin(a) * rad); c.emitting = true; get_tree().create_timer(2.6).timeout.connect(c.queue_free)
	if at == HOUSE: house.scale = Vector3(1.0, 0.05, 1.0); house.create_tween().tween_property(house, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
var _giggle := 12.0
func _life() -> void:
	for i in 7:
		var g := Mats.model("gull"); g.scale = Vector3.ONE * 1.5; add_child(g); gulls.append(g); g.set_meta("r", 14.0 + i * 5.0); g.set_meta("a", i * 1.7); g.set_meta("h", 13.0 + (i * 37 % 11)); g.set_meta("c", Vector3([10, -20, 30, 0, 0, -30, 20][i], 0, [40, 30, -10, 55, 70, 0, 30][i]))
		for mi in Mats.find_meshes(g): mi.material_override = Mats.make("gull", {phase = i * 1.3})

func _on_quality() -> void:
	var q := Quality.tier; sun.directional_shadow_max_distance = [38.0, 60.0, 80.0][q]; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if q == 0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; env.glow_enabled = q > 0; for mi in ground_mi: mi.lod_bias = [1.2, 2.2, 4.0][q]
	for mi: MultiMeshInstance3D in grass_root.get_children():
		var far: float = [20.0, 34.0, 48.0][q] * (2.2 if mi.get_meta("kind") == "Bush" else 1.0); mi.visibility_range_end = far; mi.visibility_range_end_margin = 4.0; mi.multimesh.visible_instance_count = int(mi.multimesh.instance_count * [0.45, 0.75, 1.0][q])

func _process(dt: float) -> void:
	Sea.tick(dt); var cam := get_viewport().get_camera_3d(); _sky(Game.s.clock)
	if cam and not under: _weather(cam.global_position, dt)
	if under: return
	if cam: _night_props(cam.global_position)
	if cam and not tank.is_empty() and cam.global_position.distance_to(AQUA) < 50.0: _swim_tank(dt)
	if cam and sushi: _serve(dt, cam.global_position)
	if cam and cam.global_position.distance_to(AQUA) < 20.0: _giggle -= dt; if _giggle < 0.0: _giggle = randf_range(24.0, 60.0); if tank.any(func(o: Dictionary) -> bool: return o.sp == "voice"): Sfx.play("shriek" if randf() < 0.5 else "clown", 0.4)
	if cam: Sfx.loop("amb_sea", (1.0 - 0.92 * dead) * (1.0 - 0.5 * toll) * lerpf(0.60, 0.26, clampf(absf(cam.global_position.length() - 48.0) / 90.0, 0.0, 1.0)))
	if cam: var s := 1.5; ocean.position = Vector3(snappedf(cam.global_position.x, s), 0, snappedf(cam.global_position.z, s))
	var t := Sea.time
	for g in gulls:
		var a: float = g.get_meta("a") + t * 5.0 / g.get_meta("r"); var r: float = g.get_meta("r"); var c: Vector3 = g.get_meta("c"); g.position = c + Vector3(cos(a) * r, g.get_meta("h") + sin(t * 0.5 + r) * 1.5, sin(a) * r); g.rotation = Vector3(0, -a + PI, 0.35)
	for b in buoys: b.position.y = Sea.height(b.position.x, b.position.z); b.rotation.x = sin(t * 0.9 + b.position.x) * 0.09; b.rotation.z = cos(t * 0.8 + b.position.z) * 0.09
	fire_light.light_energy = 1.5 + night * 1.3 + sin(t * 13.0) * 0.2 + sin(t * 23.0) * 0.15
