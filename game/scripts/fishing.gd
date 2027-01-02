class_name Fishing extends Node3D
## 釣: cast -> wait -> red bite alert -> tap tug-of-war -> landed fish. The pulling itself is tuned in tug.gd.
signal bite
signal landed(fish: Dictionary)
var p: Player
var state := "idle" ## idle, cast, wait, bite, fight, land, lost
var t := 0.0
var aim_yaw := 0.0
var strain := 0.0
var tug: Tug
var me: float: ## my share of the tug bar
	get: return tug.me if tug else Tug.START
	set(v): if tug: tug.me = v
var surge: float:
	get: return tug.surge if tug else 0.0
var hand := 1.0 ## which rail of a large boat the angler stands at
var sp := "" ## a species, or "junk:tire", "chest:2"
var mut := 0 ## 夜晚變異
var cross := false ## 跨級: from the next colour up or down
var lure: Lure
var cm := 0.0
var q := 1.0
var rod: Node3D
var rod_kind := -1
var rod_len := 2.3
var rod_mats: Array[ShaderMaterial] = []
var bob: Node3D
var line: MeshInstance3D
var fish_node: Node3D
var fish_mat: ShaderMaterial
var shoals: Array[Dictionary] = []
var _bend := Vector3.ZERO; var _target := Vector3.ZERO; var _from := Vector3.ZERO; var _wait := 3.0; var _nib := 0.0; var _dir := Vector3.FORWARD; var _tips := 0; var _spl := 0.0; var _fight := 0.0
const MIN_DEPTH := 6.0
func setup(pl: Player) -> void:
	p = pl; bob = Mats.model("bobber"); bob.top_level = true; bob.scale = Vector3.ONE * 1.5; bob.visible = false; add_child(bob); line = MeshInstance3D.new(); line.mesh = ImmediateMesh.new(); line.top_level = true; line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(line)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.95, 0.98, 1.0, 0.75); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; line.material_override = m; _shoals()
static func fish_model(s: String, mu := 0) -> Node3D:
	var n: Node3D = (load("res://assets/models/fish_%s.glb" % s) as PackedScene).instantiate(); var m := fish_material(s, mu)
	for mi in Mats.find_meshes(n): mi.material_override = m
	n.set_meta("mat", m); return n
static func fish_material(s: String, mu := 0) -> ShaderMaterial:
	var fl: bool = s in ["flounder", "crab"] or Db.FISH[s].has("flat"); return Mats.make("fish", {tex = Mats.t("fish_" + s), tex_n = Mats.t("fish_%s_n" % s), under_pale = 1.0 if fl else 0.0, wag = {crab = 0.0, shrimp = 0.025, glass = 0.022, cuttle = 0.024, mimic = 0.020, angler = 0.035, diver = 0.030, eel = 0.085, lantern = 0.075, dragon = 0.065, isopod = 0.010, seadevil = 0.028, mermaid = 0.032, coela = 0.036, gulper = 0.060, echo = 0.042, bones = 0.028, swallower = 0.030, eyeel = 0.060, urchin = 0.0, barrel = 0.030, sail = 0.040, pelican = 0.050, loosejaw = 0.045, scope = 0.050, ares = 0.028, lizard = 0.030, tubeworm = 0.014, clapper = 0.055, voice = 0.016, anchor = 0.014, warden = 0.024, tremor = 0.060}.get(s, 0.055), flap = {voice = 0.060, anchor = 0.038}.get(s, 0.0), shine = {crab = 0.35, flounder = 0.35, grouper = 0.25, angler = 0.3, mimic = 0.4, diver = 0.3, eel = 0.6, dragon = 0.5, isopod = 0.35, seadevil = 0.3, mermaid = 0.4, ghost = 0.55, coela = 0.4, gulper = 0.4, echo = 0.5, bones = 0.12, swallower = 0.7, eyeel = 0.7, urchin = 0.08, barrel = 0.6, sail = 0.6, pelican = 0.25, loosejaw = 0.5, scope = 0.3, ares = 0.45, lizard = 0.5, tubeworm = 0.3, clapper = 0.55, voice = 0.45, anchor = 0.35, warden = 0.4, tremor = 0.6}.get(s, 1.0), irid = Color(Db.FISH[s].tint), dim = {scope = 0.60, eyeel = 0.85}.get(s, 1.0), glow_k = Db.FISH[s].get("glow", 0.0), pulse = 0.35 if s in ["lantern", "angler", "seadevil", "bones", "pelican", "loosejaw", "tubeworm", "warden", "ares", "clapper", "tremor"] else 0.12, see = Db.FISH[s].get("see", 0.0), mut = [0.0, 0.60, 0.80, 1.0][mu], mut_col = Color(Db.MUTS[mu].c)})
func _catch(s: String) -> Node3D: ## what comes up on the hook
	return fish_model(s, mut) if Db.FISH.has(s) else Mats.unit(Db.info(s).model)
func _shoals() -> void: ## dark drifting shadows; diving mask makes them readable, casting near one shortens the wait
	var rng := RandomNumberGenerator.new(); rng.seed = 77
	for i in 178:
		var a := rng.randf() * TAU; var r := rng.randf_range(78, 395) if i < 26 else sqrt(rng.randf_range(450.0 * 450.0, 1460.0 * 1460.0)) if i < 66 else sqrt(rng.randf_range(1520.0 * 1520.0, 2260.0 * 2260.0)) if i < 104 else sqrt(rng.randf_range(2330.0 * 2330.0, 3060.0 * 3060.0)) if i < 142 else sqrt(rng.randf_range(3760.0 * 3760.0, 4720.0 * 4720.0)); var c := Vector3(cos(a) * r, 0, sin(a) * r); var dep := Sea.depth(c.x, c.z); var ok := Db.FISH_ORDER.filter(func(s: String) -> bool: return s not in ["mimic", "crab", "isopod", "echo", "urchin", "lizard", "tubeworm", "warden"] and dep >= Db.FISH[s].d[0] and dep <= Db.FISH[s].d[1]); if ok.is_empty(): continue
		var s: String = ok[rng.randi() % ok.size()]; var n := Node3D.new(); n.position = c; n.top_level = true; add_child(n); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = Mats.t("fish_" + s); m.albedo_color = Color(0.0, 0.05, 0.10, 0.34); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.render_priority = 2
		for k in (7 if s not in ["diver", "mermaid", "ghost", "coela", "gulper", "bones"] and Db.FISH[s].layer < 4 else 1): var qd := MeshInstance3D.new(); var pm := PlaneMesh.new(); var asp := float(m.albedo_texture.get_height()) / m.albedo_texture.get_width(); pm.size = Vector2(1.0, asp) * (0.7 if s == "shrimp" else maxf(1.0, Db.FISH[s].show * (1.6 if s in ["diver", "mermaid"] else 1.0))); qd.mesh = pm; qd.material_override = m; qd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; qd.visibility_range_end = 70.0; n.add_child(qd); qd.set_meta("k", Vector2(rng.randf_range(1.2, 3.6), rng.randf() * TAU))
		shoals.append({node = n, sp = s, mat = m, c = c, ph = rng.randf() * TAU})
func near_shoal(pos: Vector3) -> Dictionary:
	for s in shoals: if Vector2(s.node.position.x - pos.x, s.node.position.z - pos.z).length() < 8.0: return s
	return {}
func _set_rod() -> void:
	var k: int = Game.s.rod; if k == rod_kind: return
	rod_kind = k; if rod: rod.queue_free(); rod = null; rod_mats.clear()
	if k < 0: return
	rod = Mats.model("rod%d" % (k + 1)); rod.top_level = true; add_child(rod); rod_len = [2.3, 2.5, 2.6, 2.7, 2.75, 2.8, 2.85, 2.9, 2.95, 3.0][k]
	for mi in Mats.find_meshes(rod):
		for i in mi.mesh.get_surface_count(): var n := mi.mesh.surface_get_material(i).resource_name; var m := Mats.make("rod", {len = rod_len, rough = 0.28 if n == "metal" else (0.85 if n == "cloth" else 0.42), metal = 0.8 if n == "metal" else 0.0}); mi.set_surface_override_material(i, m); rod_mats.append(m)
func press() -> void: ## the 釣 button
	match state:
		"idle":
			if Game.s.rod < 0: Game.toast.emit("還沒有魚竿，先去跟商人買一支", "bad"); Sfx.play("deny"); return
			if not p.aboard: Game.toast.emit("要先上船，到水深 %d 公尺以上才能下竿" % int(MIN_DEPTH), "bad"); Sfx.play("deny"); return
			if Sea.depth(p.boat.position.x, p.boat.position.z) < MIN_DEPTH: Game.toast.emit("這裡太淺了，再往外海開一點", "bad"); Sfx.play("deny"); return
			_cast()
		"wait": _reset(); Sfx.play("reel")
		"bite": _begin_fight()
func _cast() -> void:
	aim_yaw = p.yaw; hand = 1.0; if p.boat.kind >= 2: var rel := wrapf(p.yaw - p.boat.yaw, -PI, PI); hand = -1.0 if rel > 0.0 else 1.0; aim_yaw = p.boat.yaw - hand * clampf(absf(rel), PI * 0.5 - 0.5, PI * 0.5 + 0.5) # large hulls: work over the rail
	_dir = Vector3(-sin(aim_yaw), 0, -cos(aim_yaw)); state = "cast"; t = 0.0; p.boat.vel *= 0.3; bob.visible = false; Sfx.play("cast")
	var side := Vector3(-_dir.z, 0, _dir.x); _target = p.boat.position + _dir * (p.boat.half() + 5.6) - side * 1.5; if p.boat.kind >= 2: _target = p.boat.global_transform * p.stand() + _dir * (p.boat._side() + 6.0) - side * 1.0
	_target.y = 0.0
func _pick() -> void:
	var dep := Sea.depth(_target.x, _target.z); var sh := near_shoal(_target); var bag: Array = []; var tot := 0.0; mut = Game.mut_now(); cross = false; var call_ := lure != null and lure.here(_target); var luck := randf() if Game.s.caught > 0 and not call_ else 1.0
	if luck < Db.CHEST_RATE + Db.JUNK_RATE: # something nobody misses
		mut = 0; cm = 0.0; q = 1.0; _wait = randf_range(2.0, 4.6); sp = "%s:%d" % [Game.chest_kind(), Db.layer_of(dep) + 1]; if luck < Db.CHEST_RATE: return
		sp = "junk:" + Db.pick_junk(Db.layer_of(dep) + 1); return
	for s: String in Db.FISH_ORDER:
		var f: Dictionary = Db.FISH[s]; var w: float = f.w if dep >= f.d[0] and dep <= f.d[1] else 0.0
		if s == "crab" and _target.x > 30.0: w *= 2.2
		if not sh.is_empty() and sh.sp == s: w *= 5.0
		if not Game.s.best.has(s): w *= 1.35
		tot += w; bag.append([s, w])
	var r := randf() * tot; sp = "mackerel"
	for b: Array in bag: r -= b[1]; if b[1] > 0.0 and r <= 0.0: sp = b[0]; break
	if Game.s.caught == 0: sp = "mackerel" # a gentle first catch
	elif Game.s.caught >= 5: var cs := Db.pick_cross(dep); if cs != "": sp = cs; cross = true
	if call_: sp = "echo"; cross = false
	if p.world.trench and p.world.trench.awake(_target): sp = "warden"; cross = false; call_ = true
	var u := pow(randf(), 1.5); var L: Array = Db.FISH[sp].len; cm = snappedf(lerpf(L[0], L[1], u) * (1.0 + 0.1 * mut), 0.1); q = snappedf(0.85 + u * 0.75, 0.01)
	_wait = randf_range(2.4, 6.0) / (1.0 + Game.stat("sense") / 100.0) * (0.5 if not sh.is_empty() else 1.0); if Game.s.caught == 0: _wait = 2.4
	if call_: _wait = 3.2
func _begin_fight() -> void:
	state = "fight"; t = 0.0; _fight = 0.0; p.hud.alert(false); tug = Tug.new(sp, Game.power(), Game.s.caught == 0); if sp == "cuttle": p.hud.ink()
	Sfx.play("hook"); Sfx.music("fight" if not tug.boss() else "boss"); if tug.boss(): Sfx.play("scream" if sp == "echo" else "toll")
	if sp == "voice": Sfx.play(["shriek", "clown"].pick_random(), 0.9)
	if cross: p.hud.pop("跨級！"); Sfx.play("ding", 0.7, 0.75)
	if tug.danger: Game.s.hearts = true # from now on the hearts stay on screen
	if lure and (sp == "echo" or lure.state == "trap"): lure.gone()
	if sp == "warden" and p.world.trench: p.world.trench.hush(_target)
	bob.visible = false; if fish_node: fish_node.queue_free()
	fish_node = _catch(sp); if fish_node.has_meta("mat"): fish_mat = fish_node.get_meta("mat"); fish_mat.set_shader_parameter("wag_speed", 17.0); fish_mat.set_shader_parameter("wag", {crab = 0.0, isopod = 0.02, echo = 0.07, bones = 0.05, coela = 0.07, urchin = 0.0, pelican = 0.07, swallower = 0.06, tubeworm = 0.03, warden = 0.05, ares = 0.06}.get(sp, 0.10))
	fish_node.top_level = true; add_child(fish_node); fish_node.scale = Vector3.ONE * Db.info(sp).show * 1.15; Fx.splash(p.world, _target, 1.2)
func tap() -> void: ## one screen tap while fighting
	if state != "fight": return
	var crit := tug.tap(); p.rig.kick = 1.0; _tips += 1; Sfx.play("tap", 0.5 + me * 0.5, 0.9 + me * 0.5)
	if crit: p.hud.pop("爆發！")
	if Game.settings.vibrate: Input.vibrate_handheld(14)
func dodge() -> void: ## 閃
	if state != "fight" or not tug.danger: return
	if tug.dodge(): p.hud.pop("閃過！"); Sfx.play("dodge"); p.rig.kick = 1.0
	else: Sfx.play("click", 0.5)
func _bitten() -> void:
	Fx.splash(p.world, fish_node.global_position * Vector3(1, 0, 1), 1.8); Sfx.play("hurt"); if Game.settings.vibrate: Input.vibrate_handheld(260)
	if Game.hurt(): fish_node.queue_free(); fish_node = null; tug = null; Sfx.music(p.world.mood()); _reset(); Game.fainted.emit()
func _end(win: bool) -> void:
	Sfx.music(p.world.mood()); strain = 0.0
	if win:
		state = "land"; t = 0.0; _from = fish_node.global_position; Sfx.play("splash"); Fx.splash(p.world, Vector3(_from.x, 0, _from.z), 1.6)
		if Game.settings.vibrate: Input.vibrate_handheld(90)
	else: Game.toast.emit("%s掙脫了……再試一次" % Db.info(sp).name, "bad"); Sfx.play("lost"); Fx.splash(p.world, Vector3(fish_node.global_position.x, 0, fish_node.global_position.z), 1.0); fish_node.queue_free(); fish_node = null; _reset()
func _reset() -> void: state = "idle"; t = 0.0; bob.visible = false; strain = 0.0; p.hud.alert(false); p._snap = false
func tip() -> Vector3: return rod.global_transform * (Vector3(0, 0, -rod_len) + _bend) if rod else p.global_position
func _process(dt: float) -> void:
	_set_rod(); t += dt; for s in shoals: _swim_shoal(s)
	if rod == null: return
	var show_rod := state != "idle" or (p.aboard and p.boat.vel.length() < 0.6 and false); rod.visible = show_rod; line.visible = false; if not show_rod: return
	var side := Vector3(-_dir.z, 0, _dir.x); var lift := 0.62; var sway := 0.0; var bend := Vector3(0, -0.10, 0); var surf := Sea.height(_target.x, _target.z)
	match state:
		"cast":
			p.rig.mode = "cast"; var c := clampf(t / 0.95, 0.0, 1.0); p.rig.speed = c; var back := sin(clampf(c / 0.55, 0, 1) * PI * 0.5) * (1.0 - smoothstep(0.55, 0.72, c)); lift = lerpf(0.55, 2.25, back) - 0.25 * smoothstep(0.62, 0.72, c) * (1.0 - smoothstep(0.8, 1.0, c)); bend = Vector3(0, -0.5 * back + 0.45 * smoothstep(0.55, 0.66, c) * (1.0 - smoothstep(0.7, 1.0, c)), 0)
			if c > 0.62:
				if not bob.visible: _from = tip()
				bob.visible = true; var u := (c - 0.62) / 0.38; bob.global_position = _from.lerp(Vector3(_target.x, surf, _target.z), u) + Vector3(0, sin(u * PI) * 1.6, 0)
			if c >= 1.0: state = "wait"; t = 0.0; _nib = randf_range(0.8, 1.6); _pick(); Fx.splash(p.world, Vector3(_target.x, surf, _target.z), 0.45); Sfx.play("plop")
		"wait":
			p.rig.mode = "wait"; _nib -= dt; var dip := 0.0; if _nib < 0.0: dip = sin(clampf(-_nib / 0.35, 0, 1) * PI) * 0.055; if _nib < -0.35: _nib = randf_range(0.7, 1.7); p.world.add_child(_rip(0.55)); Sfx.play("nibble", 0.4)
			bob.global_position = Vector3(_target.x, surf - dip, _target.z); bob.rotation = Vector3(sin(t * 1.7) * 0.12, 0, cos(t * 1.3) * 0.12); if t > _wait: state = "bite"; t = 0.0; bite.emit(); p.hud.alert(true); Sfx.play("ding"); Fx.splash(p.world, Vector3(_target.x, surf, _target.z), 0.8); if Game.settings.vibrate: Input.vibrate_handheld(220)
		"bite":
			p.rig.mode = "wait"; bend = Vector3(0.05, -0.55 + sin(t * 26.0) * 0.07, 0); bob.global_position = Vector3(_target.x + sin(t * 21.0) * 0.05, surf - 0.17 + sin(t * 17.0) * 0.06, _target.z); if fmod(t, 0.5) < dt: p.world.add_child(_rip(1.1))
			if t > 2.6: Game.toast.emit("沒來得及按「釣」，魚餌被吃掉了", "bad"); Sfx.play("lost"); _reset()
		"fight": lift = _do_fight(dt, side); var str01 := strain; sway = sin(t * 5.0) * 0.10 * str01; bend = Vector3(sin(t * 2.3) * 0.14, -0.55 - 0.62 * str01 + sin(t * 23.0) * 0.025, 0.12 + 0.22 * str01)
		"land":
			p.rig.mode = "reel"; p.rig.pull = 0.2; lift = 1.35; bend = Vector3(0, -0.35, 0); var u := clampf(t / 0.8, 0, 1); var to := p.global_position + _dir * 1.35 + Vector3(0, 1.15, 0) - side * 0.35; fish_node.global_position = _from.lerp(to, u) + Vector3(0, sin(u * PI) * 1.9, 0); fish_node.global_basis = Basis(side, Vector3.UP, side.cross(Vector3.UP)).rotated(_dir, sin(t * 14.0) * 0.3 * (1.0 - u) + 0.6).scaled(Vector3.ONE * minf(Db.info(sp).show, 2.2))
			if u >= 1.0: var f := Game.add_fish(sp, q, cm, mut) if Db.FISH.has(sp) else (Game.add_junk(sp.split(":")[1]) if sp.begins_with("junk") else Game.open_chest(int(sp.split(":")[1]))); f.cross = cross; fish_node.queue_free(); fish_node = null; state = "idle"; t = 0.0; Game.save_game(); landed.emit(f)
	var d := (_dir * cos(lift) + Vector3.UP * sin(lift) + side * sway).normalized(); var up := Vector3.UP if absf(d.y) < 0.98 else -_dir; rod.global_transform = Transform3D(Basis.looking_at(d, up), p.rig.hand.global_position - d * 0.22); _bend = _bend.lerp(bend, 1.0 - exp(-dt * 14.0))
	for m in rod_mats: m.set_shader_parameter("bend", _bend)
	if state == "cast" and not bob.visible: _draw_line(tip(), tip() + Vector3(0, -0.5, 0), 0.0)
	elif state == "fight" or state == "land": _draw_line(tip(), fish_node.global_transform * Vector3(-0.47, 0.0, 0.0) if fish_node else tip(), 0.0)
	else: _draw_line(tip(), bob.global_position + Vector3(0, 0.16, 0), 0.5 if state != "bite" else 0.06)
func _do_fight(dt: float, side: Vector3) -> float:
	_fight += dt; var f: Dictionary = Db.info(sp); var res := tug.step(dt)
	match tug.ev:
		"warn": Sfx.play("warn", 0.9, 0.8 if tug.boss() else 1.0)
		"hit":
			_bitten(); if state != "fight": return 0.9
		"phase": Sfx.play("scream" if sp == "echo" else "toll", 0.95, 1.12 - 0.08 * tug.segs); p.hud.pop(tug.left_text()); Fx.splash(p.world, fish_node.global_position * Vector3(1, 0, 1), 2.2); if Game.settings.vibrate: Input.vibrate_handheld(180)
	var lunge := smoothstep(0.35, 0.0, tug.hit_in) if tug.hit_in > 0.0 else 0.0
	if tug.burst: Fx.splash(p.world, fish_node.global_position * Vector3(1, 0, 1), 1.1); Sfx.play("splash", 0.7); if sp == "voice" and randf() < 0.5: Sfx.play(["shriek", "clown"].pick_random(), 0.6)
	if tug.burst: if sp == "cuttle": p.hud.ink()
	strain = lerpf(strain, tug.strain(), 1.0 - exp(-dt * 6.0)); p.rig.mode = "reel"; p.rig.pull = strain
	var near := lerpf(0.0, 2.6, clampf(me, 0, 1)) + lunge * 2.4; var c := _target - _dir * near + side * (sin(_fight * 1.35) * (1.1 + 0.5 * strain) - 0.35); var hop := absf(sin(_fight * 2.7 + sin(_fight * 1.3))); var y := Sea.height(c.x, c.z) - 0.12 + lunge * 0.9 + (hop * hop if Db.FISH.has(sp) else 0.15) * (0.42 + 0.55 * (1.0 if surge > 0.0 else 0.25))
	fish_node.global_position = Vector3(c.x, y, c.z); var to := (tip() - fish_node.global_position).normalized(); var x := -to; var z := x.cross(Vector3.UP).normalized(); var roll := sin(_fight * 9.0) * 0.55; var b := Basis(x, z.cross(x), z).rotated(x, roll + (0.7 if sp in ["flounder", "crab", "voice", "anchor"] else 0.0)); fish_node.global_basis = b.rotated(Vector3.UP, sin(_fight * 11.0) * 0.28).scaled(Vector3.ONE * f.show * 1.15)
	_spl -= dt; if _spl < 0.0 and hop < 0.35: _spl = 0.34; Fx.splash(p.world, Vector3(c.x, Sea.height(c.x, c.z), c.z), 0.65); Sfx.play("plop", 0.5)
	if res > 0: _end(true)
	elif res < 0: _end(false)
	return 0.98 + 0.22 * p.rig.kick * 0.5 - 0.16 * strain
func _rip(s: float) -> MeshInstance3D: var r := Fx.ripple(s, 1.0); r.position = Vector3(_target.x, Sea.height(_target.x, _target.z) + 0.03, _target.z); get_tree().create_timer(1.1).timeout.connect(r.queue_free); return r
func _draw_line(a: Vector3, b: Vector3, sag: float) -> void:
	line.visible = true; line.global_transform = Transform3D.IDENTITY; var im: ImmediateMesh = line.mesh; im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var cp := p.cam.global_position; var n := 14
	for i in n + 1:
		var u := float(i) / n; var c := a.lerp(b, u) - Vector3(0, sin(u * PI) * sag, 0); var dv := (b - a).cross(cp - c).normalized(); var w := 0.0016 + c.distance_to(cp) * 0.0006; im.surface_add_vertex(c - dv * w); im.surface_add_vertex(c + dv * w)
	im.surface_end()
func _swim_shoal(s: Dictionary) -> void:
	var tt := Sea.time; var n: Node3D = s.node; n.position = s.c + Vector3(sin(tt * 0.06 + s.ph) * 9.0, 0, cos(tt * 0.05 + s.ph * 2.0) * 9.0); if p.cam.global_position.distance_squared_to(n.position) > 5200.0: n.visible = false; return
	n.visible = true; var mask: bool = Game.s.gear.get("mask", false); s.mat.albedo_color.a = 0.62 if mask else 0.30
	for k: MeshInstance3D in n.get_children(): var o: Vector2 = k.get_meta("k"); var a := o.y + tt * 0.8 / o.x; var x := n.position.x + cos(a) * o.x; var z := n.position.z + sin(a) * o.x; k.global_position = Vector3(x, Sea.height(x, z) + 0.035, z); k.rotation.y = -a - PI * 0.5 + PI
