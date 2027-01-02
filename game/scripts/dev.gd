extends Node
## Development capture harness; inert unless started with `-- --shot=<name> --out=<dir>`.
var out := ""
var args := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"): var kv := a.substr(2).split("=", true, 1); args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	out = args.get("out", "user://")
	if args.has("shot") and OS.is_debug_build(): process_mode = Node.PROCESS_MODE_ALWAYS; run.call_deferred(args.shot)
func snap(n: String) -> void:
	if DisplayServer.window_can_draw(): await get_tree().process_frame
	for i in 2: RenderingServer.force_draw(false) # a covered window is never drawn by itself, waiting for frame_post_draw would hang
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n]); print("SNAP ", n)
var _beat := 0; var _long := 0.0; var _n := 0; var _last := 0
func _process(_dt: float) -> void: ## --beat: one line per second with frames and the longest one, to find stalls
	if not args.has("beat"): return
	var now := Time.get_ticks_msec(); _n += 1; _long = maxf(_long, now - _last); _last = now
	if now - _beat >= 1000: print("BEAT %.1f frames %d longest %d ms draw %s focus %s" % [now / 1000.0, _n, int(_long), DisplayServer.window_can_draw(), DisplayServer.window_is_focused()]); _beat = now; _n = 0; _long = 0.0
func frames(n: int) -> void:
	for i in n: await get_tree().process_frame
func run(which: String) -> void:
	Quality.auto = false; await get_tree().process_frame
	match which:
		"clouds":
			var s: PackedStringArray = args.get("size", "4096x1024").split("x"); var vp := SubViewport.new(); vp.size = Vector2i(int(s[0]), int(s[1])); vp.transparent_bg = true; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(vp)
			var r := ColorRect.new(); r.size = vp.size; r.material = Mats.make("cloud_bake", {sun_dir = World.SUN.normalized()}); vp.add_child(r); await frames(3); vp.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://assets/textures/clouds.png")); print("clouds saved")
		"views":
			for c in get_tree().current_scene.get_children(): c.queue_free()
			var w := World.new(); get_tree().root.add_child(w); var cam := Camera3D.new(); cam.fov = 60.0; cam.far = 3000.0; w.add_child(cam); cam.make_current(); await frames(30)
			var V := {spawn = [Vector3(1.5, 4.2, 11.0), Vector3(-1.5, 2.2, 30)], stall = [Vector3(-4.6, 3.3, 18.2), Vector3(-10, 2.9, 25.5)], dock = [Vector3(9, 3.0, 48), Vector3(-3, 1.6, 32)], isle = [Vector3(46, 26, 78), Vector3(0, 0, 4)], sea = [Vector3(-3, 2.2, 52), Vector3(30, 1.0, 110)], hill = [Vector3(4, 5, -6), Vector3(19, 10, -17)], shore = [Vector3(16, 2.6, 41), Vector3(2, 0.2, 38)], west = [Vector3(-52, 24, 26), Vector3(-6, 2, -2)], east = [Vector3(-2, 13, 34), Vector3(16, 2, 4)]}
			Game.s.aqua = true; Game.s.home = 7; Game.s.house = 7; for sp: String in ["bream", "sail", "eyeel", "lantern"]: Game.s.tank.append(Game.add_fish(sp, 1.1, 50.0))
			Game.changed.emit(); await frames(120)
			for k: String in args.get("v", ",".join(V.keys())).split(","): cam.look_at_from_position(V[k][0], V[k][1]); await frames(25); await snap("v_" + k)
		"night": await _night()
		"trial": await _trial_play()
		"home": await _home_play()
		"nfish": await _nfish()
		"nperf": await _nperf()
		"pages": await _pages()
		"thumbs": await _thumbs()
		"title": await _title()
		"version": await _version()
		"flow": await _flow()
		"people": await _people()
		"icon": await _icon()
		"perf": await _perf()
		"extra": await _extra()
		"gallery": await _gallery()
		"dive": await _dive_views()
		"dperf": await _dive_perf()
		"floor": await _floor()
		"dplay": await _dive_play()
		"rules": await _rules()
		"touch": await _touch_loss()
		"boats": await _boats()
		"dread": await _dread()
		"tide": await _tide()
		"boss": await _boss()
		"faint": await _faint()
		"junk": await _junk()
		"house": await _house()
		"l3dive": await _l3_dive()
		"mut": await _mut()
		"tperf": await _tide_perf()
		"hall": await _hall()
		"walk": await _walk()
		"star": await _star_trial()
		"pages2": await _pages2()
		"aperf": await _aqua_perf()
		"dead": await _dead()
		"l4dive": await _l4_dive()
		"toll": await _toll()
		"pals": await _pals()
		"mfriend": await _mfriend()
		"perf160": await _perf160()
		"l5dive": await _l5_dive()
		"sushi": await _sushi_play()
		"trader": await _trader()
		"home2": await _home_choice()
		"aqua": await _aqua_play()
		"reborn": await _reborn_play()
		"net": await _net()
		"live": await _live()
	get_tree().quit()

func _night() -> void: ## the island and the sea around the clock; --h=5.6,12,18.2,19,23 --v=name
	for c in get_tree().current_scene.get_children(): c.queue_free()
	var w := World.new(); get_tree().root.add_child(w); var cam := Camera3D.new(); cam.fov = 60.0; cam.far = 3000.0; w.add_child(cam); cam.make_current(); var b := Boat.new(); w.add_child(b); b.setup(2, w); b.position = Vector3(-14, 0, 78); b.yaw = 2.6; await frames(20)
	var V := {sea = [Vector3(-3, 3.0, 50), Vector3(-6, 2.6, 110)], isle = [Vector3(46, 26, 78), Vector3(0, 0, 4)], stall = [Vector3(-4.6, 3.3, 18.2), Vector3(-10, 2.9, 25.5)], altar = [Vector3(9.6, 16.2, -24.6), Vector3(9.6, 14.2, -14)], altar2 = [Vector3(3.0, 17.5, -6.5), Vector3(11, 12.6, -18)], steps = [Vector3(19.5, 12.4, -24.5), Vector3(11.5, 11.6, -19.5)], boat = [Vector3(-7, 3.2, 70), Vector3(-15, 1.6, 80)], spawn = [Vector3(0.6, 3.9, 9.8), Vector3(0.6, 3.0, 18)]}
	for hs: String in args.get("h", "5.8,12,18.1,19,23").split(","):
		Game.s.clock = float(hs); for k: String in args.get("v", ",".join(V.keys())).split(","): cam.look_at_from_position(V[k][0], V[k][1]); await frames(40); await snap("n_%s_%s" % [k, hs])
func _thumbs() -> void: ## bake grid icons with alpha for gear and rings
	var vp := SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var env := Environment.new(); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.75, 0.86, 0.95); env.ambient_light_energy = 0.75; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var k := DirectionalLight3D.new(); k.light_energy = 2.0; k.light_color = Color(1, 0.96, 0.88); k.rotation = Vector3(-0.8, 0.6, 0); vp.add_child(k); var cam := Camera3D.new(); cam.fov = 30.0; cam.position.z = 3.0; vp.add_child(cam)
	var names: Array = ["mask"]; for q: Array in [["rod", 10], ["boat", 13], ["sub", 13], ["spear", 8], ["fruit", 15], ["house", 7], ["chest", 5]]: for i in range(1, q[1] + 1): names.append("%s%d" % [q[0], i])
	for q: String in Db.JUNK: names.append("junk_" + q)
	for q: String in Db.MATS: names.append("mat_" + q)
	for g: Dictionary in Db.GOODS: names.append("g_" + g.id)
	for i in 6: names.append("sushi%d" % i)
	names += ["aqua", "reborn", "chef"]; if args.has("n"): names = Array(String(args.n).split(","))
	if args.has("only"): names = names.filter(func(n: String) -> bool: return Array(String(args.only).split(",")).any(func(o: String) -> bool: return n.begins_with(o)))
	for n: String in names:
		var r := Node3D.new(); vp.add_child(r); var m := Mats.model(n); r.add_child(m); var bb := AABB(); var first := true
		for mi in Mats.find_meshes(m):
			var x := Transform3D.IDENTITY; var p: Node = mi
			while p != m: x = p.transform * x; p = p.get_parent()
			bb = x * mi.mesh.get_aabb() if first else bb.merge(x * mi.mesh.get_aabb()); first = false
		m.position = -bb.get_center(); var L := maxf(bb.size.x, maxf(bb.size.y, bb.size.z)); r.scale = Vector3.ONE * 1.5 / L
		if n.begins_with("rod"): r.scale *= 1.32; r.basis = Basis(Vector3.BACK, 0.78) * Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(r.scale)
		elif n.begins_with("spear"): r.scale *= 1.28; r.basis = Basis(Vector3.BACK, 0.62) * Basis(Vector3.UP, -PI * 0.5) * Basis.from_scale(r.scale)
		elif n.begins_with("sub"): r.scale *= 1.12; r.basis = Basis(Vector3.RIGHT, 0.28) * Basis(Vector3.UP, PI + 0.85) * Basis.from_scale(r.scale)
		elif n.begins_with("fruit"): r.scale *= 0.96; r.basis = Basis(Vector3.RIGHT, 0.30) * Basis(Vector3.UP, (PI if n == "fruit13" else 0.35)) * Basis.from_scale(r.scale)
		elif n.begins_with("boat"): r.scale *= 1.05; r.basis = Basis(Vector3.RIGHT, 0.42) * Basis(Vector3.UP, 0.95) * Basis.from_scale(r.scale)
		elif n.begins_with("house") or n in ["guild", "aqua"] or n.begins_with("sushi"): r.scale *= 1.12 if n < "house6" and n.begins_with("house") else 0.92; r.basis = Basis(Vector3.RIGHT, 0.24) * Basis(Vector3.UP, PI + 0.6) * Basis.from_scale(r.scale)
		elif n.begins_with("chest") or n.begins_with("junk") or n.begins_with("mat_"): r.scale *= 0.98; r.basis = Basis(Vector3.RIGHT, 0.48) * Basis(Vector3.UP, (PI + 0.45) if n.begins_with("chest") or n == "junk_eye" else 0.5) * Basis.from_scale(r.scale)
		elif n.begins_with("g_"): r.scale *= 1.02 if n != "g_belt" else 1.1; r.basis = Basis(Vector3.RIGHT, 0.22) * Basis(Vector3.UP, PI + 0.38) * Basis.from_scale(r.scale)
		else: r.scale *= 0.8; r.basis = Basis(Vector3.RIGHT, 0.2) * Basis(Vector3.UP, PI + 0.45) * Basis.from_scale(r.scale)
		await frames(4); await RenderingServer.frame_post_draw; var im := vp.get_texture().get_image(); im.resize(256, 256, Image.INTERPOLATE_LANCZOS); im.save_png(ProjectSettings.globalize_path("res://assets/ui/th_%s.png" % n)); r.queue_free(); print("SNAP ", n)
	if args.has("n") or args.has("only") and args.only != "ring": return
	k.visible = false; env.ambient_light_energy = 0.0
	for g in range(1, 16):
		var r := RingFx.create(g, 0.47, false); r.rotation.x = PI * 0.5; vp.add_child(r); await frames(50 if g == 14 else 6); await RenderingServer.frame_post_draw; var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8)
		for y in 512:
			for x in 512: var c := im.get_pixel(x, y); var a := clampf(maxf(c.a, maxf(c.r, maxf(c.g, c.b))), 0, 1); im.set_pixel(x, y, Color(c.r / maxf(a, 0.003), c.g / maxf(a, 0.003), c.b / maxf(a, 0.003), a))
		im.resize(256, 256, Image.INTERPOLATE_LANCZOS); im.save_png(ProjectSettings.globalize_path("res://assets/ui/ring_%02d.png" % g)); r.queue_free(); print("SNAP ring", g)
func main() -> Node: return get_tree().current_scene
func wait(t: float) -> void: await get_tree().create_timer(t).timeout
func _title() -> void:
	main().show_title(); await wait(2.6); await snap("t_title"); main()._title_pick("save"); await wait(0.6); await snap("t_saves"); main().book.close(); await wait(0.4); main()._title_pick("codex"); await wait(0.8); await snap("t_codex"); main().book.pick(12); await wait(0.6); await snap("t_codex12"); main().book.go(1); await wait(0.6); await snap("t_codexf")

func touch(i: int, p: Vector2, down: bool) -> void: ## p in canvas units
	var e := InputEventScreenTouch.new(); e.index = i; e.pressed = down; e.position = get_viewport().get_screen_transform() * p; Input.parse_input_event(e)
func drag(i: int, a: Vector2, b: Vector2) -> void:
	var e := InputEventScreenDrag.new(); e.index = i; var x := get_viewport().get_screen_transform(); e.position = x * b; e.relative = x.basis_xform(b - a); Input.parse_input_event(e)
func tap(p: Vector2, i := 0) -> void: touch(i, p, true); await frames(3); touch(i, p, false); await frames(2)
func check(n: String, ok: bool) -> void: print("TEST ", "PASS " if ok else "FAIL ", n)
func _flow() -> void:
	var m: Variant = main(); for i in 3: Game.erase(i + 1)
	Game.codex = Game.BLANK.duplicate(true); await m.enter(1); var h: Hud = m.hud; var p: Player = m.player; await wait(1.4); await snap("f_spawn")
	await tap(h.b_run.center()); check("run button toggles on", p.run); await tap(h.b_run.center()); check("run button toggles off", not p.run); var y0 := p.position.y; await tap(h.b_jump.center()); await wait(0.22); check("jump button", p.position.y > y0 + 0.3); await wait(0.7)
	await tap(h.b_pause.center()); await wait(0.7); check("pause button", m.book is Books.Pause and get_tree().paused); m.back(); await wait(0.6); check("resumed", not get_tree().paused)
	var z0 := p.position.z; touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(1.5); await snap("f_walk"); touch(0, Vector2(250, 800), false); check("walk with stick", p.position.z - z0 > 2.5)
	p.position = World.STALL + Vector3(3.0, 0.4, -2.6); p.yaw = 0.0; await wait(0.5); p.yaw = 2.6; await wait(0.8); await snap("f_stall"); check("shop offered", h.ctx.get("id", "") == "shop")
	await tap(h.pill.position + h.pill.size * 0.5); await wait(0.9); check("shop open", m.book != null); await snap("f_shop"); Game.buy("rod", 0); await wait(0.5); m.book.go(1); await wait(0.7); await snap("f_shop2"); Game.buy("boat", 0); check("50 yuan spent to 0", Game.s.money == 0); await wait(0.3); m.book.close(); await wait(0.6)
	p.position = Vector3(0.5, 1.3, 44.0); await wait(0.6); check("board offered", h.ctx.get("id", "") == "board"); await tap(h.pill.position + h.pill.size * 0.5); await wait(1.0); check("aboard", p.aboard); await snap("f_board")
	touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 810)); await wait(3.5); await snap("f_sail"); touch(0, Vector2(250, 810), false); check("boat moves", p.boat.position.z > 50.0)
	p.boat.position = Vector3(-60, 0, 170); p.boat.yaw = 2.4; p.yaw = 2.4; await wait(1.5); await snap("f_sea")
	for k in 2:
		await tap(h.b_fish.center()); await wait(0.45); if k == 0: await snap("f_cast")
		await wait(1.0); if k == 0: await snap("f_wait")
		while p.fishing.state == "wait": await frames(1)
		await wait(0.35); if k == 0: await snap("f_bite")
		check("red bite alert", h.bite); if k == 1: p.fishing.sp = "bream"; p.fishing.cm = 46.5
		await tap(h.b_fish.center()); check("fight starts", p.fishing.state == "fight"); var n := 0; var t0 := Time.get_ticks_msec(); var shot := false
		while p.fishing.state == "fight" and n < 400:
			await tap(Vector2(1000 + (n % 2) * 90, 600), n % 2); n += 1; await wait(0.09)
			if not shot and p.fishing.me > 0.55: shot = true; await snap("f_fight%d" % k)
		print("TEST fight ", p.fishing.sp, " taps ", n, " sec ", (Time.get_ticks_msec() - t0) / 1000.0, " -> ", p.fishing.state)
		if m.catching == null: await wait(1.6)
		if m.catching: await wait(1.0); await snap("f_catch%d" % k); m.catching._b2(); await wait(0.8); await snap("f_peel%d" % k); await wait(1.4); await snap("f_peeled%d" % k); m.catching._b1(); await wait(0.9)
	check("ring equipped", Game.s.equip.size() >= 1); print("TEST stats ", Books.stat_line(), " fish ", Game.s.fish.size(), " step ", Game.step_text())
	await tap(h.b_bag.center()); await wait(0.8); check("bag button", m.book is Books.Bag); await snap("f_bag"); m.book.go(1); await wait(0.7); await snap("f_bagring"); m.book.close(); await wait(0.5)
	p.act("leave"); await wait(0.4); check("ashore", not p.aboard); p.position = World.CAMP + Vector3(-1.6, 0.3, -1.6); await wait(0.6); check("cook offered", h.ctx.get("id", "") == "cook"); p.yaw = 3.9; await wait(0.8); await snap("f_camp"); m._want("cook"); await wait(0.8); await snap("f_cook")
	if m.book and not Game.s.fish.is_empty(): m.book._eat(Game.s.fish[0]); await wait(0.6); check("food buff", not Game.s.buff.is_empty())
	Game.toast.emit("測試", "good"); await m._pause(); await wait(0.8); await snap("f_pause"); m._pause_act("save"); await wait(0.4); m.book.close(); await wait(0.5); var before := JSON.stringify([Game.s.money, Game.s.rings.size(), Game.s.equip, Game.s.fish.size()]); m._want("pause"); await wait(0.5); m._pause_act("title"); await wait(3.0); check("back on title", m.title != null); m._title_pick("save"); await wait(0.7); await snap("f_saves"); m.book.chosen.emit(1); await wait(4.0); check("save restores", before == JSON.stringify([Game.s.money, Game.s.rings.size(), Game.s.equip, Game.s.fish.size()]))
	p = m.player; p.position = World.STALL + Vector3(3.0, 0.4, -2.6); await wait(0.5); m._want("shop"); await wait(0.5); m.book.go(3 if not Game.s.fish.is_empty() else 4); await wait(0.7); await snap("f_sell"); var mo: int = Game.s.money; if not Game.s.fish.is_empty(): Game.sell_fish(Game.s.fish[0]); check("selling pays", Game.s.money > mo)

func _people() -> void: ## close-ups of characters and boats in the real light
	main().fade.visible = false
	var w := World.new(); get_tree().root.add_child(w); var cam := Camera3D.new(); cam.fov = 40.0; cam.far = 3000.0; w.add_child(cam); cam.make_current(); var r := Rig.new(); r.setup("player"); w.add_child(r); r.position = Vector3(0, Sea.ground(0, 20) + 0.02, 20); r.rotation.y = 2.6; var bs: Array = []
	for k in 3: var b := Boat.new(); w.add_child(b); b.setup(k, w); b.position = Vector3(20 + k * 9.0, 0, 62); b.yaw = 0.7; bs.append(b)
	await frames(30); var h := r.position
	for q: Array in [["player", h + Vector3(0.9, 1.35, -2.3).rotated(Vector3.UP, 2.6 - PI), h + Vector3(0, 0.85, 0)], ["merchant", World.STALL + Vector3(1.6, 1.75, -2.9), World.STALL + Vector3(0, 1.45, 0)], ["b0", Vector3(24.0, 2.4, 57.5), Vector3(20, 0.2, 62)], ["b1", Vector3(34.5, 2.9, 56), Vector3(29, 0.3, 62)], ["b2", Vector3(46.0, 4.0, 54), Vector3(38, 0.7, 62)], ["b0t", Vector3(18.6, 4.2, 64), Vector3(20, 0.0, 62)]]:
		cam.look_at_from_position(q[1], q[2]); for k in 3: bs[k].set_process(q[0].begins_with("b%d" % k))
		await frames(20); await snap("p_" + q[0])

func _icon() -> void: ## app icon: mackerel inside a 魚環 over the abyss gradient
	var L := CanvasLayer.new(); L.layer = 50; add_child(L); var sc := Showcase.new(); L.add_child(sc); sc.size = Vector2(700, 700); sc.set_process(false); await frames(3); sc.vp.size = Vector2i(1024, 1024)
	sc.snow.visible = false; sc.fish("mackerel", 1); sc.bg.set_shader_parameter("rays", 0.13); sc.bg.set_shader_parameter("top", Color(0.03, 0.27, 0.40)); sc.bg.set_shader_parameter("src", Vector2(0.5, 1.2)); sc.pivot.rotation = Vector3(0.10, -0.32, 0.20); sc.ring.rotation = Vector3(0.42, 0, 0.0); sc.ring.setp("fade", 0.9); sc.cam.position = Vector3(0, 0.10, 3.25); sc.cam.look_at(Vector3(0, 0, 0)); sc.item.scale = Vector3.ONE * 1.25; await frames(12); await RenderingServer.frame_post_draw; var full := sc.vp.get_texture().get_image(); full.convert(Image.FORMAT_RGBA8)
	var d := ProjectSettings.globalize_path("res://assets/ui/")
	var ic := full.duplicate() as Image; ic = ic.get_region(Rect2i(92, 92, 840, 840)); ic.resize(512, 512, Image.INTERPOLATE_LANCZOS); ic.save_png(d + "icon.png"); var i2 := ic.duplicate() as Image; i2.resize(192, 192, Image.INTERPOLATE_LANCZOS); i2.save_png(d + "icon_192.png"); sc.cam.position.z = 4.5; await frames(4); await RenderingServer.frame_post_draw; var fg := sc.vp.get_texture().get_image(); fg.convert(Image.FORMAT_RGBA8); fg.resize(432, 432, Image.INTERPOLATE_LANCZOS); fg.save_png(d + "icon_fg.png"); sc.item.visible = false; sc.ring.visible = false; await frames(4); await RenderingServer.frame_post_draw; var bgi := sc.vp.get_texture().get_image(); bgi.convert(Image.FORMAT_RGBA8); bgi.resize(432, 432, Image.INTERPOLATE_LANCZOS); bgi.save_png(d + "icon_bg.png"); print("SNAP icon")

func _ms(label: String, n := 45) -> void: ## average GPU / CPU cost of the current view, vsync off
	var v := get_tree().root.get_viewport_rid(); await frames(14); var g := 0.0; var c := 0.0; var pr := 0.0; var t0 := Time.get_ticks_usec()
	for i in n: await get_tree().process_frame; g += RenderingServer.viewport_get_measured_render_time_gpu(v); c += RenderingServer.viewport_get_measured_render_time_cpu(v); pr += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	print("PERF %-22s gpu %5.2f  rcpu %5.2f  script %5.2f  frame %5.2f  draws %d tris %dk" % [label, g / n, c / n, pr / n, (Time.get_ticks_usec() - t0) / 1000.0 / n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
func _perf() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var root := get_tree().root; RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var m: Variant = main(); var ts := Time.get_ticks_msec(); await m.enter(3); print("PERF enter ms ", Time.get_ticks_msec() - ts); var w: World = m.world; var p: Player = m.player; print("PERF root ", root.size)
	for spot: String in ["spawn", "shore"]:
		if spot == "shore": p.position = Vector3(0.5, 1.3, 40.0); p.yaw = 0.0; await wait(0.5)
		for t in [0, 1, 2]: Quality.set_tier(t); root.scaling_3d_scale = sqrt(Quality.TARGET_PX[t] / float(root.size.x * root.size.y)); await _ms("%s tier%d" % [spot, t])
		var t := int(args.get("tier", "1")); Quality.set_tier(t); root.scaling_3d_scale = sqrt(Quality.TARGET_PX[t] / float(root.size.x * root.size.y)); await _ms(spot + " base")
		m.hud.visible = false; await _ms("no hud"); m.hud.visible = true
		w.ocean.visible = false; await _ms("no ocean"); w.ocean.visible = true
		w.grass_root.visible = false; await _ms("no grass"); w.grass_root.visible = true
		w.sun.shadow_enabled = false; await _ms("no shadow"); w.sun.shadow_enabled = true
		w.env.glow_enabled = false; await _ms("no glow"); w.env.glow_enabled = t > 0
		w.env.adjustment_enabled = false; await _ms("no adjust"); w.env.adjustment_enabled = true
		var ms := root.msaa_3d; root.msaa_3d = Viewport.MSAA_DISABLED; await _ms("no msaa"); root.msaa_3d = ms
		w.env.background_mode = Environment.BG_COLOR; await _ms("no sky"); w.env.background_mode = Environment.BG_SKY

func _nperf() -> void: ## frame cost by day, by night and in the middle of 渡劫, at the tablet's middle tier
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var root := get_tree().root; RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true); var m: Variant = main(); await m.enter(3); var p: Player = m.player
	Quality.set_tier(1); root.scaling_3d_scale = sqrt(Quality.TARGET_PX[1] / float(root.size.x * root.size.y))
	for h: float in [12.0, 18.1, 23.0]:
		Game.s.clock = h; p.position = Vector3(0.5, 1.3, 40.0); p.yaw = 0.0; await wait(1.0); await _ms("shore %.0f" % h); p.position = Vector3(0.6, 3.0, 10.0); p.yaw = PI; await wait(0.6); await _ms("spawn %.0f" % h); p.position = World.ALTAR + Vector3(0, 0.6, 0); await wait(0.6); await _ms("altar %.0f" % h)
	Game.s.lv = 11; Game.s.rings = [_mk(3, 901)]; Game.s.fruits[4] = 1; m._trial(901, 4); await wait(1.0); var tr: Trial = m.trial; var worst := {}; var last := Time.get_ticks_usec()
	while is_instance_valid(tr) and (tr.state in ["eat", "storm"] or tr.t < 3.0):
		await get_tree().process_frame; var now := Time.get_ticks_usec(); worst[tr.state] = maxf(worst.get(tr.state, 0.0), (now - last) / 1000.0); last = now
		if tr.state == "storm": for b in tr.list: if b.j == "" and b.at - tr._T < 0.05: tr.tap()
	print("PERF worst frame ms in trial ", worst)

func _until(p: Player, st: String, lim := 9.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while p.fishing.state != st and Time.get_ticks_msec() - t0 < lim * 1000.0: await frames(1)
	return p.fishing.state == st
func _extra() -> void: ## edge cases the main flow does not reach
	var m: Variant = main(); for i in 3: Game.erase(i + 1)
	await m.enter(2); var h: Hud = m.hud; var p: Player = m.player; await wait(0.6); var cheap := 1e9
	for g: Dictionary in Db.GEAR: cheap = minf(cheap, g.price)
	check("start money cannot be wasted on gear", cheap > 50); check("cannot overspend", not Game.buy("rod", 3) and Game.s.money == 50)
	Game.s.money = 9000; for i in 4: Game.buy("rod", i)
	for i in 3: Game.buy("boat", i)
	for i in Db.GEAR.size(): Game.buy("gear", i)
	p.refresh(); await wait(0.3)
	for k in 3:
		Game.s.boat = k; Game.s.rod = k + 1; if p.aboard: p.act("leave"); await wait(0.3)
		p.refresh(); p.position = Vector3(0.5, 1.3, 44.0); await wait(0.5); p.act("board"); await wait(0.4); check("aboard boat %d" % k, p.aboard and p.boat.kind == k)
		touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(270, 810)); await wait(1.6); await snap("e_sail%d" % k); touch(0, Vector2(270, 810), false)
		p.boat.position = Vector3(-60 + k * 50, 0, 190 + k * 60); p.boat.yaw = 2.4; p.yaw = 2.4; await wait(1.0); await tap(h.b_fish.center()); check("bite %d" % k, await _until(p, "bite"))
		if k == 0: check("missed bite resets", await _until(p, "idle", 4.0)); check("no fish from a miss", Game.s.fish.is_empty()); continue
		p.fishing.sp = ["", "bream", "flounder"][k]; p.fishing.cm = 40.0; await tap(h.b_fish.center()); await wait(0.5); await snap("e_fight%d" % k)
		if k == 1: p.fishing.me = 0.12; check("losing lets the fish go", await _until(p, "idle", 8.0) and Game.s.fish.is_empty()); await wait(0.3); await snap("e_lost"); continue
		var n := 0
		while p.fishing.state == "fight" and n < 300: await tap(Vector2(1000, 600)); n += 1; await wait(0.10)
		print("TEST fight flounder taps ", n); await wait(2.4); check("catch view", m.catching != null); await snap("e_catch"); m.back(); await wait(0.8); check("back closes catch view", m.catching == null); check("kept with ring", Game.s.fish.size() == 1 and Game.s.fish[0].ring)
	await tap(h.b_fish.center()); await wait(1.2); await tap(h.b_fish.center()); await wait(0.4); check("reel in early", p.fishing.state == "idle")
	p.boat.position = Vector3(0, 0, 425); p.boat.yaw = PI; p.yaw = PI; touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(2.4); await snap("e_layer2"); check("crossing into layer 2", m.world.layer == 1); p.boat.position = Vector3(0, 0, 1100); await wait(1.2); check("far boats slow down", p.boat.pace < 0.9 and p.boat.pace >= 0.22); await wait(3.0); await snap("e_far"); p.boat.position = Vector3(0, 0, Sea.EDGE - 4.0); p.boat.vel = p.boat.fwd() * 12.0; await wait(1.2); touch(0, Vector2(250, 800), false); check("chart edge holds", Vector2(p.boat.position.x, p.boat.position.z).length() < Sea.EDGE + 2.0); p.boat.position = Vector3(0, 0, 300); await wait(0.3)
	for s: String in Db.FISH_ORDER: Game.peel(Game.add_fish(s, 1.2, Db.FISH[s].len[1]))
	Game.peel(Game.add_fish("bream", 1.6, 70.0)); Game.s.lv = 100; for r: Dictionary in Game.s.rings: Game.toggle_equip(r.id)
	check("equip cap", Game.s.equip.size() == Db.EQUIP_MAX); await tap(h.b_bag.center()); await wait(0.8); check("bag button opens bag", m.book is Books.Bag); m.back(); await wait(0.6); await tap(h.b_pause.center()); await wait(0.8); check("pause button opens pause", m.book is Books.Pause); m.back(); await wait(0.6); m.back(); await wait(0.9); check("back opens pause", m.book != null and get_tree().paused); m.back(); await wait(0.6); check("back resumes", m.book == null and not get_tree().paused)
	m._want("bag"); await wait(0.7); m.book.go(1); await wait(0.6); await snap("e_rings"); m.book._merge_all(); await wait(1.6); await snap("e_merged"); m.book._best(); await wait(0.5); await snap("e_best"); m.book.go(2); await wait(0.6); await snap("e_gear"); m.back(); await wait(0.6); m._want("shop"); await wait(0.6); m.book.go(1); await wait(0.6); await snap("e_shopboat"); m.book.go(2); await wait(0.5); await snap("e_shopdive"); m.book.go(3); await wait(0.6); await snap("e_shopsub"); m.back(); await wait(0.6)
	m._want("pause"); await wait(0.5); m._pause_act("title"); await wait(2.4); m._title_pick("codex"); await wait(0.8); await snap("e_codex"); m.book.go(1); await wait(0.6); await snap("e_codex_fish"); m.book.go(5); await wait(0.6); await snap("e_codex_sub"); m.back(); await wait(0.5)
	m._title_pick("save"); await wait(0.6); Game.erase(2); check("erase removes the slot", Game.slot_info(2).is_empty()); m.back(); await wait(0.5); check("title after erase", m.title != null and m.book == null)

func _gallery() -> void: ## contact sheet of models: --set=fish|boat|sub|misc
	main().fade.visible = false; var L := CanvasLayer.new(); L.layer = 50; add_child(L); var bg := ColorRect.new(); bg.color = Color(0.02, 0.05, 0.07); Ui.full(bg); L.add_child(bg); var gr := GridContainer.new(); gr.columns = int(args.get("cols", "4")); Ui.full(gr); L.add_child(gr); var v := get_viewport().get_visible_rect().size; var set: String = args.get("set", "fish"); var names: Array = []
	match set:
		"fish": names = Db.FISH_ORDER.slice(int(args.get("from", "5")))
		"house": for i in 8: names.append("house%d" % i)
		"new": names = ["guild", "reborn", "aqua", "house6", "house7", "junk_eye", "chest4", "boat11", "boat12", "boat13", "sub11", "sub12", "sub13", "rod5", "rod6", "rod7", "rod8", "rod9", "rod10", "spear4", "spear5", "spear6", "spear7", "spear8"]
		"g160": names = ["junk_cochlea", "junk_ossicle", "g_jar", "g_charm", "g_tonic", "g_belt", "g_safe", "coffin", "chest5", "sushi_plate", "seashop", "belfry", "seller", "chef", "guest1", "guest2", "guest3", "tolls"]
		"sushi": for i in 6: names.append("sushi%d" % i)
		"junk": names = ["junk_tire", "junk_boot", "junk_can", "junk_drift", "junk_net", "junk_bottle", "mat_wood", "mat_iron", "mat_cloth", "mat_glass", "chest1", "chest2", "chest3", "lure"]
		"boat": for i in range(1, 11): names.append("boat%d" % i)
		"sub": for i in range(1, 11): names.append("sub%d" % i)
		"misc": names = ["spear1", "spear2", "spear3", "bolt"]
		"fruit": for i in range(1, 16): names.append("fruit%d" % i)
		"ring": for i in String(args.get("g", "2,6,3,11")).split(","): names.append(i)
	if args.has("n"): names = Array(String(args.n).split(","))
	var rows := ceili(names.size() / float(gr.columns))
	for n: String in names:
		var s := Showcase.new(); s.custom_minimum_size = Vector2(v.x / gr.columns - 6, v.y / rows - 6); gr.add_child(s); if set == "fish": s.fish(n, 0, false, false, int(args.get("mut", "0")))
		elif set == "ring": var gs := n.split("s"); s.rings(int(gs[0]), int(gs[1]) if gs.size() > 1 else 0)
		else: s.model(n)
		s.idle = 0.0; s.hold = true
	await frames(40); await snap("g_" + set)

func _rich(slot: int) -> void: ## a player who owns everything, for tests
	for i in 3: Game.erase(i + 1)
	Game.codex = Game.BLANK.duplicate(true); await main().enter(slot); await wait(0.5); Game.s.money = 99999999
	for k: String in ["rod", "boat", "gear", "spear", "sub"]: for i in Db.table(k).size(): Game.buy(k, i)
	Game.s.money = 9999
	for q: Array in [["bream", 1.4], ["mackerel", 1.3], ["crab", 1.2], ["eel", 1.2], ["diver", 1.3]]: Game.peel(Game.add_fish(q[0], q[1], 50.0))
	var lv0: int = Game.s.lv; Game.s.lv = 45; Game.equip_best(); Game.s.lv = lv0; main().player.refresh(); await wait(0.3)
func _at(x: float, z: float, k := 9) -> void: ## teleport aboard to a spot at sea
	var p: Player = main().player; Game.s.boat = k; p.refresh(); if not p.aboard: p.position = Vector3(0.5, 1.3, 44.0); await wait(0.2); p.act("board")
	p.boat.position = Vector3(x, 0, z); p.boat.vel = Vector3.ZERO; p.boat.yaw = 2.4; p.yaw = 2.4; await wait(0.4)
func _down(k: int, d: float, yaw := 2.4) -> Dive: ## begin a dive and jump to a depth
	var m: Variant = main(); Game.s.sub = maxi(k, 0); m._dive(k); await wait(1.1); var dv: Dive = m.player.dive; if dv: for o in dv.fishes: o.n.queue_free()
	if dv: dv.fishes.clear(); dv.pos.y = maxf(-d, Sea.floor_y(dv.pos.x, dv.pos.z) + 2.0); m.player.yaw = yaw; dv._snap = true; for i in 40: dv._spawn(true)
	return dv
func _dive_views() -> void: ## look of the water at several depths; --v=name,name
	await _rich(1); var p: Player = main().player; var V := {d5 = [60, 75, 3, -1, 4.0, -0.15], d15 = [70, 95, 2, -1, 14.0, -0.2], up = [70, 95, 2, -1, 9.0, 0.7], d60 = [0, 190, 4, -1, 58.0, -0.15], d150 = [0, 320, 5, -1, 150.0, -0.2], s260 = [0, 560, 5, 1, 262.0, -0.12], s500 = [0, 850, 6, 3, 520.0, -0.1], s800 = [0, 1200, 8, 5, 805.0, -0.12], s1000 = [0, 1480, 9, 9, 985.0, -0.15]}
	for n: String in args.get("v", ",".join(V.keys())).split(","):
		var q: Array = V[n]; await _at(q[0], q[1], q[2]); var dv := await _down(q[3], q[4]); if dv == null: print("TEST FAIL dive ", n); continue
		p.pitch = q[5]; await wait(2.6); await snap("dv_" + n); print("TEST INFO ", n, " depth ", snappedf(dv.depth(), 0.1), " floor ", snappedf(Sea.floor_y(dv.pos.x, dv.pos.z), 0.1), " fish ", dv.fishes.map(func(o: Dictionary) -> String: return o.sp)); dv.surface(); await wait(1.4); check("surfaced " + n, p.dive == null)

func _aim_at(dv: Dive, o: Dictionary) -> void: ## turn the camera onto a creature
	var p: Player = main().player
	for i in 50:
		var v: Vector3 = o.pos - p.cam.global_position; p.yaw = atan2(-v.x, -v.z); p.pitch = clampf(asin(v.normalized().y), -1.3, 1.1); await frames(1); if not dv.aim.is_empty() and i > 12: return
func _dive_play() -> void: ## harpoon, fight, catch, pressure and surfacing through the real buttons
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.equip.clear(); Game.s.spear = 0; await _at(70, 95, 2); var kinds: int = Game.s.fish.size()
	check("dive button offered", h.b_dive.visible and h.b_sub.visible); await tap(h.b_dive.center()); await wait(1.2); var dv := p.dive; check("diving", dv != null and dv.sub < 0); check("rod buttons renamed", h.b_fish.text.text == "叉" and h.b_jump.text.text == "浮")
	var y0 := dv.pos.y; touch(0, h.b_run.center(), true); await wait(1.3); touch(0, h.b_run.center(), false); check("潛 goes down", dv.pos.y < y0 - 3.0); await wait(0.6); y0 = dv.pos.y; touch(0, h.b_jump.center(), true); await wait(0.9); touch(0, h.b_jump.center(), false); check("浮 goes up", dv.pos.y > y0 + 1.5); var x0 := dv.pos; touch(1, Vector2(250, 950), true); await frames(2); drag(1, Vector2(250, 950), Vector2(250, 800)); await wait(1.2); touch(1, Vector2(250, 800), false); check("stick swims", dv.pos.distance_to(x0) > 2.0)
	while dv.pos.y > -8.0: dv.pos.y -= 0.4; await frames(1)
	for o in dv.fishes: o.n.queue_free()
	dv.fishes.clear(); await frames(2); for i in 60: dv._spawn(true)
	var tgt := {}
	for t in 400:
		for o in dv.fishes: if o.sp == "mackerel" and o.pos.distance_to(dv.pos) < 25.0: tgt = o
		if not tgt.is_empty(): break
		if dv.fishes.size() > 10: dv.fishes.pop_back().n.queue_free()
		dv._spawn(true); await frames(1)
	check("found a mackerel", not tgt.is_empty()); tgt.pos = dv.pos + Vector3(-sin(p.yaw), 0.1, -cos(p.yaw)) * 7.0; tgt.dir = Vector3(cos(p.yaw), 0, -sin(p.yaw)); await _aim_at(dv, tgt); check("aim assist locks on", not dv.aim.is_empty()); await snap("dp_aim"); await tap(h.b_fish.center()); check("harpoon flies", dv.state in ["shoot", "fight"]); await wait(0.5); check("hit starts the pull", dv.state == "fight"); var n := 0; var sh := false; var t0 := Time.get_ticks_msec()
	while dv.state == "fight" and n < 400:
		await tap(Vector2(1000 + (n % 2) * 90, 600), n % 2); n += 1; await wait(0.09)
		if not sh and dv.me > 0.55: sh = true; await snap("dp_fight")
	print("TEST fight harpoon ", dv.sp, " taps ", n, " sec ", (Time.get_ticks_msec() - t0) / 1000.0, " state ", dv.state); await wait(1.7); check("catch view", m.catching != null); await snap("dp_catch"); if m.catching: m.catching._leave(); await wait(0.9)
	check("fish kept", Game.s.fish.size() == kinds + 1); check("still diving", p.dive == dv and dv.state == "idle"); dv.pos = Vector3(0, -120, 330); dv._snap = true; await wait(1.5); check("pressure builds", dv.press > 0.05); await snap("dp_press"); var k := 0
	while p.dive and k < 1500: k += 1; await frames(1)
	check("forced back to the boat", p.dive == null); await wait(0.8); check("boat came along", p.aboard and Vector2(p.boat.position.x, p.boat.position.z).distance_to(Vector2(0, 330)) < 12.0); check("fish not lost", Game.s.fish.size() == kinds + 1); await snap("dp_back")
	Game.s.sub = 0; await _at(0, 700, 2); await tap(h.b_sub.center()); await wait(1.2); dv = p.dive; check("submarine starts", dv != null and dv.sub == 0)
	if dv: dv.pos.y = -260.0; await wait(0.8); check("hull holds at 260", dv.press < 0.01); dv.pos.y = -330.0; await wait(1.0); check("hull limit hurts", dv.press > 0.02); await m._pause(); await wait(0.5); check("pause under water", get_tree().paused and m.book != null); m.back(); await wait(0.6); check("resume under water", p.dive != null and not get_tree().paused); await tap(h.pill.position + h.pill.size * 0.5); await wait(1.4); check("surface button", p.dive == null)
	p.act("leave"); await wait(0.3)
	if not p.aboard: # wade in from the beach
		p.position = Vector3(-10, -0.9, 52); await wait(1.0); check("swimming offers 潛", p._swim and h.b_dive.visible and not h.b_sub.visible); print("TEST INFO shore depth ", Sea.depth(p.position.x, p.position.z)); await tap(h.b_dive.center()); await wait(1.2); check("dive from the shore", p.dive != null); await snap("dp_shore"); if p.dive: touch(0, h.b_jump.center(), true); await wait(2.6); touch(0, h.b_jump.center(), false); await wait(1.2); check("rising ends the dive", p.dive == null)
func _rules() -> void: ## merging, levels, equip best, codex and old saves, no rendering involved
	for i in 3: Game.erase(i + 1)
	Game.codex = Game.BLANK.duplicate(true); Game.start(1); check("new game LV 1", Game.s.lv == 1 and Game.s.xp == 0); Game.s.money = 100000
	Game.buy("rod", 0); check("new rod +50", Game.s.xp == 50); Game.buy("boat", 0); check("new boat +50", Game.s.xp == 100); var f := Game.add_fish("mackerel", 1.0, 30.0); check("new fish +50", f.xp == 50 and f.new and Game.s.xp == 150); f = Game.add_fish("mackerel", 1.0, 30.0); check("known fish +25", f.xp == 25 and Game.s.xp == 175)
	var r := Game.peel(f); check("first white ring +50, LV up at 200", r.xp == 50 and Game.s.lv == 2 and Game.s.xp == 25); r = Game.peel(Game.s.fish[0]); check("second white ring +25", r.xp == 25); check("LV 2 needs 400", Db.xp_need(2) == 400); check("grade xp 50/150/250/350", Db.xp_ring(1, 0) == 50 and Db.xp_ring(2, 0) == 150 and Db.xp_ring(3, 0) == 250 and Db.xp_ring(4, 0) == 350); check("star xp +50 each", Db.xp_ring(1, 1) == 100 and Db.xp_ring(1, 2) == 150)
	check("two rings cannot merge", not Game.can_merge(r)); r = Game.peel(Game.add_fish("shrimp", 1.0, 15.0)); check("three can", Game.can_merge(r)); var v := 0
	for x: Dictionary in Game.s.rings: v += Db.ring_price(x)
	var n := Game.merge_rings(r); check("white x3 = white 1 star", n.g == 1 and n.st == 1 and Game.s.rings.size() == 1 and n.xp == 100); check("merging keeps the value", Db.ring_price(n) >= v); check("star in codex", Game.codex.ring.has("1s1"))
	for i in 80 - 2: Game.s.rings.append({id = 5000 + i, sp = "mackerel", g = 1, st = 0, q = 1.0})
	Game.s.uid = 9000; var c := Game.merge_all(); var top: Dictionary = Game.s.rings.reduce(func(a: Dictionary, b: Dictionary) -> Dictionary: return a if a.g * 10 + a.st >= b.g * 10 + b.st else b); check("81 white rings make a yellow", top.g == 2 and top.st == 0 and Game.s.rings.size() == 1); print("TEST INFO merges ", c, " value ", snappedf(Db.ring_value(top), 0.1), " lv ", Game.s.lv)
	var last := {id = 9999, sp = "diver", g = 15, st = 3, q = 1.0}; Game.s.rings = [last, last.duplicate(), last.duplicate()]; for i in 3: Game.s.rings[i].id = 9990 + i
	check("top ring stays", not Game.can_merge(Game.s.rings[0])); Game.s.rings = []; Game.s.equip = []
	for i in 12: Game.s.rings.append({id = 100 + i, sp = "mackerel", g = 1, st = 0, q = 0.9 + i * 0.05})
	Game.equip_best(); check("equip best picks 8 strongest", Game.s.equip.size() == 8 and Game.s.equip.all(func(i: int) -> bool: return i >= 104)); check("max 8", not Game.toggle_equip(100)); check("merge_all leaves worn rings", Game.merge_all() == 1 and Game.s.equip.size() == 8)
	var worn := Game.ring(Game.s.equip[0]); var w := Game.merge_rings(worn); check("merging a worn ring keeps it worn", w.id in Game.s.equip)
	for g in 15: for st in 4: if g * 4 + st > 0: var a: float = Db.grade_mult(g + 1, st); var b: float = Db.grade_mult(g + 1, st - 1) if st > 0 else Db.grade_mult(g, 3); if a <= b: check("power grows at %d-%d" % [g + 1, st], false)
	Game.save_game(); Game.start(1); check("stars survive saving", Game.ring(w.id).get("st", -1) == w.st and typeof(Game.ring(w.id).st) == TYPE_INT); Game.active = false
	var old := {v = 1, money = 777, rods = [0, 1], rod = 1, boats = [0], boat = 0, gear = {mask = true}, fish = [{id = 1, sp = "crab", q = 1.0, cm = 12.0, g = 1, ring = true}], rings = [{id = 2, sp = "bream", g = 1, q = 1.2}], equip = [2], uid = 3, caught = 9, best = {crab = 12.0, bream = 50.0}, buff = {}, time = 60.0, step = 1, pos = [], stamp = 5.0}; Game._write(Game.path(2), old); Game.start(2)
	check("old save opens", Game.s.money == 777 and Game.s.rings[0].st == 0 and Game.s.v == Game.VERSION and Game.s.equip == [2]); check("old save gets levels", Game.s.lv == 2 and Game.s.xp == 150); check("old save mask in codex", Game.codex.gear.has("mask")); Game.save_game(); Game.start(2); check("levels only once", Game.s.lv == 2 and Game.s.xp == 150)
	_rules_120(); _rules_130(); _rules_140()
	for s: String in Db.FISH_ORDER: check("assets " + s, ResourceLoader.exists("res://assets/models/fish_%s.glb" % s) and ResourceLoader.exists(Books.fish_tex(s)))
	for k: String in ["rod", "boat", "sub", "spear", "gear", "fruit"]: for i in Db.table(k).size(): if not ResourceLoader.exists(Books.gear_thumb(k, i)) or not ResourceLoader.exists("res://assets/models/%s.glb" % Books.gear_model(k, i)): check("assets %s %d" % [k, i], false)
	for d in [2, 5, 10, 30, 60, 100, 150, 199, 210, 300, 500, 700, 900, 999, 1000, 1100, 1300, 1500, 1700, 1799, 1800, 1950, 2200, 2599]: check("something lives at %d m" % d, d < 4 or not Db.species(d).is_empty())
	Game.active = false; for i in 3: Game.erase(i + 1)
func _mk(g: int, id: int, st := 0) -> Dictionary: return {id = id, sp = ["mackerel", "jack", "eel"][mini(g, 3) - 1], g = g, st = st, q = 1.0}
func _rules_120() -> void: ## 設計稿 4: ring levels, 渡劫, 渡劫果, veterans, night
	Game.start(3); check("yellow needs LV 5, purple LV 15", Db.ring_lv(1) == 1 and Db.ring_lv(2) == 5 and Db.ring_lv(3) == 15); Game.s.lv = 4; Game.s.rings = [_mk(2, 1), _mk(1, 2)]
	check("LV 4 cannot wear yellow", not Game.toggle_equip(1) and Game.s.equip.is_empty()); check("white is free", Game.toggle_equip(2)); Game.equip_best(); check("equip best skips locked rings", Game.s.equip == [2]); Game.s.lv = 5; check("LV 5 can", Game.toggle_equip(1)); Game.s.equip = []; Game.s.lv = 4
	check("sheet: LV 4 forces yellow = 4+5+1", Db.trial_gain(2, 4) == 6); check("sheet: LV 11 forces purple = 11+15+4", 11 + Db.trial_gain(3, 11) == 30); var w := Game.trial_win(Game.ring(1)); check("success", w.from == 4 and Game.s.lv == 10 and Game.s.equip == [1])
	Game.s.lv = 11; Game.s.rings = []; for i in 8: Game.s.rings.append(_mk(1, 10 + i))
	Game.s.rings.append(_mk(3, 30)); Game.s.rings.append(_mk(1, 31)); Game.s.equip = range(10, 18); w = Game.trial_win(Game.ring(30)); check("a full set swaps one out", Game.s.equip.size() == 8 and 30 in Game.s.equip and not w.off.is_empty() and Game.s.rings.size() == 10)
	Game.s.lv = 11; Game.s.equip = range(10, 18); var gone := Game.trial_lose(Game.ring(30)); check("failure strips half of the nine", gone.size() == 4 and Game.s.rings.size() == 6 and Game.s.lv == 11); check("rings in the bag are safe", not Game.ring(31).is_empty()); check("no ghosts worn", Game.s.equip.all(func(i: int) -> bool: return not Game.ring(i).is_empty()))
	Game.s.equip = []; Game.s.rings = [_mk(3, 40)]; gone = Game.trial_lose(Game.ring(40)); check("a lone ring is lost", gone.size() == 1 and Game.s.rings.is_empty())
	Game.s.lv = 2; Game.s.rings = [_mk(1, 50, 3), _mk(1, 51, 3), _mk(1, 52, 3)]; Game.s.equip = [50, 51, 52]; var n := Game.merge_rings(Game.ring(50)); check("merging into a locked grade goes to the bag", n.g == 2 and Game.s.equip.is_empty())
	for g in range(2, 16): var a := Db.storm(g, Db.ring_lv(g) - 1); var b := Db.storm(g, 1); if b <= a or a <= Db.storm(g - 1, Db.ring_lv(g - 1) - 1) and g > 2: check("lightning grows at %d" % g, false)
	for g in range(2, 16): var best: float = Db.storm(g, Db.ring_lv(g - 1)) / Db.FRUITS[14].ward; if best * 1.9 * 0.42 > 1.0: check("grade %d can be won" % g, false)
	for i in range(1, 15): if Db.FRUITS[i].price <= Db.FRUITS[i - 1].price or Db.FRUITS[i].ward <= Db.FRUITS[i - 1].ward or Db.FRUITS[i].rare >= Db.FRUITS[i - 1].rare: check("fruit %d dearer, stronger, rarer" % i, false)
	var days := []; days.resize(15); days.fill(0); for d in 600: Game.restock(); for i in 15: days[i] += 1 if Game.s.stock[i] > 0 else 0
	check("grey fruit every day", days[0] == 600); check("glitch fruit is rare", days[14] < 45 and days[14] > 0); print("TEST INFO days in stock of 600 ", days); Game.s.stock.fill(0); Game.s.stock[3] = 1; Game.s.money = 1000; var x0: int = Game.s.xp
	check("sold out", not Game.buy("fruit", 0) and Game.s.money == 1000); Game.s.money = 3000; var m0 := 3000; check("buying fruit", Game.buy("fruit", 3) and Game.s.fruits[3] == 1 and Game.s.stock[3] == 0 and Game.s.money == m0 - Db.FRUITS[3].price and Game.codex.fruit.has("3")); check("new fruit +50", Game.s.xp == x0 + 50 or Game.s.lv > 2); check("eating", Game.trial_eat(3) and Game.s.fruits[3] == 0 and not Game.trial_eat(3))
	Game.s.fruits[2] = 2; Game.save_game(); Game.start(3); check("fruit survives saving", Game.s.fruits[2] == 2 and typeof(Game.s.fruits[2]) == TYPE_INT and typeof(Game.s.stock[0]) == TYPE_INT)
	Game.s.clock = 5.99; var d0: int = Game.s.day; Game.s.stock.fill(0); for i in 40: Game.tick_clock(0.1)
	check("dawn brings a new day and stock", Game.s.day == d0 + 1 and Game.s.stock[0] >= 2); Game.s.clock = 6.0; var sec := 0.0; while Game.is_day(): Game.tick_clock(0.5); sec += 0.5
	check("day lasts nine minutes", absf(sec - 540.0) < 2.0); var ns := 0.0; while not Game.is_day(): Game.tick_clock(0.5); ns += 0.5
	check("night lasts five", absf(ns - 300.0) < 2.0); check("clock names", (func() -> bool: Game.s.clock = 22.5; return Game.clock_text() == "夜晚 22:30").call())
	var o := {v = 2, lv = 3, xp = 40, seen = {"ring:1-0": 1, "ring:2-0": 1}, money = 5, rods = [0], rod = 0, boats = [0], boat = 0, gear = {}, fish = [], rings = [{id = 2, sp = "jack", g = 2, st = 0, q = 1.0}, {id = 3, sp = "eel", g = 3, st = 0, q = 1.0}], equip = [2, 3], uid = 9, caught = 9, best = {}, buff = {}, time = 60.0, step = 1, pos = [], stamp = 5.0, subs = [], sub = -1, spears = [], spear = -1, deepest = 0.0}
	Game._write(Game.path(3), o); Game.start(3); check("veteran with yellow and purple +30", Game.s.lv == 33 and Game.s.xp == 40 and Game.s.equip == [2, 3] and Game.gift != ""); print("TEST INFO ", Game.gift); Game.gift = ""; Game.save_game(); Game.start(3); check("only once", Game.s.lv == 33 and Game.gift == "")
	o.rings = [o.rings[0]]; o.equip = [2]; Game._write(Game.path(3), o); Game.start(3); check("yellow only +10", Game.s.lv == 13); o.rings = []; o.equip = []; o.seen = {"ring:1-0": 1}; Game._write(Game.path(3), o); Game.gift = ""; Game.start(3); check("neither: nothing", Game.s.lv == 3 and Game.gift == ""); Game.active = false
func _rules_130() -> void: ## 設計稿 5: LV 45 / LV 100, hearts, 垃圾, 寶箱, the house, night mutations, layer 3
	Game.start(2); check("black needs LV 45, red LV 100", Db.ring_lv(4) == 45 and Db.ring_lv(5) == 100); check("sheet: LV 45 + 45 = 90", 45 + Db.trial_gain(4, 45) == 90); check("sheet: LV 40 gets 45 + 5", Db.trial_gain(4, 40) == 50); for g in range(2, 16): if Db.ring_lv(g) <= Db.ring_lv(g - 1): check("ring levels grow at %d" % g, false)
	Game.s.lv = 45; Game.s.rings = [_mk(4, 1), _mk(4, 2), _mk(1, 3)]; Game.s.rings[1].q = 1.3; check("one 黑環 of the wearable ones is offered", Game.trial_rings().map(func(r: Dictionary) -> int: return r.id) == [2]); Game.toggle_equip(2); var w := Game.trial_win(Game.ring(2)); check("渡劫 at exactly 45 gives 90", Game.s.lv == 90 and Game.s.equip == [2] and w.off.is_empty()); check("only once per grade", Game.trial_rings().is_empty()); Game.s.rings.append(_mk(5, 4)); check("a locked 紅環 is offered", Game.trial_ok(Game.ring(4)))
	Game.s.equip = [2]; Game.s.passed = []; Game.s.rings = [_mk(4, 2)]; check("losing with a worn ring counts it once", Game.trial_lose(Game.ring(2)).size() == 1 and Game.s.rings.is_empty() and Game.s.equip.is_empty()); check("storm without missing levels", Db.storm(4, 45) < Db.storm(4, 40) and Db.bolts(4, 45) == 7)
	Game.s.lv = 30; Game.s.rings = [_mk(4, 7)]; Game.s.equip = [7]; Game.save_game(); Game.start(2); check("black rings worn before stay on", Game.can_wear(Game.ring(7)) and Game.s.equip == [7])
	Game.s.clock = 12.0; check("no mutation by day", Game.mut_now() == 0); Game.s.clock = 22.0; var n := [0, 0, 0, 0]; for i in 4000: n[Game.mut_now()] += 1
	check("every night catch has changed", n[0] == 0 and n[1] > n[2] and n[2] > n[3] and n[3] > 150); var a := Game.add_fish("mackerel", 1.0, 30.0); var b := Game.add_fish("mackerel", 1.0, 30.0, 2); check("mutation pays", Db.fish_price(b) == Db.fish_price(a) * 3); b.k = 0.5; check("a torn 美人魚 pays half", Db.fish_price(b) == int(round(Db.FISH.mackerel.price * 1.5))); Game.save_game(); Game.start(2); check("mutation survives saving", Game.s.fish[-1].mut == 2 and typeof(Game.s.fish[-1].mut) == TYPE_INT)
	check("five hearts", Game.s.hp == 5 and Game.max_hp() == 5); check("red and above is dangerous", Db.dangerous("ghost") and Db.dangerous("echo") and not Db.dangerous("mermaid") and not Db.dangerous("junk:can")); for i in 4: Game.hurt()
	check("one heart left", Game.s.hp == 1 and Game.s.hearts); check("the fifth bite is the last", Game.hurt()); Game.faint(); check("half the hearts after waking", Game.s.hp == 3); Game.active = true; for i in 60: Game._process(1.0)
	check("a heart grows back", Game.s.hp == 4); Game.eat(Game.s.fish[0]); check("food heals", Game.s.hp == 5)
	var x := Game.add_junk("drift"); Game.add_junk("drift"); Game.add_junk("can"); check("trash is counted", x.new and Game.s.junk == {drift = 2, can = 1}); check("分解", Game.break_junk("drift") == {wood = 4} and Game.s.junk.drift == 1 and Game.s.mats.wood == 4); check("全部分解", Game.break_all() == {wood = 4, iron = 3} and Game.s.junk.is_empty() and Game.s.mats == {wood = 8, iron = 3})
	for l: int in [1, 2, 3]:
		var m0: int = Game.s.money; var c := Game.open_chest(l); var k := 0
		for m: String in c.mats: k += c.mats[m]
		if c.money < Db.CHESTS[l - 1].money[0] - 5 or Game.s.money != m0 + c.money or k != Db.CHESTS[l - 1].mats: check("chest %d" % l, false)
	Game.s.mats = {}; Game.s.money = 199; check("199 元 is not enough", not Game.can_build()); Game.s.money = 200; check("200 元 builds the house", Game.build() and Game.s.house == 1 and Game.s.money == 0 and Game.max_hp() == 5); check("money does not buy the next one", not Game.can_build())
	for i in range(1, 7): Game.s.mats = Db.HOUSES[i].mats.duplicate(); Game.s.money = Db.HOUSES[i].price; check("house %d from materials" % (i + 1), Game.build() and Game.s.house == i + 1 and Game.max_hp() == 5 + i and Game.s.mats.values().all(func(q: int) -> bool: return q == 0))
	check("the seventh is the last", Game.house_next().is_empty() and not Game.can_build()); Game.s.hp = 2; Game.s.clock = 23.0; var d0: int = Game.s.day; Game.s.awake = 9.0; check("bed at night", Game.can_rest()); Game.rest(); check("wakes at dawn, healed", Game.is_day() and Game.s.day == d0 + 1 and Game.s.hp == 11 and not Game.can_rest()); Game.s.awake = 5.0; Game.rest(); check("sleeps until evening", not Game.is_day() and Game.s.day == d0 + 1)
	Game.add_junk("net"); Game.save_game(); Game.start(2); check("house and junk survive saving", Game.s.house == 7 and typeof(Game.s.house) == TYPE_INT and typeof(Game.s.junk.net) == TYPE_INT and typeof(Game.s.hp) == TYPE_INT)
	Sea.load_heights(); check("1000 m at the shelf, 1800 m where layer 3 ends", absf(Sea.depth(0, Sea.SHELF) - 1000.0) < 1.0 and absf(Sea.depth(0, Sea.TIDE) - 1800.0) < 1.0); check("three layers", Db.layer_of(199) == 0 and Db.layer_of(999) == 1 and Db.layer_of(1000) == 2 and Db.LAYERS[1].short == "暮色棚緣" and Db.LAYERS[2].short == "溺流黑潮"); var last := 0.0
	for r in range(1500, 2300, 20):
		var q := Sea.depth(r * 0.6, r * 0.8)
		if q < last - 14.0: check("the slope keeps falling at %d" % r, false)
		last = q
	var third := Db.FISH_ORDER.filter(func(s: String) -> bool: return Db.FISH[s].layer == 3); check("ten creatures, five black, five red", third.map(func(s: String) -> String: return Db.FISH[s].name) == ["黑龍魚", "太平洋蝰魚", "大王具足蟲", "黑角鮟鱇", "美人魚", "鬼鯊", "腔棘魚", "深海大吞噬鰻", "複聲腔鰻", "紅潮燈籠骸"] and third.slice(0, 5).all(func(s: String) -> bool: return Db.FISH[s].ring == 4) and third.slice(5).all(func(s: String) -> bool: return Db.FISH[s].ring == 5))
	var g := Tug.new("ghost", 12.0); var hits := 0; var good := 0
	for i in 6000:
		g.me = 0.5; g.step(0.02); if g.ev == "hit": hits += 1
		if good < 5 and g.hit_in > 0.0 and g.hit_in < 0.4: if g.dodge(): good += 1
	check("bites come, 閃 avoids them", good == 5 and hits > 10); g = Tug.new("ghost", 12.0); g.hit_in = 0.9; check("too early does not count", not g.dodge() and g.cool > 0.0); g.hit_in = 0.3; check("and blocks for a moment", not g.dodge()); g = Tug.new("diver", 12.0); for i in 1000: g.me = 0.5; g.step(0.02); if g.ev != "": check("purple fish do not bite", false)
	g = Tug.new("echo", 12.0); var ph := 0; for i in 3: g.me = 1.2; if g.step(0.001) == 0 and g.ev == "phase": ph += 1
	check("the 魔王 has to be beaten three times", ph == 2 and g.segs == 1); Game.active = false
func _pull(job: Callable, h: Hud, dodge := true, tag := "") -> int: ## taps like a player, and presses 閃 when the ring closes; returns dodges
	var n := 0; var ok := 0; var shot := {}; var t0 := Time.get_ticks_msec()
	while job.call() != null and job.call().state == "fight" and n < 900 and Time.get_ticks_msec() - t0 < 80000:
		var tg: Tug = job.call().tug
		if tag != "" and tg.hit_in > 0.0 and tg.hit_in < 0.42 and not shot.has("warn"): shot.warn = 1; await snap(tag + "_warn")
		if dodge and tg.hit_in > 0.02 and tg.hit_in < 0.45 and tg.cool <= 0.0: await tap(h.b_dodge.center(), 3); ok += 1
		if tag != "" and tg.me > 0.6 and not shot.has("mid"): shot.mid = 1; await snap(tag + "_mid")
		await tap(Vector2(1000 + (n % 2) * 90, 600), n % 2); n += 1; await wait(0.07)
	print("TEST INFO pull ", tag, " taps ", n, " dodges ", ok, " sec ", (Time.get_ticks_msec() - t0) / 1000.0, " hp ", Game.s.hp); return ok
func _strong(lv := 100) -> void:
	Game.s.lv = lv; Game.s.rings = []
	for i in 8: Game.s.rings.append({id = 700 + i, sp = ["diver", "diver", "diver", "diver", "eel", "eel", "bream", "lantern"][i], g = 4, st = 1, q = 1.3})
	Game.s.equip = range(700, 708); Game.changed.emit(); print("TEST INFO power ", Game.power(), " ", Books.stat_line())
func _tide() -> void: ## 溺流黑潮 from above, by day and by night, and the voice on the water
	await _rich(1); var m: Variant = main(); var p: Player = m.player; Game.s.clock = 12.0; await _at(0, 1484, 9); await wait(1.0); await snap("ti_edge"); p.boat.yaw = PI; p.yaw = PI; touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(2.6); check("crossing into layer 3", m.world.layer == 2); await snap("ti_banner"); touch(0, Vector2(250, 800), false)
	await _at(0, 2040, 9); p.boat.yaw = PI; p.yaw = PI; await wait(5.0); await snap("ti_day"); var lu: Lure = p.fishing.lure; lu.next = 0.0; await wait(0.8); check("somebody calls", lu.state == "call" and lu.fig.visible); check("over deep water", Sea.depth(lu.position.x, lu.position.z) > 1450.0)
	lu.position = p.boat.position + Vector3(4, 0, 34); var d := lu.position - p.boat.position; p.yaw = atan2(-d.x, -d.z); await wait(1.6); await snap("ti_lure"); p.cam.fov = 60.0; await wait(0.2)
	p.boat.position += d * 0.35; await wait(0.4); check("it sinks when the boat comes near", lu.state in ["sink", "trap"]); await wait(1.9); check("the spot stays", lu.state == "trap" and lu.here(p.boat.position)); await snap("ti_trap"); lu.gone()
	Game.s.clock = 22.5; await wait(4.0); await snap("ti_night"); p.boat.position = Vector3(0, 0, Sea.EDGE - 4.0); p.boat.vel = p.boat.fwd() * 12.0; await wait(1.0); check("chart edge holds", Vector2(p.boat.position.x, p.boat.position.z).length() < Sea.EDGE + 2.0)
func _boss() -> void: ## 複聲腔鰻 through the real buttons
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = float(args.get("clock", "12")); _strong(); await _at(0, 2060, 9); await wait(1.0); check("no hearts before the first bite back", not h.hearts.visible); var lu: Lure = p.fishing.lure; lu.appear(p.boat.position + Vector3(10, 0, 18)); await wait(2.6); check("trap set", lu.state == "trap"); await tap(h.b_fish.center()); check("bite", await _until(p, "bite", 12.0)); check("the 魔王 is on the hook", p.fishing.sp == "echo")
	await tap(h.b_fish.center()); await wait(0.4); check("閃 button and hearts appear", h.b_dodge.visible and h.hearts.visible and p.fishing.state == "fight"); await snap("bo_start"); var ok := await _pull(func() -> Variant: return p.fishing, h, true, "bo"); check("dodged at least twice", ok >= 2); check("hearts kept", Game.s.hp >= 4); await wait(1.7); check("landed", m.catching != null and Game.s.best.has("echo")); await snap("bo_catch"); m.back(); await wait(0.9); check("hearts stay on screen", h.hearts.visible); await snap("bo_after"); print("TEST INFO step ", Game.step_text())
func _faint() -> void: ## no 閃: five bites, then waking up ashore; once by rod at the fire, once from the submarine at home
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 12.0; _strong(); await _at(0, 2060, 9); Game.s.hp = 2; await tap(h.b_fish.center()); await _until(p, "bite", 12.0); p.fishing.sp = "coela"; var f0: int = Game.s.fish.size(); await tap(h.b_fish.center())
	var t0 := Time.get_ticks_msec(); while p.fishing.state == "fight" and Time.get_ticks_msec() - t0 < 40000: p.fishing.tug.me = 0.5; await frames(1)
	check("the rod fight ends without hearts", Game.s.hp == 0); await wait(0.25); await snap("fa_hit"); await wait(4.0); check("awake by the fire", not p.aboard and p.position.distance_to(World.CAMP) < 4.0 and Game.s.hp == 3 and not m.busy); check("the fish is gone", Game.s.fish.size() == f0 and p.fishing.fish_node == null); await snap("fa_wake")
	Game.s.house = 3; Game.s.hp = 1; Game.changed.emit(); await _at(0, 2060, 9); var dv := await _down(8, 1500.0); check("submarine down", dv != null); if dv == null: return
	var o := _put_fish(dv, "gulper", Vector3(0, 0, -9)); await _aim_at(dv, o); await tap(h.b_fish.center()); await wait(0.9); check("harpoon holds a red fish", dv.state == "fight"); t0 = Time.get_ticks_msec(); while is_instance_valid(dv) and dv.state == "fight" and Time.get_ticks_msec() - t0 < 30000: dv.tug.me = 0.5; await frames(1)
	await wait(4.6); check("awake at the front door", p.dive == null and not m.world.under and not p.aboard and p.position.distance_to(World.DOOR) < 3.0 and Game.s.hp == 4); await snap("fa_home"); check("offered to go in", h.ctx.get("id", "") == "house"); var z0 := p.position; touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 1090)); await wait(0.8); touch(0, Vector2(250, 1090), false); check("can walk away", p.position.distance_to(z0) > 1.0)
func _put_fish(dv: Dive, sp: String, off: Vector3, mut := 0) -> Dictionary: ## one creature right in front
	for o in dv.fishes: o.n.queue_free()
	dv.fishes.clear(); var p: Player = main().player; var b := Basis(Vector3.UP, p.yaw); var n := Fishing.fish_model(sp, mut); dv.add_child(n); var f: Dictionary = Db.FISH[sp]; var side := b * Vector3(1, 0, 0); n.get_meta("mat").set_shader_parameter("rim_k", Dive.RIM.get(sp, 0.62)); n.get_meta("mat").set_shader_parameter("dim", Dive.DIM.get(sp, 1.0)); n.get_meta("mat").set_shader_parameter("dull", 0.7 if Db.FISH[sp].layer >= 4 else 0.0)
	var o := {n = n, m = n.get_meta("mat"), mut = mut, sp = sp, f = f, u = 0.5, q = 1.1, cm = f.len[1], sc = f.show * 1.5, pos = dv.pos + b * off, dir = side, want = side, turn = 9.0, flee = 0.0, ph = 0.0, lead = {}, off = Vector3.ZERO, camo = 0.0, seen = 0.0}
	if f.has("light"): var li := OmniLight3D.new(); li.light_color = Color(f.light); li.light_energy = 2.2; li.omni_range = 7.0; li.position = Dive.LIGHT_AT.get(sp, Vector3(-0.42, 0.0, 0.06)); n.add_child(li); o.li = li
	dv.fishes.append(o); return o
func _l3_dive() -> void: ## 溺流黑潮 from inside; --part=views|fight
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 12.0; _strong()
	if args.get("part", "views") == "views":
		for q: Array in [[1640, 1060.0, "dragon"], [1800, 1260.0, "mermaid"], [2060, 1540.0, "ghost"], [2230, 1700.0, "bones"], [2230, 1700.0, "echo"], [2230, 1650.0, "gulper"], [2060, 1500.0, "seadevil"]]:
			await _at(0, q[0], 9); var dv := await _down(9, q[1]); if dv == null: check("dive", false); continue
			p.pitch = -0.08; await wait(1.6); if q[2] in ["dragon", "ghost", "bones"]: await snap("l3_at%d" % int(q[1])); print("TEST INFO at ", int(dv.depth()), " fish ", dv.fishes.map(func(x: Dictionary) -> String: return x.sp))
			var o := _put_fish(dv, q[2], Vector3(0.5, 0.6, -8.5)); await _aim_at(dv, o); await wait(0.5); await snap("l3_" + q[2]); dv.surface(); await wait(1.3)
		return
	await _at(0, 2060, 9); var dv := await _down(9, 1500.0); var o := _put_fish(dv, "ghost", Vector3(0, 0, -9)); await _aim_at(dv, o); await tap(h.b_fish.center()); await wait(0.9); check("fight under water", dv.state == "fight" and h.b_dodge.visible); var ok := await _pull(func() -> Variant: return p.dive, h, true, "l3f"); check("dodged", ok >= 1); await wait(1.6); check("caught", m.catching != null and Game.s.best.has("ghost")); await snap("l3f_catch"); m.back(); await wait(0.9); check("still diving", p.dive == dv and dv.state == "idle")
	Game.s.clock = 22.0; for x: Dictionary in dv.fishes: x.n.queue_free()
	dv.fishes.clear(); for i in 60: dv._spawn(true)
	check("night fish have changed", dv.fishes.size() > 5 and dv.fishes.all(func(x: Dictionary) -> bool: return x.mut > 0)); var p0 := dv.pos; await wait(2.0); check("the current pulls", dv.pos.distance_to(p0) > 0.3 or dv.state != "idle"); await snap("l3f_night")
func _junk() -> void: ## 垃圾 and 寶箱 on the hook, then taken apart
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 12.0; await _at(-60, 190, 2)
	for q: Array in [["junk:tire", "a"], ["junk:drift", "b"], ["chest:1", "c"], ["chest:3", "d"]]:
		await tap(h.b_fish.center()); check("bite " + q[0], await _until(p, "bite", 12.0)); p.fishing.sp = q[0]; p.fishing.mut = 0; await tap(h.b_fish.center()); await wait(0.5); await snap("ju_fight_" + q[1]); check("no 閃 for " + q[0], not h.b_dodge.visible); await _pull(func() -> Variant: return p.fishing, h); await wait(1.9); check("shown " + q[0], m.catching != null); var mo: int = Game.s.money
		if q[0].begins_with("junk"):
			await snap("ju_" + q[1])
			if q[1] == "b": m.catching._b2(); await wait(1.2); await snap("ju_break"); check("taken apart", Game.s.mats.get("wood", 0) >= 4 and not Game.s.junk.has("drift")); m.catching._b2()
		else: await wait(1.6); await snap("ju_" + q[1]); check("chest pays", Game.s.chests > 0 and mo > 0 and m.catching.b2.enabled); m.catching._b2()
		if m.catching and q[1] == "a": m.catching._b1()
		await wait(1.0); check("view closed " + q[0], m.catching == null)
	check("tire kept", Game.s.junk.get("tire", 0) == 1); for k: String in Db.JUNK: Game.add_junk(k)
	m._want("bag"); await wait(0.6); m.book.go(4); await wait(0.7); Game.add_junk("eye"); m.book.pick("j_eye"); await wait(0.5); await snap("ju_bag"); m.book._break_all(); await wait(0.7); check("all apart", Game.s.junk.keys().all(func(k: String) -> bool: return Db.JUNK[k].has("keep"))); await snap("ju_mats"); m.back(); await wait(0.5); var cnt := {fish = 0, junk = 0, chest = 0}; p.fishing._target = p.boat.position
	for i in 3000: p.fishing._pick(); cnt[p.fishing.sp.split(":")[0] if ":" in p.fishing.sp else "fish"] += 1
	check("mostly fish, some trash, few chests", cnt.junk > 360 and cnt.junk < 620 and cnt.chest > 70 and cnt.chest < 190); print("TEST INFO of 3000 bites ", cnt)
func _house() -> void: ## the plot, five houses, the bed
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 11.0; Game.s.money = 250; Game.s.mats = {}; var look := func(d: float, up: float) -> void: var f := (World.DOOR - World.HOUSE).normalized(); p.position = World.HOUSE + f * d + Vector3(0, up, 0); var v := World.HOUSE - p.position; p.yaw = atan2(-v.x, -v.z) + 0.25; p.pitch = 0.10; p._snap = true
	look.call(9.0, 0.6); await wait(1.0); await snap("ho_plot"); p.position = World.DOOR + Vector3(0.4, 0.3, 0.1); await wait(0.7); check("the plot is offered", h.ctx.get("id", "") == "house"); await tap(h.pill.position + h.pill.size * 0.5); await wait(0.9); check("house page", m.book is Books.House); await snap("ho_page0"); m.book.built.emit(); await wait(2.6); check("built for 200", Game.s.house == 1 and Game.s.money == 50 and m.book == null and m.world._built == 1); await snap("ho_built")
	for i in range(1, 5): Game.s.mats = Db.HOUSES[i].mats.duplicate(); Game.s.money = Db.HOUSES[i].price; Game.build(); look.call(11.0 + i * 0.6, 0.8); await wait(1.6); await snap("ho_%d" % (i + 1))
	Game.s.clock = 21.0; await wait(1.5); await snap("ho_night"); check("lamp lit", m.world.house_lamp.visible); p.position = World.DOOR + Vector3(0.5, 0.3, 0.2); await wait(0.8); check("door still reachable", h.ctx.get("text", "") == "回家"); var from := World.HOUSE + (World.DOOR - World.HOUSE).normalized() * 8.0; p.position = from + Vector3(0, 0.4, 0); var v2 := World.HOUSE - from; p.yaw = atan2(-v2.x, -v2.z); touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(3.4); touch(0, Vector2(250, 800), false); var dd := Vector2(p.position.x - World.HOUSE.x, p.position.z - World.HOUSE.z).length(); check("walls are solid", dd > 1.8 and dd < 5.0); print("TEST INFO stops at ", dd, " y ", p.position.y)
	Game.s.hp = 2; m._want("house"); await wait(0.9); await snap("ho_page5"); m.book.rest.emit(); await wait(3.4); check("slept until dawn", Game.is_day() and Game.s.hp == 9 and m.book == null and not m.busy); await snap("ho_dawn"); m._want("house"); await wait(0.8); check("not sleepy yet", not Game.can_rest()); m.back(); await wait(0.5); m._want("pause"); await wait(0.8); await snap("ho_pause"); m.back(); await wait(0.5)
	Game.s.lv = 45; Game.s.rings = [_mk(4, 901), _mk(2, 902)]; Game.s.equip = []; Game.s.passed = [2]; m._want("altar"); await wait(0.8); await snap("ho_altar"); check("45 LV may go through the lightning", m.book.items().size() == 1); m.back(); await wait(0.4)
func _mut() -> void: ## the same fish by day and changed three ways, and 美人魚 out of the water
	await _rich(1); var m: Variant = main(); Game.s.clock = 22.0
	for q: Array in [["bream", 1], ["mackerel", 2], ["grouper", 3], ["seadevil", 3]]: m._landed(Game.add_fish(q[0], 1.2, 50.0, q[1])); await wait(1.3); await snap("mu_%s" % q[0]); m.back(); await wait(0.8)
	var f := Game.add_fish("mermaid", 1.2, 190.0); var full := Db.fish_price(f); m._landed(f); await wait(1.0); await snap("mu_mer0"); await wait(4.5); await snap("mu_mer1"); check("she loses worth while waiting", Db.fish_price(f) < full * 0.85); m.catching._b2(); await wait(2.6); await snap("mu_merpeel"); var k: float = f.k; await wait(1.0); check("calm once she is dealt with", f.k == k); m.back(); await wait(0.8)
	Game.add_fish("shrimp", 1.0, 20.0, 1); m._want("bag"); await wait(0.9); await snap("mu_bag"); m.back(); await wait(0.4); m._want("shop"); await wait(0.6); m.book.go(5); await wait(0.7); await snap("mu_shop"); m.back()
## ---- 1.4.0
func _face(at: Vector3, to: Vector3, up := 0.0) -> void: ## put the player on the ground at a spot and look at a point
	var p: Player = main().player; p.aboard = false; p.position = at; p.velocity = Vector3.ZERO; var d := to - at; p.yaw = atan2(-d.x, -d.z); p.face = p.yaw; p.pitch = up; p._snap = true
func _aqua_perf() -> void: ## the hall and a full aquarium at the middle tier
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var root := get_tree().root; RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true); await _rich(1); Quality.set_tier(1); root.scaling_3d_scale = sqrt(Quality.TARGET_PX[1] / float(root.size.x * root.size.y)); Game.s.clock = 12.0
	_face(Vector3(0.5, 1.3, 40.0), Vector3(0, 0, 0)); await _ms("shore"); _face(World.at_guild(Vector3(0.4, 0.5, -9.0)), World.GUILD); await wait(0.5); await _ms("hall"); Game.s.aqua = true; for sp: String in ["bream", "sail", "eyeel", "lantern", "urchin", "barrel", "crab", "pelican"]: Game.s.tank.append(Game.add_fish(sp, 1.1, 50.0))
	Game.changed.emit(); _face(World.at_aqua(Vector3(-1.0, 0.4, -8.0)), World.AQUA); await wait(1.4); await _ms("full aquarium"); Game.s.clock = 22.0; await wait(1.0); await _ms("full aquarium at night"); _face(World.at_guild(Vector3(0.4, 0.5, -3.0)), World.reborn_at()); await wait(0.5); await _ms("inside the hall at night")
func _pages2() -> void: ## pages changed by 1.4.0
	await _rich(1); var m: Variant = main(); Game.s.lv = 30; Game.s.equip = []; Game.s.rings = [_mk(1, 901, 1), _mk(1, 902, 3), _mk(3, 903, 2), _mk(4, 904, 1), _mk(2, 905)]; for i in 15: Game.s.fruits[i] = 1
	m._want("bag"); await wait(0.6); m.book.go(1); m.book.pick(902); await wait(0.8); await snap("p2_ring"); m.back(); await wait(0.5); m._want("altar"); await wait(0.8); await snap("p2_altar"); m.book.pick(904); await wait(0.6); await snap("p2_altar4"); m.book.go(1); await wait(0.7); await snap("p2_altarf"); m.back(); await wait(0.5)
	Game.s.rods = [0, 1]; Game.s.rod = 1; m._want("shop"); await wait(0.7); await snap("p2_rod"); m.book.pick("rod9"); m.book.scroll.scroll_vertical = 900; await wait(0.7); await snap("p2_rod10"); m.book.go(3); m.book.pick("sub12"); m.book.scroll.scroll_vertical = 1500; await wait(0.7); await snap("p2_sub"); m.back(); await wait(0.5)
	for k: String in Db.JUNK: Game.add_junk(k)
	m._want("bag"); await wait(0.6); m.book.go(4); m.book.pick("j_eye"); await wait(0.8); await snap("p2_eye"); m.back(); await wait(0.5); Game.s.house = 1; Game.s.home = 1; Game.s.mats = {wood = 14, cloth = 3}; m._want("house"); await wait(0.6); m.book.pick(2); await wait(0.6); await snap("p2_house"); m.back(); await wait(0.5)
func _star_trial() -> void: ## 渡劫 with a white ring that has one star
	await _rich(1); var m: Variant = main(); Game.s.clock = 14.0; Game.s.lv = 12; Game.s.equip = []; Game.s.rings = [_mk(1, 901, 1)]; Game.s.fruits[1] = 1; m.player.position = World.ALTAR + Vector3(0, 0.6, 0); await wait(0.4); m._trial(901, 1); await wait(1.4); var tr: Trial = m.trial; check("the storm starts for a white star ring", tr != null); if tr == null: return
	var t0 := Time.get_ticks_msec(); while is_instance_valid(tr) and tr.state in ["eat", "storm"] and Time.get_ticks_msec() - t0 < 40000:
		for b in tr.list: if b.j == "" and b.at - tr._T < 0.05: tr.tap(); break
		await frames(1)
	await wait(2.6); await snap("st_win"); check("one star is worth 3 LV", tr.state == "win" and Game.s.lv == 15 and Game.s.starred == ["1-1"] and Game.s.equip == [901]); await wait(1.0); tr.tap(); await wait(1.6); check("back on the island", m.trial == null and not m.busy)
func _walk() -> void: ## on foot with the stick: from the beach to the hall, back, and to the aquarium
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 10.0; Game.s.aqua = true; Game.changed.emit(); await wait(0.5); p.position = Vector3(0.6, 2.4, 16.0); p.run = true
	for q: Array in [["hall", [Vector2(1, 11), Vector2(3.6, 2), Vector2(3.4, -3.6), Vector2(-1.5, -4.2), Vector2(-6, -6.2), Vector2(-11, -7.6), Vector2(-14.5, -8.2), Vector2(World.desk().x, World.desk().z)], "guild"], ["altar in the hall", [Vector2(-15.5, -8.3), Vector2(World.at_guild(Vector3(2.6, 0, -1.4)).x, World.at_guild(Vector3(2.6, 0, -1.4)).z)], "reborn"], ["aquarium", [Vector2(-12.5, -7.8), Vector2(-6, -6.2), Vector2(1, -4), Vector2(3.6, 2), Vector2(1.5, 11), Vector2(7, 13.2), Vector2(12.5, 12.4), Vector2(World.aqua_door().x, World.aqua_door().z)], "aqua"]]:
		var i := 0; var g0 := Time.get_ticks_msec()
		while i < q[1].size() and Time.get_ticks_msec() - g0 < 16000:
			var to: Vector2 = q[1][i]; var at := Vector2(p.position.x, p.position.z); if at.distance_to(to) < 0.9: i += 1; continue
			var d := (to - at).normalized(); p.yaw = atan2(-d.x, -d.y); h._stick = 0; h._s0 = Vector2(250, 950); h._s1 = Vector2(250, 840); await frames(1)
		h._stick = -1; await wait(0.4); check("walked to the %s" % q[0], i == q[1].size() and h.ctx.get("id", "") == q[2]); await snap("wa_" + q[2])
func _hall() -> void: ## 獵魚公會: outside, inside, a job from the board to the reward
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 10.0; Game.s.jobs = []; Game.s.rank = 1; Game.s.rank_n = 0; Game.new_board()
	_face(World.at_guild(Vector3(2.5, 0.4, -13.0)), World.at_guild(Vector3(0, 0, 0)), -0.02); await wait(1.0); await snap("ha_out"); _face(World.at_guild(Vector3(0.4, 0.5, -3.2)), World.at_guild(Vector3(-0.6, 0, 3.0)), -0.10); await wait(0.8); await snap("ha_in"); check("stands on the hall floor", p.is_on_floor() and p.position.y > World.GUILD.y + 0.2)
	_face(World.at_guild(Vector3(0.0, 0.4, -9.0)), World.at_guild(Vector3(0, 0, 0))); await wait(0.4); touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(2.2); touch(0, Vector2(250, 800), false); check("walks up the ramp into the hall", p.position.distance_to(World.GUILD) < 3.6 and p.position.y > World.GUILD.y + 0.2); await snap("ha_walk")
	_face(World.desk() + Vector3(0, 0.1, 0), World.at_guild(Vector3(-2.95, 0, 2.5)), -0.05); await wait(0.7); check("jobs offered at the counter", h.ctx.get("id", "") == "guild"); await snap("ha_desk"); await tap(h.pill.position + h.pill.size * 0.5); await wait(0.9); check("guild page", m.book is Books.Guild and m.book.items().size() == 4); await snap("ha_board")
	var q: Dictionary = Game.s.board[0]; check("the sheet's job is there: two white rings, 500", q.kind == "ring" and q.g == 1 and q.n == 2 and q.pay == 500); m.book.pick(q.id); await wait(0.5); await snap("ha_job"); m.book._take(q.id); check("taken", Game.s.jobs.size() == 1 and Game.s.board.size() == 3); m.book.go(1); await wait(0.6); await snap("ha_mine")
	Game.s.rings = [_mk(1, 801), _mk(1, 802), _mk(1, 803)]; Game.s.equip = [801]; Game.changed.emit(); await wait(0.4); check("two spare white rings are enough", Game.job_ready(Game.s.jobs[0])); await snap("ha_ready"); var mo: int = Game.s.money; m.book._done(q.id); await wait(0.5); check("paid 500, worn ring kept", Game.s.money == mo + 500 and Game.s.rings.size() == 1 and Game.s.equip == [801] and Game.s.jobs.is_empty()); await snap("ha_paid"); m.back(); await wait(0.5)
	Game.s.rank = 9; Game.new_board(); m._want("guild"); await wait(0.8); await snap("ha_board9"); m.back(); await wait(0.5); Game.s.clock = 21.5; _face(World.at_guild(Vector3(1.5, 0.4, -10.0)), World.at_guild(Vector3(0, 0, 0)), 0.02); await wait(1.2); await snap("ha_night"); _face(World.at_guild(Vector3(0.4, 0.5, -3.0)), World.reborn_at(), -0.10); await wait(0.8); await snap("ha_night_in")
func _reborn_play() -> void: ## 重生 through the page and the light
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 15.0; Game.s.lv = 120; Game.s.fruits[2] = 3; Game.s.mats = {wood = 7}; Game.s.house = 3; Game.s.home = 2; Game.add_fish("bream", 1.0, 40.0); Game.changed.emit()
	_face(World.reborn_at() + (World.at_guild(Vector3(0, 0, -3)) - World.reborn_at()).normalized() * 2.1 + Vector3(0, 0.1, 0), World.reborn_at(), -0.12); await wait(0.9); check("altar offered", h.ctx.get("id", "") == "reborn"); await snap("re_altar"); await tap(h.pill.position + h.pill.size * 0.5); await wait(0.9); check("page", m.book is Books.Reborn); await snap("re_no"); m.book._go(); m.book._go() if false else null; check("too weak", not Game.can_reborn()); m.back(); await wait(0.5)
	Game.s.lv = 256; m._want("reborn"); await wait(0.8); await snap("re_yes"); m.book._go(); await wait(0.4); await snap("re_sure"); check("asked twice", Game.s.turns == 0); m.book._go(); await wait(1.6); await snap("re_wait"); await wait(1.7); await snap("re_light"); check("256 becomes 1轉 56", Game.s.turns == 1 and Game.s.lv == 56); await wait(1.4); await snap("re_after"); check("money, rings, fish gone", Game.s.money == 0 and Game.s.rings.is_empty() and Game.s.fish.is_empty() and Game.s.equip.is_empty())
	check("LV1 boat and rod only", Game.s.boats == [0] and Game.s.rods == [0] and Game.s.subs.is_empty() and Game.s.spears.is_empty() and Game.s.gear.is_empty() and p.boat.kind == 0); check("house, fruit and materials stay", Game.s.house == 3 and Game.s.home == 2 and Game.s.fruits[2] == 3 and Game.s.mats.wood == 7); await wait(4.8); check("tag over the head", p.tag.visible and p.tag.text == "1轉 56LV" and not m.busy and not h.locked); _face(Vector3(0.6, 2.2, 15.0), Vector3(-6, 0, 8), -0.05); p.face = p.yaw + 2.6; await wait(0.9); await snap("re_tag")
	await _at(-40, 190, 0); await wait(0.6); await tap(h.b_fish.center()); check("can fish again", await _until(p, "bite", 12.0)); p.fishing._reset(); await snap("re_boat")
func _aqua_play() -> void: ## 水族館: the plot, 50000 元 after the first 重生, then fish behind the glass
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 10.0; _face(World.at_aqua(Vector3(1.0, 0.4, -9.5)), World.AQUA, -0.02); await wait(0.9); await snap("aq_plot"); _face(World.aqua_door() + Vector3(0, 0.3, 0), World.AQUA); await wait(0.6); check("plot offered", h.ctx.get("id", "") == "aqua"); m._want("aqua"); await wait(0.8); check("needs a 重生 first", not Game.can_aqua()); await snap("aq_page0"); m.back(); await wait(0.5)
	Game.s.turns = 1; Game.s.money = 50000; m._want("aqua"); await wait(0.8); await snap("aq_page1"); m.book.built.emit(); await wait(2.4); check("built for 50000", Game.s.aqua and Game.s.money == 0); _face(World.at_aqua(Vector3(0.0, 0.4, -9.0)), World.at_aqua(Vector3(-0.6, 0, 0)), 0.02); await wait(1.0); await snap("aq_empty")
	for sp: String in ["bream", "sail", "eyeel", "lantern", "urchin", "barrel", "crab", "pelican", "scope"]: Game.add_fish(sp, 1.1, 50.0, 1 if sp == "bream" else 0)
	var n: int = Game.s.fish.size(); m._want("aqua"); await wait(0.7); m.book.go(1); await wait(0.6); await snap("aq_bag"); for i in 8: Game.tank_in(Game.s.fish[-1 - i % 2])
	check("eight inside, the ninth is refused", Game.s.tank.size() == 8 and not Game.tank_in(Game.s.fish[0]) and Game.s.fish.size() == n - 8); m.book.go(0); await wait(0.6); await snap("aq_tank"); m.back(); await wait(0.6); await snap("aq_full"); check("they swim in the world", m.world.tank.size() == 8); _face(World.at_aqua(Vector3(-1.4, 0.4, -5.6)), World.at_aqua(Vector3(-1.4, 0, 0)), 0.12); await wait(0.9); await snap("aq_close")
	var lo: Vector3 = World.TANK[0]; var hi: Vector3 = World.TANK[1]; check("nobody leaves the water", m.world.tank.all(func(o: Dictionary) -> bool: return o.n.position.x > lo.x and o.n.position.x < hi.x and o.n.position.y > lo.y - 0.1 and o.n.position.y < hi.y and o.n.position.z > lo.z and o.n.position.z < hi.z))
	Game.tank_out(Game.s.tank[0]); await wait(0.3); check("back into the sea", Game.s.tank.size() == 7 and m.world.tank.size() == 7); Game.s.clock = 21.5; _face(World.at_aqua(Vector3(0.6, 0.4, -10.5)), World.at_aqua(Vector3(0, 0, 0)), 0.02); await wait(1.2); await snap("aq_night"); Game.save_game(); Game.start(1); check("aquarium survives saving", Game.s.aqua and Game.s.tank.size() == 7 and typeof(Game.s.tank[0].id) == TYPE_INT)
func _home_choice() -> void: ## the two new houses, and moving back into an old one
	await _rich(1); var m: Variant = main(); Game.s.clock = 10.0; Game.s.house = 5; Game.s.home = 5; Game.changed.emit(); var f := (World.DOOR - World.HOUSE).normalized()
	for i in [6, 7]: Game.s.money = Db.HOUSES[i - 1].price; Game.s.mats = Db.HOUSES[i - 1].mats.duplicate(); check("house %d" % i, Game.build() and Game.s.house == i and Game.s.home == i and Game.s.money == 0); _face(World.HOUSE + f * 14.0 + Vector3(0, 0.6, 0), World.HOUSE, 0.10); await wait(1.7); await snap("h2_%d" % i)
	Game.s.clock = 21.0; await wait(1.3); await snap("h2_night"); check("eleven hearts", Game.max_hp() == 11); m._want("house"); await wait(0.8); await snap("h2_page"); m.book.pick(2); await wait(0.5); await snap("h2_old"); m.book._move(2); m.back(); await wait(1.6); check("an old house again, hearts stay", Game.s.home == 2 and Game.s.house == 7 and Game.max_hp() == 11 and m.world._built == 2); await snap("h2_back"); _face(World.DOOR + f * 0.6 + Vector3(0, 0.3, 0), World.HOUSE); await wait(0.6); check("door reachable", main().hud.ctx.get("text", "") == "回家")
func _dead() -> void: ## 死音盲區 from above
	await _rich(1); var m: Variant = main(); var p: Player = m.player; Game.s.clock = 12.0; await _at(0, 2284, 12); p.boat.yaw = PI; p.yaw = PI; await wait(1.5); await snap("de_edge"); touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(2.4); check("crossing into layer 4", m.world.layer == 3); await snap("de_banner"); touch(0, Vector2(250, 800), false)
	await _at(0, 2760, 12); p.boat.yaw = PI; p.yaw = PI; await wait(5.0); await snap("de_day"); check("no music from above", Sfx.track() == "dead"); check("flat sea", absf(Sea.height(0, 2760)) < 0.25); Game.s.clock = 18.2; await wait(1.5); await snap("de_dusk"); Game.s.clock = 23.0; await wait(1.5); await snap("de_night"); p.fishing.lure.next = 0.0; await wait(0.6); check("nobody calls out here", p.fishing.lure.state == "none")
	Game.s.clock = 12.0; _strong(180); await tap(m.hud.b_fish.center()); check("bite", await _until(p, "bite", 14.0)); p.fishing.sp = "eyeel"; p.fishing.mut = 0; await tap(m.hud.b_fish.center()); await wait(0.6); await snap("de_fight"); await _pull(func() -> Variant: return p.fishing, m.hud, true, "de"); await wait(1.7); check("landed", m.catching != null and Game.s.best.has("eyeel")); await wait(0.5); await snap("de_catch"); if m.catching: m.back()
	await wait(0.6); p.boat.position = Vector3(0, 0, Sea.EDGE - 4.0); p.boat.vel = p.boat.fwd() * 12.0; await wait(1.0); check("chart edge holds", Vector2(p.boat.position.x, p.boat.position.z).length() < Sea.EDGE + 2.0)
func _l4_dive() -> void: ## 死音盲區 from inside; --part=a|b|items
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 12.0; _strong(180); var part: String = args.get("part", "a")
	if part != "items":
		for q: Array in ([[2420, 1900.0, "swallower"], [2500, 1960.0, "eyeel"], [2700, 2150.0, "barrel"], [2700, 2150.0, "urchin"]] if part == "a" else [[2800, 2250.0, "sail"], [2900, 2350.0, "pelican"], [2900, 2350.0, "loosejaw"], [2950, 2400.0, "scope"]]):
			await _at(0, q[0], 9); var dv := await _down(10, q[1]); if dv == null: check("dive", false); continue
			p.pitch = -0.08; await wait(1.4); if q[2] in ["swallower", "sail"]: await snap("l4_at%d" % int(q[1]))
			print("TEST INFO at ", int(dv.depth()), " fish ", dv.fishes.map(func(x: Dictionary) -> String: return x.sp)); var o := _put_fish(dv, q[2], Vector3(0.5, 0.6, -8.5)); await _aim_at(dv, o); await wait(0.6); await snap("l4_" + q[2]); dv.surface(); await wait(1.3)
		return
	await _at(-60, 190, 2); var dv := await _down(-1, 6.0); check("diver down", dv != null); for o in dv.items: o.n.queue_free()
	dv.items.clear(); dv._inext = 99.0; var f := -(Basis(Vector3.UP, p.yaw).z); var a := dv.put_item("junk:can", dv.pos + f * 5.0); await wait(0.5); await snap("it_can"); var n0: int = Game.s.junk.get("can", 0); dv.pos = a.pos + f * -1.2; await wait(0.5); check("swimming up picks it up", Game.s.junk.get("can", 0) == n0 + 1 and dv.items.is_empty()); await snap("it_got")
	var b := dv.put_item("junk:drift", dv.pos + f * 8.0 + Vector3(0, 0.6, 0)); await wait(0.2); await _aim_at(dv, b); check("harpoon sees it", dv.aim.get("sp", "") == "junk:drift"); await snap("it_aim"); await tap(h.b_fish.center()); await wait(0.9); check("harpoon fetches it", Game.s.junk.get("drift", 0) >= 1 and dv.state == "idle")
	dv.put_item("chest:1", dv.pos + f * 1.0); await wait(0.5); check("chest opens", m.catching != null and Game.s.chests >= 1); await wait(2.2); await snap("it_chest"); if m.catching: m.catching._b2()
	await wait(1.0); dv.surface(); await wait(1.4); await _at(0, 2700, 9); dv = await _down(10, 2200.0); for o in dv.items: o.n.queue_free()
	dv.items.clear(); dv._inext = 99.0; f = -(Basis(Vector3.UP, p.yaw).z); var rt := f.cross(Vector3.UP); for k in 3: dv.put_item("junk:eye", dv.pos + f * (9.0 + k) + rt * (k * 2.6 - 2.6) + Vector3(0, 0.8 - k * 0.5, 0))
	await wait(2.2); await snap("it_eyes"); check("they look back", dv.items.all(func(o: Dictionary) -> bool: return (-o.n.global_basis.z.normalized()).dot((p.cam.global_position - o.pos).normalized()) > 0.9)); dv.pos = dv.items[1].pos; await wait(0.5); check("an eyeball in the bag", Game.s.junk.get("eye", 0) >= 1); dv._inext = 0.0; await wait(9.0); check("things keep drifting past", dv.items.size() + Game.s.junk.values().size() > 2); print("TEST INFO items ", dv.items.map(func(o: Dictionary) -> String: return o.sp)); await snap("it_drift")
func _rules_140() -> void: ## the two photos for 1.4.0: guild, 重生, stars, strays, houses, layer 4
	Game.start(2); Game.s.lv = 50; var g := Game.s; check("star rings may go through the lightning", Db.STAR_LV == [0, 3, 5, 10]); g.rings = [_mk(1, 1, 1), _mk(1, 2, 2), _mk(1, 3, 3), _mk(1, 4)]; check("three white star rings, not the plain one", Game.trial_rings().map(func(r: Dictionary) -> int: return r.id) == [1, 2, 3])
	Game.trial_win(Game.ring(1)); check("one star +3", g.lv == 53); Game.trial_win(Game.ring(2)); check("two stars +5", g.lv == 58); Game.trial_win(Game.ring(3)); check("three stars +10", g.lv == 68); check("only once each", Game.trial_rings().is_empty()); g.rings = [_mk(4, 9)]; g.passed = []; Game.trial_win(Game.ring(9)); check("colour as before: 68 + 45", g.lv == 113); g.rings = [_mk(4, 10, 1)]; check("the star of a black ring counts alone now", Game.trial_gain(Game.ring(10)) == 3); check("stars hit harder", Db.storm(1, 50, 3) > Db.storm(1, 50, 1)); g.passed = []; check("both at once", Game.trial_gain(Game.ring(10)) == 48)
	Game.save_game(); Game.start(2); g = Game.s; check("star list survives saving", g.starred.size() == 3 and "1-2" in g.starred)
	# guild
	check("nine ranks", Db.RANKS == ["F", "E", "D", "C", "B", "A", "S", "SS", "SSS"] and Db.JOBS.size() == 9 and Db.RANK_PAY.size() == 9); g.jobs = []; g.rank = 1; g.rank_n = 0; Game.new_board(); check("first job is the one on the sheet", g.board.size() == 4 and Db.job_text(g.board[0]) == "交出 2 個白環" and g.board[0].pay == 500)
	for r in range(1, 10):
		for i in 40: var q := Game.make_job(r); if q.pay < 100 or q.n < 1 or Db.job_text(q) == "" or (q.kind == "fish" and not Db.FISH.has(q.sp)): check("job of rank %d" % r, false)
	g.board = []; g.jobs = [{id = 900, kind = "fish", sp = "crab", n = 2, got = 0, pay = 700, rank = 1}, {id = 901, kind = "junk", n = 2, got = 0, pay = 500, rank = 1}, {id = 902, kind = "mut", n = 1, got = 0, pay = 500, rank = 1}]; g.board = [Game.make_job(1)]; check("three at most", not Game.take_job(g.board[0].id)); Game.add_fish("crab", 1.0, 12.0); Game.add_fish("shrimp", 1.0, 12.0); check("only the right fish counts", Game.job(900).got == 1 and Game.job(902).got == 0); Game.add_fish("crab", 1.0, 12.0, 1); check("a changed crab counts twice", Game.job_ready(Game.job(900)) and Game.job_ready(Game.job(902))); Game.add_junk("can"); check("one tin is not two", Game.finish_job(901).is_empty()); Game.add_junk("boot")
	var mo: int = g.money; for id: int in [900, 901, 902]: Game.finish_job(id)
	check("paid three times and one rank up", g.money == mo + 1700 and g.rank == 2 and g.rank_n == 0 and g.jobs.is_empty()); Game.save_game(); Game.start(2); g = Game.s; check("board survives saving", g.rank == 2 and typeof(g.board[0].n) == TYPE_INT and typeof(g.board[0].id) == TYPE_INT); var old: Array = g.board.map(func(q: Dictionary) -> int: return q.id); g.clock = 5.99; for i in 4: Game.tick_clock(0.5)
	check("new jobs at dawn", g.board.size() == 6 and g.board.all(func(q: Dictionary) -> bool: return q.id not in old))
	# 重生
	g.lv = 199; check("199 is not enough", not Game.can_reborn() and not Game.rebirth()); g.lv = 256; g.money = 5; g.starred = ["1-1"]; check("256 -> 1轉 56", Game.rebirth() and g.turns == 1 and g.lv == 56 and Game.lv_text() == "1轉 LV 56" and g.reborn.size() == 1 and g.starred.is_empty()); g.lv = 249; check("the second time takes 250", not Game.can_reborn() and not Game.rebirth()); g.lv = 250; Game.rebirth(); check("never below LV 1", g.lv == 1 and g.turns == 2); g.lv = 305; Game.rebirth(); check("the third 300, and so on", g.lv == 5 and g.turns == 3 and Game.reborn_need() == 350)
	# strays, layer 4, tools
	check("layer 4", Db.LAYERS.size() == 5 and Db.layer_of(1800) == 3 and Db.LAYERS[3].short == "死音盲區" and absf(Sea.depth(0, Sea.TIDE) - 1800.0) < 1.0 and absf(Sea.depth(0, Sea.DEAD) - 3200.0) < 1.0); _rules_160(); var four := Db.FISH_ORDER.filter(func(s: String) -> bool: return Db.FISH[s].layer == 4); check("four gold, four blue-gold", four.map(func(s: String) -> String: return Db.FISH[s].name) == ["黑叉齒魚", "深海眼蝰鰻", "巨型海膽", "太平洋桶眼魚", "深海旗魚", "寬咽魚", "黑柔骨魚", "望遠鏡魚"] and four.slice(0, 4).all(func(s: String) -> bool: return Db.FISH[s].ring == 6) and four.slice(4).all(func(s: String) -> bool: return Db.FISH[s].ring == 7))
	for d in range(1800, 3200, 20): if Db.species(d).is_empty(): check("somebody lives at %d" % d, false)
	check("white water: only yellow strays", Db.cross(50, true).all(func(s: String) -> bool: return Db.FISH[s].ring == 2) and Db.cross(50, false).is_empty()); check("deep water: one colour down", Db.cross(3150, false).all(func(s: String) -> bool: return Db.FISH[s].ring == 5) and not Db.cross(3150, false).is_empty()); var up := 0; var dn := 0; for i in 20000: var s := Db.pick_cross(1200.0); if s != "": up += 1 if Db.FISH[s].ring > 4 else 0; dn += 1 if Db.FISH[s].ring < 4 else 0
	check("strays are rare", up > 450 and up < 950 and dn > 850 and dn < 1550); print("TEST INFO strays of 20000: up ", up, " down ", dn); check("eyeballs only in layer 4", range(400).all(func(_i: int) -> bool: return Db.pick_junk(3) != "eye") and range(400).any(func(_i: int) -> bool: return Db.pick_junk(4) == "eye"))
	for k: String in ["rod", "boat", "sub", "spear"]: var T := Db.table(k); for i in range(1, T.size()): if T[i].price <= T[i - 1].price: check("%s %d costs more" % [k, i], false)
	check("more tools", Db.RODS.size() == 10 and Db.SPEARS.size() == 8 and Db.BOATS.size() == 13 and Db.SUBS.size() == 13); check("a boat for the far sea", Db.BOATS[11].range < Sea.EDGE and Db.BOATS[12].range > Sea.EDGE)
	# a save from 1.3.0
	var o := {v = 4, lv = 90, xp = 10, seen = {}, money = 7, rods = [0, 3], rod = 3, boats = [0, 9], boat = 9, gear = {mask = true}, fish = [], rings = [{id = 2, sp = "ghost", g = 5, st = 0, q = 1.0}], equip = [], uid = 9, caught = 9, best = {}, buff = {}, time = 60.0, step = 1, pos = [], stamp = 5.0, subs = [9], sub = 9, spears = [2], spear = 2, deepest = 900.0, house = 5, mats = {wood = 3}, junk = {}, passed = [2, 4], hp = 7, hearts = true, awake = 5.0, chests = 2, clock = 9.0, day = 4, stock = [], fruits = [1], trials = 2}
	o.stock.resize(15); o.stock.fill(0); o.fruits.resize(15); o.fruits.fill(1); Game._write(Game.path(3), o); Game.start(3); g = Game.s; check("1.3.0 save opens", g.house == 5 and g.home == 5 and g.turns == 0 and g.rank == 5 and g.board.size() == 6 and g.jobs.is_empty() and g.rod == 3 and g.boat == 9 and g.hp == 7 and g.fruits[14] == 1); Game.active = false
	_rules_150()
func _rules_150() -> void: ## the two photos for 1.5.0: units, prices, 重生, peaks, 人眼球
	check("money in English units", [0, 950, 999, 1000, 1250, 1255, 12345, 999999, 1000000, 4600000, 1000000000, 2500000000000, 1000000000000000, 9000000000000000000].map(func(n: int) -> String: return Db.cash(n)) == ["0", "950", "999", "1K", "1.25K", "1.25K", "12.3K", "999K", "1M", "4.6M", "1B", "2.5T", "1Qa", "9Qi"]); check("what is missing is rounded up", Db.cash(1251, true) == "1.26K" and Db.cash(1000, true) == "1K" and Db.cash(999999, true) == "1000K")
	check("dearest ship and fruit", Db.BOATS.back().price == 4600000 and Db.FRUITS.back().price == 6000000); var even := true
	for T: Array in [Db.RODS, Db.BOATS, Db.SUBS, Db.SPEARS, Db.FRUITS, Db.HOUSES, Db.GEAR]: for d: Dictionary in T: var x: int = d.price; while x >= 1000: even = even and x % 10 == 0; x /= 10
	check("prices can be shown exactly", even); check("START buys rod and boat", Db.START_MONEY >= Db.RODS[0].price + Db.BOATS[0].price)
	Game.erase(1); Game.start(1); var g := Game.s; g.rings = [_mk(6, 1), _mk(6, 2), _mk(6, 3), _mk(6, 4), _mk(6, 5), _mk(6, 6), _mk(1, 7), _mk(5, 8), _mk(5, 9)]; check("six gold, one white, two red are 47", Game.ring_score() == 47); g.money = 9000; g.lv = 210; g.turns = 0; g.caught = 12; Game.note_peak(); check("peaks", g.peak == {money = 9000, ring = 47, lv = 210, fish = 12}); Game.rebirth(); Game.note_peak(); check("peaks stay after 重生, 1轉 is 1000", g.peak == {money = 9000, ring = 47, lv = 1010, fish = 12} and g.money == 0)
	Game.add_junk("eye"); Game.add_junk("eye"); Game.add_junk("can"); check("eyes are not taken apart", Game.break_junk("eye").is_empty() and Game.break_all() == {iron = 3} and g.junk == {eye = 2}); Game.save_game(); Game.start(1); check("peaks and eyes survive saving", Game.s.peak == {money = 9000, ring = 47, lv = 1010, fish = 12} and typeof(Game.s.peak.ring) == TYPE_INT and Game.s.junk == {eye = 2}); Game.active = false
func _net() -> void: ## names, cloud save, 排行榜 and 公告 against `node server/local.mjs`; --api=http://127.0.0.1:8787
	var m: Variant = main(); await wait(0.5); await m.show_title(); await wait(0.6); check("server answers", Net.online); await wait(0.5); check("公告 first", m.book is Online.News); await snap("n_news"); var nb: Variant = m.book; nb.mode = "code"; nb.refresh(); await wait(0.4); await snap("n_code"); await nb._code("wrong"); check("wrong code", nb.mode == "code" and nb.msg == "密碼不對"); await nb._code("localtest"); check("right code", nb.mode == "edit"); nb.edit.text = "測試公告\n第二行"; await wait(0.3); await snap("n_edit"); await nb._post(); check("new 公告", Net.news_text() == "測試公告\n第二行" and nb.mode == ""); await snap("n_news2"); m.back(); await wait(0.5)
	await snap("n_title"); m._title_pick("start"); await wait(0.6); check("asked for a name", m.book is Online.Name and m.book.first); var b: Variant = m.book; await snap("n_name"); b._n = "屁恩"; b._p = "123"; await b._send(); check("short password", b.msg != "" and m.book == b); await wait(0.2); await snap("n_short"); b._p = "1234"; var t0 := Time.get_ticks_msec(); b._send(); await frames(3); await snap("n_busy"); while m.hud == null or m.busy: await wait(0.1)
	print("TEST INFO name to island ", Time.get_ticks_msec() - t0, " ms"); check("named and in the game", Net.my_name() == "屁恩" and Net.me.rev == 1 and Game.active); Game.s.lv = 205; Game.s.money = 123456789; Game.s.rings = [_mk(6, 90), _mk(5, 91)]; Game.add_fish("crab", 1.0, 12.0); check("upload", await Net.push() == "" and Net.me.rev == 2); await wait(0.5); m.player.pitch = -0.15; await wait(4.6); check("name over the head", m.player.tag.visible and m.player.tag.text == "205LV　屁恩"); await snap("n_tag")
	Game.rebirth(); await Net.push(); check("first badge", Net.badge() == 1 and m.player.tag.text == "1轉 5LV　首航清算　屁恩"); await wait(0.5); await snap("n_tag2"); Game.s.money = 777; await Net.push(); await m.show_title(); await wait(0.8); check("公告 every time", m.book is Online.News); m.back(); await wait(0.5); Net.told = true; await snap("n_title2"); m._title_pick("settings"); await wait(0.7); await snap("n_set"); m.back(); await wait(0.5)
	var W := HTTPRequest.new(); add_child(W); var go := func(u: String) -> void: W.request(Net.base + "/local/" + u); await W.request_completed
	await go.call("seed"); m._title_pick("board"); await wait(1.2); await snap("n_money"); var k: Variant = m.book; check("board of money", k.data.money.ok and k.data.money.me.v == 123456789 and k.data.money.me.rank == 1); for i in [1, 2, 3]: k.go(i); await wait(0.9); await snap("n_" + Db.BOARDS[i][0])
	check("own place", k.data.lv.me.v == 1005 and k.data.fish.me.v == 1 and k.data.ring.me.v == 11); await go.call("week"); m.back(); await wait(0.5)
	# another tablet: slot 2 signs in with the same name after slot 1 is gone
	var mine := FileAccess.get_file_as_string(Net.path(1)); var save1 := FileAccess.get_file_as_string(Game.path(1)); DirAccess.remove_absolute(Net.path(1)); Net.load_slot(2); check("wrong password", await Net.login("屁恩", "9999") == "密碼不對" and await Net.login("沒有人", "9999") != ""); check("log in on another tablet", await Net.login("屁恩", "1234") == "" and Net.slot == 2 and Net.badge() == 1); Net.asked = true
	await m._go(2); while m.hud == null or m.busy: await wait(0.1)
	check("its progress is there", Game.s.turns == 1 and Game.s.money >= 777 and Game.s.lv >= 5 and Game.s.rings.is_empty() and Game.slot == 2); var g := Game.s; print("TEST INFO after prizes ", Game.s.money, " xp ", Game.s.xp, " lv ", Game.s.lv); await wait(4.2); await snap("n_won"); check("prizes of the week", g.got.size() >= 1 and g.money > 777); var n: int = g.money; await Net.push(); check("paid once", g.money == n and g.got.is_empty()); Game.s.money = 888; check("goes on here", await Net.push() == "")
	await m.show_title(); await wait(0.5); FileAccess.open(Net.path(1), FileAccess.WRITE).store_string(mine); var o: Dictionary = JSON.parse_string(save1); o.money = 555; o.stamp += 60.0; Game._write(Game.path(1), o); m._go(1); await wait(0.5); while m.busy: await wait(0.1)
	await wait(0.5); check("two saves: asked", m.book is Online.Choose and not Game.active); await snap("n_choose"); m.back(); await wait(0.8); check("back to the title", m.title != null and m.hud == null and not m.busy); m._go(1); await wait(0.5); while m.busy: await wait(0.1)
	await wait(0.4); m.book._take("cloud"); await wait(0.2); await snap("n_choose2"); m.book._take("cloud"); while m.hud == null or m.busy: await wait(0.1)
	check("cloud taken", Game.s.money == 888 and Game.slot == 1 and not Net.other and FileAccess.file_exists(Game.path(1) + ".bak")); Game.s.money = 999; check("and goes on", await Net.push() == "")
	# the second tablet is behind now but changed nothing: it follows without a question
	await m.show_title(); await wait(0.4); await m._go(2); while m.hud == null or m.busy: await wait(0.1)
	check("follows quietly", Game.s.money == 999 and Game.slot == 2); await go.call("down"); Game.s.money = 1500; check("no network", await Net.push() == "net" and Game.s.money == 1500); await m.show_title(); await wait(0.4); await m._go(2); while m.hud == null or m.busy: await wait(0.1)
	check("plays without network", Game.active and Game.s.money == 1500); await wait(0.5); await snap("n_offline"); await m.show_title(); await wait(0.5); m._title_pick("board"); await wait(0.8); await snap("n_noboard"); check("board says so", not m.book.data.money.ok); await go.call("up"); await m.book._load(true); await wait(0.3); check("and comes back", m.book.data.money.ok); m.back(); await wait(0.5)
	await m._go(2); while m.hud == null or m.busy: await wait(0.1)
	check("catches up", not Net.other and int(Net.me.rev) > 0 and absf(float(Net.me.stamp) - float(Game.s.stamp)) < 1.5); var rv: int = Net.me.rev; Game.s.money = 1590; Net.farewell(); await wait(1.0); Game.s.money = 1595; check("upload while leaving, then on again", await Net.push() == "" and int(Net.me.rev) == rv + 2 and not Net.other); await go.call("lose"); Game.s.money = 1600; check("answer lost", await Net.push() == "net"); await go.call("down"); Game.s.money = 1650; check("and then no network", await Net.push() == "net"); await go.call("up"); Game.s.money = 1700; check("no false alarm", await Net.push() == "" and not Net.other and await Net.push() == ""); check("new password", await Net.password("abcd") == "" and await Net.push() == ""); await m.show_title(); await wait(0.5); await m._go(1); while m.hud == null or m.busy: await wait(0.1)
	check("old sign-in is over, game goes on", not Net.named() and Game.active); await m.show_title(); await wait(0.4); Net.load_slot(2); check("rename", await Net.rename("屁恩二世") == "" and Net.my_name() == "屁恩二世" and await Net.rename("玩家1") != ""); m._title_pick("save"); await wait(0.6); await snap("n_saves")
func _live() -> void: ## the real server with a throw-away name; --api=https://…, remove 測試… from the database afterwards
	await Net.fetch_news(); check("server answers", Net.online); var n := "測試" + str(randi() % 100000); var t0 := Time.get_ticks_msec(); check("name", await Net.register(n, "abcd1234") == ""); print("TEST INFO register ", Time.get_ticks_msec() - t0, " ms"); await main().enter(1); while main().busy: await wait(0.1)
	t0 = Time.get_ticks_msec(); check("upload", await Net.push() == "" and int(Net.me.rev) >= 1); print("TEST INFO upload ", Time.get_ticks_msec() - t0, " ms, save ", Net._pack().length()); await main().show_title(); await wait(0.5); DirAccess.remove_absolute(Net.path(1)); Net.load_slot(2); t0 = Time.get_ticks_msec(); check("log in", await Net.login(n, "abcd1234") == "" and not Game.slot_info(Net.slot).is_empty()); print("TEST INFO log in ", Time.get_ticks_msec() - t0, " ms"); var d := await Net.api("/v1/board?k=lv", null, true); print("TEST INFO board ", str(d).left(600)); check("board", d.ok and d.me is Dictionary)
func _tide_perf() -> void: ## frame cost of the new places at the tablet's middle tier
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var root := get_tree().root; RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true); await _rich(1); var p: Player = main().player; Quality.set_tier(1); root.scaling_3d_scale = sqrt(Quality.TARGET_PX[1] / float(root.size.x * root.size.y)); Game.s.clock = 12.0
	p.position = Vector3(0.5, 1.3, 40.0); p.yaw = 0.0; await _ms("shore"); p.position = World.DOOR + Vector3(6, 0.6, 2.4); p.yaw = 1.2; await wait(0.4); await _ms("empty plot"); Game.s.house = 5; Game.changed.emit(); await wait(1.2); await _ms("house 5"); Game.s.clock = 22.0; await wait(1.0); await _ms("house 5 at night"); Game.s.clock = 12.0
	await _at(0, 900, 9); await wait(1.0); await _ms("layer 2 sea"); await _at(0, 2060, 9); await wait(4.0); await _ms("layer 3 sea"); await _at(0, 2760, 9); await wait(4.0); await _ms("layer 4 sea"); for q: Array in [[1480, 960.0, "layer 2 dive"], [2230, 1700.0, "layer 3 dive"], [2900, 2350.0, "layer 4 dive"]]: await _at(0, q[0], 9); var dv := await _down(9, q[1]); await wait(0.8); await _ms(q[2]); dv.surface(); await wait(1.3)
func _nfish() -> void: ## fishing, sailing and diving at night
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 22.0; await _at(-60, 190, 2); await wait(3.5); await snap("nf_boat"); await tap(h.b_fish.center()); check("bite at night", await _until(p, "bite")); await snap("nf_bite"); await tap(h.b_fish.center()); await wait(0.8); await snap("nf_fight"); p.fishing._reset()
	await _at(40, 760, 9); await wait(3.0); await snap("nf_far"); Game.s.clock = 5.97; var d0: int = Game.s.day; await wait(4.0); check("dawn arrives while playing", Game.s.day == d0 + 1); await snap("nf_dawn")
	Game.s.clock = 22.0; await _at(-60, 190, 2); await tap(h.b_dive.center()); await wait(2.5); check("night dive", p.dive != null); await snap("nf_dive")
func _home_play() -> void: ## 回島 from the open sea and from under water
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; await _at(0, 900, 9); check("home button offered at sea", h.b_home.visible); Game.s.clock = 21.0; await wait(1.0); await snap("ho_sea"); await tap(h.b_home.center()); await wait(0.6); check("one tap only asks", p.aboard); await snap("ho_ask"); await tap(h.b_home.center()); await wait(2.4)
	check("back on the pier", not p.aboard and absf(p.position.x - 0.2) < 0.5 and p.position.y > 0.9 and p.position.z > World.DOCK_Z + 1.0 and p.position.z < World.DOCK_Z + 16.0); check("boat moored too", p.boat.position.distance_to(World.MOOR) < 12.0); check("button gone ashore", not h.b_home.visible); await wait(1.2); await snap("ho_pier"); check("can walk again", p.is_on_floor())
	await _at(0, 700, 5); check("offered again", h.b_home.visible); var dv := await _down(4, 300.0); check("diving", dv != null and h.b_home.visible); await tap(h.b_home.center()); await wait(0.3); await tap(h.b_home.center()); await wait(2.6); check("home from the submarine", p.dive == null and not p.aboard and p.position.z < 60.0 and not m.world.under and p.rig.visible); await wait(0.6); await snap("ho_dive"); check("sea still there", m.world.ocean.visible)
func _pages() -> void: ## every page touched by 1.2.0
	await _rich(1); var m: Variant = main(); Game.s.lv = 4; Game.s.equip = []; Game.s.rings = [_mk(2, 901), _mk(3, 902, 1), _mk(1, 903, 2), _mk(1, 904)]; for i in 15: Game.s.fruits[i] = [2, 0, 1][i % 3]; Game.see("fruit", i)
	Game.s.stock = [3, 2, 0, 1, 2, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1]; m._want("shop"); await wait(0.6); m.book.go(4); await wait(0.8); await snap("pg_shop"); m.book.pick("f14"); await wait(0.8); await snap("pg_shop15"); m.back(); await wait(0.5)
	m._want("bag"); await wait(0.6); m.book.go(1); m.book.pick(901); await wait(0.8); await snap("pg_ring"); m.book.go(3); await wait(0.8); await snap("pg_bagfruit"); m.back(); await wait(0.5); m._want("altar"); await wait(0.8); await snap("pg_altar"); m.book.go(1); await wait(0.8); await snap("pg_altar2"); m.back(); await wait(0.5); await m._pause(); await wait(0.6); await snap("pg_pause"); m.back(); await wait(0.5)
	Game.s.rings = [_mk(1, 903, 2)]; m._want("altar"); await wait(0.6); await snap("pg_altar0"); m.back(); await wait(0.5); m._want("pause"); await wait(0.5); m._pause_act("title"); await wait(2.4); for i in 15: Game.see("ring", i + 1)
	m._title_pick("codex"); await wait(0.8); m.book.pick(6); await wait(0.6); await snap("pg_codex6"); m.book.go(6); await wait(0.8); m.book.pick(13); await wait(0.6); await snap("pg_codexf")
func _trial_run(m: Variant, skill: String, tag: String) -> void: ## plays the lightning: perfect, good or none
	var tr: Trial = m.trial; await wait(1.0); await snap(tag + "_eat"); while tr.state == "eat": await frames(1)
	var shots := 0; var last := tr.struck; var want := {perfect = 0.03, good = 0.17}
	while is_instance_valid(tr) and tr.state == "storm":
		if want.has(skill):
			for b in tr.list: if b.j == "" and b.at - tr._T <= want[skill]: touch(0, Vector2(900, 500), true); touch(0, Vector2(900, 500), false); break
		if not tr.list.is_empty() and shots == 0 and tr.list[0].at - tr._T < 0.42: shots = 1; await snap(tag + "_ring")
		if tr.struck > last: last = tr.struck; if last in [1, 3]: await frames(2); await snap("%s_hit%d" % [tag, last])
		await frames(1)
	print("TEST INFO ", tag, " ", tr.state, " hp ", snappedf(tr.hp, 0.01), " ratio ", snappedf(tr.ratio, 0.01), " bolts ", tr.total)
func _trial_play() -> void: ## 渡劫 through the real pages and touches; --part=win|lose
	for i in 3: Game.erase(i + 1)
	Game.codex = Game.BLANK.duplicate(true); var m: Variant = main(); await m.enter(1); var h: Hud = m.hud; var p: Player = m.player; await wait(0.5); var part: String = args.get("part", "win"); Game.s.clock = float(args.get("clock", "14" if part == "win" else "22"))
	p.position = Vector3(17.2, 10.2, -20.2); p.yaw = 1.2; await wait(0.6); var u := 0.0; var g0 := Time.get_ticks_msec() # walk up the steps with the stick
	while u < 1.0 and Time.get_ticks_msec() - g0 < 12000:
		var q := World.path(u); if Vector2(p.position.x, p.position.z).distance_to(q) < 0.9: u += 0.06; continue
		var d := (q - Vector2(p.position.x, p.position.z)).normalized(); p.yaw = atan2(-d.x, -d.y); h._stick = 0; h._s0 = Vector2(250, 950); h._s1 = Vector2(250, 840); await frames(1)
	var g1 := Time.get_ticks_msec(); while p.position.distance_to(World.ALTAR) > 0.9 and Time.get_ticks_msec() - g1 < 4000: var d := (World.ALTAR - p.position); p.yaw = atan2(-d.x, -d.z); await frames(1)
	h._stick = -1; p.yaw = PI; p.pitch = -0.3; await wait(0.8); check("walked up to the altar", p.position.y > World.ALTAR.y + 0.1 and p.position.distance_to(World.ALTAR) < 2.5); print("TEST INFO climb ms ", g1 - g0, " at ", p.position); await snap("tr_top_" + part); check("渡劫 offered", h.ctx.get("id", "") == "altar"); await tap(h.pill.position + h.pill.size * 0.5); await wait(0.8); check("altar page", m.book is Books.Altar); check("nothing to do yet", m.book.items().is_empty()); m.back(); await wait(0.5)
	if part == "win":
		Game.s.lv = 4; Game.s.rings = [_mk(2, 901), _mk(1, 902)]; Game.s.equip = [902]; Game.s.fruits[1] = 1; Game.changed.emit(); m._want("altar"); await wait(0.6); m.book.go(1); await wait(0.3); m.book._eat(901, 1); check("asks first", m.trial == null and Game.s.fruits[1] == 1); m.book._eat(901, 1); await wait(1.0); check("trial runs", m.trial != null and Game.s.fruits[1] == 0)
		await _trial_run(m, "good", "tw"); check("good taps win", m.trial.state == "win"); await wait(1.0); await snap("tw_win1"); await wait(1.7); await snap("tw_win2"); check("LV 4 becomes 10 and the ring is on", Game.s.lv == 10 and 901 in Game.s.equip); m.back(); check("back does nothing here", m.trial != null); await wait(0.6); await tap(Vector2(900, 500)); await wait(1.6); check("back on the island", m.trial == null and h.visible and not Game.hold and p.trial == null and m.world.storm < 0.01); await snap("tw_after"); var y0 := p.position.z; touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(0.6); touch(0, Vector2(250, 800), false); check("walks on", absf(p.position.z - y0) > 0.5)
	else:
		Game.s.lv = 11; Game.s.rings = [_mk(3, 901)]; for i in 5: Game.s.rings.append(_mk(1 + i % 2, 910 + i, i % 3))
		Game.s.equip = [910, 911, 912, 913, 914]; Game.s.fruits[0] = 1; Game.changed.emit(); m._trial(901, 0); await wait(1.0); await _trial_run(m, "none", "tl"); check("no taps lose", m.trial.state == "lose"); await wait(1.5); await snap("tl_lose1"); await wait(1.4); await snap("tl_lose2"); check("half of six rings gone", Game.s.rings.size() == 3 and Game.s.lv == 11); await wait(1.0); await tap(Vector2(900, 500)); await wait(1.4); check("back on the island", m.trial == null and h.visible); await snap("tl_after")
func _boats() -> void: ## every hull: sailing and working at the rail; --k=3,4,5
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player
	for ks: String in args.get("k", "0,1,2,3,4,5,6,7,8,9").split(","):
		var k := int(ks); await _at(-60, 200 + k * 30, k); p.boat.yaw = 2.4; p.yaw = 2.4; touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(262, 800)); await wait(2.2); await snap("b_sail%d" % (k + 1)); touch(0, Vector2(262, 800), false); p.boat.vel = Vector3.ZERO; p.yaw = p.boat.yaw + 1.2; await tap(h.b_fish.center()); await wait(2.4); await snap("b_fish%d" % (k + 1)); check("fishing from boat %d" % (k + 1), p.fishing.state in ["wait", "bite"]); p.fishing._reset(); await wait(0.2)
	p.boat.position = Vector3(0, 0, 60); p.act("leave"); await wait(0.4); p.boat.moor(); await wait(0.6); await snap("b_moor"); check("largest boat moors clear of the pier", absf(p.boat.position.x) > 3.0)
func _dread() -> void: ## 複眼烏賊, 擬態章魚, 蒼白潛水員魚
	await _rich(1); var m: Variant = main(); var p: Player = m.player; await _at(0, 1480, 9); var dv := await _down(9, 950.0); p.pitch = -0.05
	for o in dv.fishes: o.n.queue_free()
	dv.fishes.clear(); var put := func(s: String, off: Vector3) -> Dictionary:
		for t in 4000:
			var c: int = dv.fishes.size(); dv._spawn(); if dv.fishes.size() > c:
				var o: Dictionary = dv.fishes[-1]; if o.sp == s: o.pos = dv.pos + Basis(Vector3.UP, p.yaw) * off; return o
				o.n.queue_free(); dv.fishes.remove_at(dv.fishes.size() - 1)
		return {}
	var q: Dictionary = put.call("cuttle", Vector3(2.5, 1.8, -9)); check("cuttle placed", not q.is_empty()); await wait(0.1); dv._ink(q.pos); await wait(1.4); await snap("h_ink"); m.hud.ink(); await wait(0.7); await snap("h_inkface"); await wait(1.6)
	for o in dv.fishes: o.n.queue_free()
	dv.fishes.clear(); q = put.call("diver", Vector3(1.5, 2.0, -11)); check("diver placed", not q.is_empty()); await wait(0.6); await snap("h_diver"); if q.is_empty(): return
	var d0: float = q.pos.distance_to(dv.pos); await wait(1.5); check("it waits while watched", q.pos.distance_to(dv.pos) > d0 - 1.0); p.yaw += PI; await wait(1.6); check("it comes closer unseen", q.pos.distance_to(dv.pos) < d0 - 1.5); var pr := dv.press
	for i in 900:
		if q not in dv.fishes: break
		await frames(1)
	check("touch raises the pressure", dv.press > pr + 0.1); await snap("h_touch"); await wait(1.0)
	for o in dv.fishes: o.n.queue_free()
	dv.fishes.clear()
	dv.pos.y = Sea.floor_y(dv.pos.x, dv.pos.z) + 4.5; dv._snap = true; await wait(0.3); q = put.call("mimic", Vector3(1.0, -2.5, -11)); if q.is_empty(): check("mimic placed", false); return
	var look := func() -> void: var v: Vector3 = q.pos - p.cam.global_position; p.yaw = atan2(-v.x, -v.z); p.pitch = asin(v.normalized().y)
	for i in 40: look.call(); await frames(1)
	await snap("h_mimic1"); check("disguised as a rock", q.camo > 0.9); q.flee = 0.5; var t1 := Time.get_ticks_msec(); while Time.get_ticks_msec() - t1 < 1000: look.call(); await frames(1)
	await snap("h_mimic2"); check("disguise drops", q.camo < 0.1)

func _dive_perf() -> void: ## cost of the water scene against the island
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var root := get_tree().root; RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true); await _rich(1); var p: Player = main().player; print("PERF root ", root.size)
	var set_t := func(t: int) -> void: Quality.set_tier(t); root.scaling_3d_scale = sqrt(Quality.TARGET_PX[t] / float(root.size.x * root.size.y))
	set_t.call(1); p.position = Vector3(0.5, 1.3, 40.0); p.yaw = 0.0; await _ms("shore"); await _at(-60, 200, 9); await _ms("mother ship"); await _at(-60, 900, 9); await _ms("far sea")
	for q: Array in [["reef", 70, 95, -1, 14.0], ["mid", 0, 320, -1, 60.0], ["sub floor", 0, 1200, 5, 780.0], ["sub10", 0, 1480, 9, 975.0]]:
		for t: int in ([0, 1, 2] if q[0] in ["reef", "sub10"] else [1]):
			set_t.call(t); await _at(q[1], q[2], 9); var dv := await _down(q[3], q[4]); await wait(0.6); await _ms("%s tier%d" % [q[0], t])
			if t == 1 and q[0] == "reef":
				dv.beds.visible = false; await _ms("  no beds"); dv.beds.visible = true; dv.ground.visible = false; await _ms("  no ground"); dv.ground.visible = true
			dv.surface(); await wait(1.3)

func _floor() -> void: ## bottom dwellers close up
	await _rich(1); var p: Player = main().player; await _at(60, 75, 2); var dv := await _down(-1, 10.5)
	for sp: String in ["crab", "shrimp", "flounder", "mimic"]:
		for o in dv.fishes: o.n.queue_free()
		dv.fishes.clear(); var n := Fishing.fish_model(sp); dv.add_child(n); var o := {n = n, m = n.get_meta("mat"), sp = sp, f = Db.FISH[sp], u = 0.5, q = 1.0, cm = 10.0, sc = Db.FISH[sp].show * 1.25, pos = dv.pos + Vector3(-sin(p.yaw), 0, -cos(p.yaw)) * 3.6, dir = Vector3(cos(p.yaw), 0, -sin(p.yaw)), want = Vector3(cos(p.yaw), 0, -sin(p.yaw)), turn = 9.0, flee = 0.0, ph = 0.0, lead = {}, off = Vector3.ZERO, camo = 0.0, seen = 0.0}
		dv.fishes.append(o); await frames(20); await wait(1.5); dv.body.visible = false; for i in 40: var v: Vector3 = o.n.global_position - p.cam.global_position; p.yaw = atan2(-v.x, -v.z); p.pitch = asin(v.normalized().y); await frames(1)
		print("TEST INFO ", sp, " pos ", o.pos, " node ", n.global_position, " floor ", Sea.floor_y(o.pos.x, o.pos.z), " vis ", n.is_visible_in_tree()); await snap("fl_" + sp)

func _touch_loss() -> void: ## fingers whose "up" never arrives
	await _rich(1); var p: Player = main().player; var h: Hud = main().hud; p.position = Vector3(0.5, 1.3, 40.0); await wait(0.5); var a := Vector2(250, 950); var pit := p.pitch
	touch(0, a, true); await frames(3); touch(0, a, true); await frames(3); check("second press takes over the stick", h._stick == 0); drag(0, a, Vector2(250, 800)); await wait(0.6); check("stick still steers", h.stick().length() > 0.8 and is_equal_approx(p.pitch, pit)); touch(0, Vector2(250, 800), false); await frames(3); check("stick released", h._stick == -1 and h.stick() == Vector2.ZERO)
	touch(0, a, true); await frames(3); h.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT); check("leaving the app frees the stick", h._stick == -1 and h._touch.is_empty()); touch(0, a, false); await frames(3)
	var run := p.run; touch(1, h.b_run.center(), true); await frames(3); var e := InputEventScreenTouch.new(); e.index = 1; e.canceled = true; e.position = get_viewport().get_screen_transform() * h.b_run.center(); Input.parse_input_event(e); await frames(3); check("cancelled touch presses nothing", p.run == run and not h.b_run.held)
	touch(0, a, true); await frames(3); touch(1, Vector2(1400, 500), true); await frames(3); drag(1, Vector2(1400, 500), Vector2(1300, 500)); drag(0, a, Vector2(250, 800)); await wait(0.3); check("two fingers: walk and look", h.stick().length() > 0.8 and h._touch.get(1) == "look"); touch(1, Vector2(1300, 500), true); await frames(3); check("lost look finger keeps the stick", h._stick == 0); touch(0, Vector2(250, 800), false); touch(1, Vector2(1300, 500), false); await frames(3); check("all released", h._stick == -1 and h._touch.is_empty())

func _version() -> void: ## the number players read out must be the one Android shows
	var m: Variant = main(); var v := str(ProjectSettings.get_setting("application/config/version")); var ex := FileAccess.get_file_as_string("res://export_presets.cfg"); check("Android shows the same version", v != "" and ex.contains('version/name="%s"' % v))
	var seen := func() -> int: return m.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree() and l.text == "版本 " + v).size()
	m.show_title(); await wait(2.6); check("version on the title", seen.call() == 1); await snap("v_title"); m.title.chosen.emit("settings"); await wait(1.0); check("version in settings", seen.call() == 2); await snap("v_settings"); m.book.close(); await wait(0.6)
	await _rich(1); await wait(4.0); m.hud.want.emit("pause"); await wait(1.0); check("version on the pause page", m.book is Books.Pause and m.book.in_game and seen.call() == 1); await snap("v_pause")

# ---- 1.6.0
func _toll() -> void: ## 沉鐘海溝 from above: crossing, a merchant, a tower, the bell and who it wakes. --part=look|play
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; var tr: Trench = m.world.trench; Game.s.clock = 12.0
	if args.get("part", "look") == "look":
		await _at(0, 3684, 12); p.boat.yaw = PI; p.yaw = PI; await wait(1.5); touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(2.6); check("crossing into layer 5", m.world.layer == 4); await snap("to_banner"); touch(0, Vector2(250, 800), false)
		var q := Trench.seller_at(11); await _at(q.x - 14.0, q.z - 16.0, 12); var d := q - p.boat.position; p.boat.yaw = atan2(-d.x, -d.z); p.yaw = p.boat.yaw; await wait(5.0); await snap("to_seller"); check("a merchant is there", tr.live.has("m11")); check("music of the trench", Sfx.track() == "toll"); Game.s.clock = 22.5; await wait(1.5); await snap("to_seller_n"); Game.s.clock = 18.3; await wait(1.2); await snap("to_seller_d"); Game.s.clock = 12.0
		var t := Trench.tower_at(3); await _at(t.x - 30.0, t.z - 26.0, 12); d = t - p.boat.position; p.boat.yaw = atan2(-d.x, -d.z) + 0.8; p.yaw = atan2(-d.x, -d.z); await wait(4.0); await snap("to_tower"); Game.s.clock = 23.0; await wait(1.5); await snap("to_tower_n")
		var gaps := []; for i in Trench.SELLERS: gaps.append(Trench.seller_at(i).distance_to(Trench.seller_at((i + 1) % Trench.SELLERS))); check("a merchant every 500 to 600 metres", gaps.min() > 499.0 and gaps.max() < 601.0); print("TEST INFO gaps ", int(gaps.min()), " to ", int(gaps.max())); return
	if args.has("close"):
		var q := Trench.seller_at(11); await _at(q.x - 7.5, q.z - 4.5, 0); await wait(4.0); var n: Dictionary = tr.live.m11; var side: Vector3 = (n.node as Node3D).global_basis.x; p.boat.position = q + side * 6.4; var d := q - p.boat.position; p.boat.yaw = atan2(-d.x, -d.z) + 1.4; p.yaw = atan2(-d.x, -d.z); p.pitch = -0.02; await wait(1.5); await snap("cl_day"); Game.s.clock = 22.0; await wait(1.5); await snap("cl_night"); return
	_strong(600); var t := Trench.tower_at(3); await _at(t.x - 24.0, t.z - 20.0, 12); tr.ring_t = 1.0; await wait(3.0); print("TEST INFO bell ", tr.left, " ", tr.ringing, " ", tr.ring_t, " toll ", m.world.toll, " cam ", get_viewport().get_camera_3d().global_position, " near ", tr.near_tower(p.boat.position, 95.0)); check("the bell rings", tr.left > 20.0 and tr.ringing == 3); await tap(h.b_fish.center()); check("bite", await _until(p, "bite", 14.0)); check("and he answers", p.fishing.sp == "warden"); p.fishing.mut = 0; await tap(h.b_fish.center()); await wait(0.7); await snap("to_boss"); check("four lives", p.fishing.tug != null and p.fishing.tug.segs == 4); Game.s.hp = 5
	await _pull(func() -> Variant: return p.fishing, h, true, "to"); await wait(2.0); check("caught him", m.catching != null and Game.s.best.has("warden")); await snap("to_catch"); check("ten minutes of coffins", Game.s.coffin > 590.0 and Game.chest_kind() == "coffin"); if m.catching: m.back()
	await wait(0.8); check("the bell is quiet now", tr.left <= 0.0); await tap(h.b_fish.center()); await _until(p, "bite", 14.0); p.fishing.sp = "coffin:5"; p.fishing.mut = 0; var mo: int = Game.s.money; await tap(h.b_fish.center()); await wait(0.5); await snap("to_coffin"); await _pull(func() -> Variant: return p.fishing, h); await wait(1.6); await snap("to_coffin2"); await wait(1.5); check("a coffin with money in it", m.catching != null and Game.s.money >= mo + 90000); await snap("to_coffin3"); if m.catching: m.back()
	await wait(0.6); var q := Trench.seller_at(20); await _at(q.x, q.z, 12); await wait(2.5); check("hulls do not overlap", p.boat.position.distance_to(q) > 5.0); print("TEST INFO distance ", p.boat.position.distance_to(q))
	p.boat.yaw = 1.0; var b0 := p.boat.position; Game.s.charms = 1; Game.changed.emit(); m._want("bag"); await wait(0.7); m.book.go(5); m.book.pick("charm"); await wait(0.5); m.book.acts.get_child(0).pressed.emit(); await wait(3.9); var far := p.boat.position.distance_to(b0); check("the charm jumps 500 to 1000 metres", far > 480.0 and far < 1030.0 and Game.s.charms == 0); await snap("to_warp")
	p.boat.position = Vector3(0, 0, Sea.EDGE - 4.0); p.boat.vel = p.boat.fwd() * 12.0; await wait(1.0); check("chart edge holds", Vector2(p.boat.position.x, p.boat.position.z).length() < Sea.EDGE + 2.0)
func _l5_dive() -> void: ## 沉鐘海溝 from inside; --part=a|b|items
	await _rich(1); var m: Variant = main(); var p: Player = m.player; Game.s.clock = 12.0; _strong(600); var part: String = args.get("part", "a")
	if part != "items":
		for q: Array in ([[3900, 3300.0, "ares"], [3900, 99999.0, "lizard"], [4000, 99999.0, "tubeworm"], [4100, 3520.0, "clapper"]] if part == "a" else [[4200, 3600.0, "voice"], [4300, 3720.0, "anchor"], [4560, 3960.0, "warden"], [4600, 4000.0, "tremor"]]):
			await _at(0, q[0], 12); var dv := await _down(11, q[1]); if dv == null: check("dive", false); continue
			p.pitch = -0.08; await wait(1.4); if q[2] in ["ares", "warden", "voice"]: await snap("l5_at%d" % int(q[1]))
			print("TEST INFO at ", int(dv.depth()), " floor ", int(-Sea.floor_y(dv.pos.x, dv.pos.z)), " fish ", dv.fishes.map(func(x: Dictionary) -> String: return x.sp)); var o := _put_fish(dv, q[2], Vector3(0.5, 0.6, -9.5)); await _aim_at(dv, o); await wait(0.6); await snap("l5_" + q[2]); check("still there: " + q[2], not dv.fishes.is_empty()); dv.surface(); await wait(1.3)
		return
	for z: int in [3400, 4050, 4700]:
		await _at(0, z, 12); var dv := await _down(11, 99999.0); if dv == null: check("dive", false); continue
		p.pitch = -0.30; await wait(1.6); await snap("l5_floor%d" % z); var kinds := 0; for k: String in ["Bell", "Grave"]: kinds += dv._mesh[k].visible_instance_count
		check("bells and graves only in the trench (%d m)" % int(dv.depth()), (kinds > 0) == (z > 3700)); check("sea bed in view", dv.ground.visible and dv.pos.y - Sea.floor_y(dv.pos.x, dv.pos.z) < 6.0); dv.surface(); await wait(1.3)
	await _at(0, 4050, 12); var dv := await _down(11, 3450.0); for o in dv.items: o.n.queue_free()
	dv.items.clear(); dv._inext = 99.0; p.pitch = 0.0; var f := -(Basis(Vector3.UP, p.yaw).z); var s := Basis(Vector3.UP, p.yaw).x
	dv.put_item("junk:cochlea", dv.pos + f * 9.0 - s * 1.6 + Vector3(0, 1.4, 0)); dv.put_item("junk:ossicle", dv.pos + f * 9.0 + s * 1.6 + Vector3(0, 1.4, 0)); dv.put_item("coffin:5", dv.pos + f * 11.0 + Vector3(0, 2.6, 0)); await wait(0.7); await snap("l5_organs")
	Game.s.jars = 0; Game.s.organs = []; dv._grab(dv.items[0]); await wait(0.5); check("an organ without a jar", Game.s.organs.size() == 1 and Game.s.jarred.is_empty()); Game.s.jars = 1; dv._grab(dv.items[0]); await wait(0.5); await snap("l5_organ_got"); check("with a jar it is safe", Game.s.jarred.get("ossicle", 0) == 1)
func _sushi_play() -> void: ## 壽司店: the plot, opening, making, serving, staff, stars, and walking through the door
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 10.0; _face(World.at_sushi(Vector3(2.0, 0.5, -11.0)), World.SUSHI, -0.02); await wait(1.0); await snap("su_plot"); _face(World.at_sushi(Vector3(0.0, 0.5, -4.0)), World.SUSHI); await wait(0.6); check("plot offered", h.ctx.get("id", "") == "sushi"); m._want("sushi"); await wait(0.8); check("needs three times 重生", not Game.can_shop()); await snap("su_page0"); m.back(); await wait(0.5)
	Game.s.turns = 3; Game.s.money = 100000; m._want("sushi"); await wait(0.6); m.book.built.emit(); await wait(3.0); check("opened for 100K", Game.s.shop.lv == 0 and Game.s.money == 0); await snap("su_open"); var spot := World.at_sushi(Vector3(0.0, 0.5, -9.5)); _face(spot, World.SUSHI, -0.02); await wait(0.5)
	touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(2.3); touch(0, Vector2(250, 800), false); var q := (p.global_position - World.SUSHI).rotated(Vector3.UP, -World.SUSHI_ROT); check("walks in through the door", q.z > -3.2 and p.position.y > World.SUSHI.y + 0.2); print("TEST INFO inside ", q); await snap("su_in")
	_strong(300); for a: Array in [["sail", 1.3], ["swallower", 1.1], ["ares", 1.2], ["mackerel", 1.0]]: Game.add_fish(a[0], a[1], 90.0)
	Game.s.junk.eye = 2; Game.s.jars = 1; Game.s.jarred = {ossicle = 2, cochlea = 1}; _face(World.at_sushi(Vector3(2.9, 0.35, -0.9)), World.at_sushi(Vector3(2.9, 0, 2.0)), -0.08); await wait(0.7); check("the till opens the page", h.ctx.get("id", "") == "sushi"); m._want("sushi"); await wait(0.9); await snap("su_make"); check("no mackerel, no red ones", m.book.items().size() == 3)
	var f: Dictionary = Game.sushi_fish()[0]; var pay := Db.plate_pay(f, "ossicle", 0); m.book._make(f); await wait(0.5); check("six plates", Game.plates() == 6 and Game.s.jarred.ossicle == 1 and Game.s.shop.plates[0].pay == pay and f not in Game.s.fish); m.book.go(1); await wait(0.6); await snap("su_plates"); m.book.go(2); await wait(0.6); await snap("su_shop"); m.book.go(3); await wait(0.6); await snap("su_staff"); m.back(); await wait(0.5)
	Game._come = 0.0; _face(World.at_sushi(Vector3(-2.6, 0.35, -2.4)), World.at_sushi(Vector3(0.6, 0, 0.6)), -0.14); await wait(1.9); await snap("su_guest_in"); var t0 := Time.get_ticks_msec(); while Game.waiting().is_empty() and Time.get_ticks_msec() - t0 < 9000: await frames(2)
	check("a guest sits down", not Game.waiting().is_empty()); await wait(0.8); await snap("su_wait"); _face(World.at_sushi(Vector3(0.4, 0.35, 2.1)), World.at_sushi(Vector3(0.0, 0, -3.0)), -0.10); await wait(0.7); check("serving offered behind the counter", h.ctx.get("id", "") == "serve"); var mo: int = Game.s.money; await tap(h.pill.position + h.pill.size * 0.5); await wait(0.3); check("served and paid", Game.s.money == mo + pay and Game.plates() == 5); await wait(1.3); await snap("su_eat")
	Game.s.money = 100000; check("first cook costs 100K", Game.hire() and Game.s.money == 0 and not Game.hire()); check("a little shop has room for one", Db.staff_max(0) == 1); Game.s.shop.till = 0; _face(World.at_sushi(Vector3(-2.6, 0.35, -2.4)), World.at_sushi(Vector3(0.6, 0, 0.6)), -0.14); Game._come = 0.0; t0 = Time.get_ticks_msec(); while Game.s.shop.till == 0 and Time.get_ticks_msec() - t0 < 26000: await frames(2)
	check("the cook serves by himself", Game.s.shop.till == pay); await wait(0.6); await snap("su_cook"); mo = Game.s.money; check("emptying the till", Game.empty_till() == pay and Game.s.money == mo + pay)
	for l in range(1, 6): Game.s.money = Db.SUSHI[l].price; check("%d stars for %s" % [l, Db.cash(Db.SUSHI[l].price)], Game.build_shop() and Game.s.shop.lv == l and Game.s.money == 0); await wait(0.9)
	_face(World.at_sushi(Vector3(3.0, 0.5, -11.5)), World.SUSHI, 0.06); await wait(1.3); await snap("su_five"); Game.s.clock = 21.5; await wait(1.3); await snap("su_five_n"); Game.s.shop.staff = 6; Game.s.shop.plates = [{sp = "warden", o = "ossicle", n = 60, pay = 500000}]; Game.changed.emit(); _face(World.at_sushi(Vector3(-3.4, 0.35, -2.9)), World.at_sushi(Vector3(0.8, 0, 0.8)), -0.10); for i in 5: Game._come = 0.0; await wait(1.5)
	await snap("su_full"); var seats := {}; for g: Dictionary in Game.guests: seats[g.seat] = 1
	check("nobody shares a chair", seats.size() == Game.guests.size() and Game.guests.size() > 2); Game.save_game(); Game.start(1); check("the shop survives saving", Game.s.shop.lv == 5 and Game.s.shop.staff == 6 and typeof(Game.s.shop.plates[0].pay) == TYPE_INT)
func _trader() -> void: ## 海上商人 and what he sells
	await _rich(1); var m: Variant = main(); var h: Hud = m.hud; var p: Player = m.player; Game.s.clock = 12.0; _strong(300); var q := Trench.seller_at(5); await _at(q.x - 8.0, q.z - 6.0, 2); await wait(2.0); check("trade offered", h.ctx.get("id", "") == "trade"); await snap("tr_near"); Game.s.junk.eye = 40; await tap(h.pill.position + h.pill.size * 0.5); await wait(0.9); check("his page", m.book is Books.Trader and m.book.at == 5); await snap("tr_page")
	check("two jars, then a wait", Game.buy_good(5, "jar") and Game.buy_good(5, "jar") and not Game.buy_good(5, "jar") and Game.s.jars == 2 and Game.eyes() == 36); check("the next merchant still has some", Game.buy_left(6, "jar") == 2); Game.s.time += 601.0; check("ten minutes later so does he", Game.buy_left(5, "jar") == 2)
	check("one more ring for 5, then 25", Game.good_price("belt") == 5 and Game.buy_good(5, "belt") and Game.good_price("belt") == 25 and Game.ring_max() == 9); check("safe", Game.buy_good(5, "safe") and Game.s.safe.lv == 1 and Game.eyes() == 28); m.book.pick("safe"); await wait(0.6); await snap("tr_safe"); Game.s.money = 20000
	check("first upgrade 10000", Game.safe_up(5, false) and Game.s.money == 10000 and Game.s.safe.lv == 2); check("only two a visit", not Game.safe_up(5, false)); check("second 25000, with eyes the change comes back", Game.safe_up(6, true) and Game.eyes() == 25 and Game.s.money == 15000 and Game.s.safe.lv == 3); m.back(); await wait(0.5)
	check("what fits", Db.safe_money(1) == 1000 and Db.safe_money(2) == 5000 and Db.safe_money(3) == 10000 and Db.safe_money(4) == 50000 and Db.safe_grade(1) == 2 and Db.safe_grade(2) == 3 and Db.safe_grade(3) == 4 and [1, 2, 3, 4].map(func(i: int) -> int: return Db.safe_cost(i)) == [10000, 25000, 35000, 45000])
	Game.s.safe.lv = 1; Game.s.rings = [_mk(2, 901), _mk(1, 902), _mk(2, 903), _mk(1, 904), _mk(3, 905)]; Game.s.equip = [901]; check("no purple in the first one", not Game.safe_put(Game.ring(905))); check("three rings", Game.safe_put(Game.ring(901)) and Game.safe_put(Game.ring(902)) and Game.safe_put(Game.ring(903)) and not Game.safe_put(Game.ring(904)) and Game.s.equip.is_empty() and Game.s.rings.size() == 2); Game.safe_money(99999); check("1000 and no more", Game.s.safe.money == 1000 and Game.s.money == 14000)
	m._want("bag"); await wait(0.6); m.book.go(6); await wait(0.7); await snap("tr_bag_safe"); Game.s.tonics = 1; Game.s.charms = 2; Game.s.jarred = {cochlea = 2}; Game.s.organs = [{k = "ossicle", left = 200.0}, {k = "cochlea", left = 0.0}]; m.book.go(5); await wait(0.7); await snap("tr_bag_items"); m.book.pick("cochlea_bad"); await wait(0.6); await snap("tr_bag_bad"); m.back(); await wait(0.5)
	Game.s.lv = 900; Game.s.turns = 2; Game.rebirth(); check("重生 leaves the safe alone", Game.s.safe.money == 1000 and Game.s.safe.rings.size() == 3 and Game.s.rings.is_empty() and Game.s.money == 0 and Game.ring_max() == 9); Game.safe_take(Game.s.safe.rings[0]); Game.safe_money(-1000); check("and it can be used again", Game.s.money == 1000 and Game.s.rings.size() == 1)
	var x0: int = Game.add_xp(100); check("plain experience", x0 == 100); Game.drink(); check("double for five minutes", Game.add_xp(100) == 200 and Game.s.xp2 > 299.0 and Game.add_xp(100, true) == 100); await wait(0.5); await snap("tr_hud"); Game.s.xp2 = 0.2; await wait(0.6); check("and then it is over", Game.add_xp(100) == 100)
	Game.s.organs = [{k = "cochlea", left = 0.3}]; Game.s.jars = 0; Game.s.fish = []; Game.s.junk = {}; Game.s.mats = {wood = 2}; Game.s.fruits.fill(0); var r0: int = Game.s.rings.size(); await wait(0.8); check("it rots", Game.rotten() == 1); await snap("tr_rot"); Game._rot = 0.1; await wait(0.5); check("things disappear, rings do not", Game.s.mats.wood == 0 and Game.s.rings.size() == r0); check("nothing left to lose", Game.lose_one() == ""); Game.toss("cochlea", true); check("thrown away", Game.s.organs.is_empty())
	Game.s.organs = [{k = "ossicle", left = 99.0}]; Game.s.junk.eye = 2; Game.buy_good(9, "jar"); check("a new jar takes the fresh ones", Game.s.organs.is_empty() and Game.s.jarred.ossicle == 1); Game.s.junk.eye = 3; var mo: int = Game.s.money; Game.sell_eyes(3); check("the guild pays another price", Game.eyes() == 0 and Game.s.money == mo + 3 * Db.eye_rate(Game.s.day) and Db.eye_rate(Game.s.day) != 10000); check("a friendly price range", range(1, 60).all(func(i: int) -> bool: return Db.eye_rate(i) >= 6000 and Db.eye_rate(i) <= 9000))
	Game.save_game(); Game.start(1); check("all of it survives saving", Game.s.belts == 1 and Game.s.safe.lv == 1 and typeof(Game.s.safe.rings[0].g) == TYPE_INT and typeof(Game.s.jarred.ossicle) == TYPE_INT)

func _till(c: Callable, sec := 20.0) -> bool:
	var t0 := Time.get_ticks_msec(); while not c.call() and Time.get_ticks_msec() - t0 < sec * 1000.0: await frames(3)
	return c.call()
func _pals() -> void: ## two games and one server: --role=a is the host, --role=b his friend. Both need --api
	var m: Variant = main(); var a: bool = args.get("role", "a") == "a"; var tg: String = args.get("tag", ""); var A := "測甲" + tg; var B := "測乙" + tg; var me := A if a else B; for i in 3: Game.erase(i + 1)
	Net.told = true; Game.codex = Game.BLANK.duplicate(true); check("name", await Net.register(me, "secret") == ""); await m.enter(1); var h: Hud = m.hud; var p: Player = m.player; await wait(1.0); Game.s.money = 9000000; for k: String in ["rod", "boat", "gear", "spear", "sub"]: for i in (3 if k != "gear" else 1): Game.buy(k, i)
	if a:
		Game.s.house = 3; Game.s.home = 3; Game.s.aqua = true; Game.s.turns = 3; Game.s.shop.lv = 2; for sp: String in ["bream", "sail", "voice"]: Game.s.tank.append(Game.add_fish(sp, 1.1, 50.0))
		Game.s.clock = 15.0; Game.changed.emit(); for i in 60: if Net.asks.is_empty(): await wait(0.5); await Net.fetch_friends()
		check("the question arrives", not Net.asks.is_empty()); await wait(0.3); await snap("pa_hud"); check("a number on the button", h._mail != null); await tap(h.b_mate.center()); await wait(1.0); await snap("pa_ask"); check("the page", m.book is Online.Friends); m.book._answer(Net.asks[0].id, true); check("friends", await _till(func() -> bool: return Net.friends.size() == 1)); await wait(0.5); await snap("pa_list"); m.back(); await wait(0.6)
		var got := []; Crew.spoke.connect(func(_i: int, n: String, t: String) -> void: got.append([n, t])); check("the own island is open", await _till(func() -> bool: return Crew.ready_ and Crew.host == Crew.me())); check("his message comes at once", await _till(func() -> bool: return got.size() == 1, 40.0) and got[0] == [B, "在嗎？"]); await wait(0.3); await snap("pa_msg"); var d := await Net.write(Net.friends[0].id, "在，快來！"); check("answered", d.ok)
		check("he comes", await _till(func() -> bool: return Crew.mates.size() == 1, 40.0)); var q: Mate = Crew.mates.values()[0]; await _till(func() -> bool: return q._seen); await wait(2.0); var v := q.at() - p.global_position; print("TEST INFO friend at ", q.at(), " me ", p.global_position); p.position = q.at() + Vector3(0, 0.3, -5.0); v = q.at() - p.position; p.yaw = atan2(-v.x, -v.z); p.pitch = -0.12; p._snap = true; await wait(1.0); await snap("pa_friend"); check("he stands on the pier", q.visible and q.at().distance_to(Vector3(0, 1, 44)) < 9.0)
		var bt: Boat = p.boat; p.act("board"); bt.position = Vector3(6, 0, 74); bt.yaw = 0.4; check("he sails", await _till(func() -> bool: return q.aboard() and q.at().z > 62.0, 30.0)); await wait(1.2); v = q.at() - bt.position; p.yaw = atan2(-v.x, -v.z); p._snap = true; await wait(0.8); await snap("pa_boats"); check("his hull floats", q.hull != null and absf(q.hull.global_position.y) < 1.5); Crew.caught({sp = "warden", cm = 1234.0})
		bt.position = Vector3(8, 0, 190); await wait(0.5); m._dive(1); await wait(1.2); p.dive.pos.y = -14.0; check("under water together", await _till(func() -> bool: return q.deep != null and q.deep.visible, 30.0)); v = q.deep.position - p.dive.pos; p.yaw = atan2(-v.x, -v.z); p.pitch = 0.0; await wait(0.8); await snap("pa_deep"); p.dive.surface(); await wait(2.5)
		Game.s.clock = 21.0; await wait(3.0); for i in 6: Crew.say(q.info.id, "天黑了，要小心", 900001 + i); await wait(1.6)
		m._pause(); await wait(0.5); m.back(); await wait(0.5); await m.show_title(); check("nobody left over", Crew.mates.is_empty() and Crew.ws == null); await wait(2.0); await snap("pa_title"); m._title_pick("friends"); await wait(2.0); await snap("pa_title_friends"); return
	check("not myself", (await Net.ask(B)).get("error", "") == "self"); var r := {ok = false}; for i in 30: if not r.ok: r = await Net.ask(A); if not r.ok: await wait(1.0)
	check("question sent", r.ok and r.state == "sent"); await tap(h.b_mate.center()); await wait(1.0); await snap("pb_sent"); check("he says yes", await _till(func() -> bool: return Net.friends.size() == 1, 40.0)); await wait(4.0); var f: Dictionary = Net.friends[0]; m.book._chat(f); await wait(1.0); m.book._field.text = "在嗎？"; m.book._write(); check("my line", await _till(func() -> bool: return m.book._list.get_child_count() == 2)); check("his line", await _till(func() -> bool: return m.book._list.get_child_count() == 3, 30.0)); await snap("pb_chat"); m.book._mode(""); await wait(1.5); await snap("pb_list")
	check("he is at sea", await _till(func() -> bool: return Net.friends[0].sea, 30.0)); m.book.join.emit(Net.friends[0]); check("on his island", await _till(func() -> bool: return Crew.visiting() and not m.busy, 30.0)); await wait(0.5); check("his buildings", m.world._built == 3 and m.world._aq == 1 and m.world._su == 2 and m.world.tank.size() == 3 and Game.s.home == 0); check("his time", absf(Game.s.clock - 15.0) < 0.8); await snap("pb_arrive"); var q: Mate = Crew.mates.values()[0]; check("he is there", q.info.host and q.info.name == A); await wait(2.5)
	_face(World.DOOR + Vector3(0, 0.3, 0), World.HOUSE); await wait(0.6); check("his house is his", h.ctx.get("id", "") == "look"); await snap("pb_house"); var heard := []; Game.toast.connect(func(t: String, _k: String) -> void: heard.append(t)); p.act("board"); p.boat.position = Vector3(-4, 0, 66); p.boat.yaw = 2.0; await wait(1.0); check("he sails too", await _till(func() -> bool: return q.aboard() and q.at().z > 66.0, 20.0)); await wait(1.0); var v := q.at() - p.boat.position; p.yaw = atan2(-v.x, -v.z); p._snap = true; await wait(0.8); await snap("pb_boats"); check("his catch is told", await _till(func() -> bool: return heard.any(func(t: String) -> bool: return t.begins_with(A + "抓到了沉鐘守墓魚")), 10.0))
	p.boat.position = Vector3(2, 0, 196); await wait(0.5); m._dive(0); await wait(1.2); p.dive.pos.y = -14.0; check("he dives as well", await _till(func() -> bool: return q.deep != null and q.deep.visible, 30.0)); v = q.deep.position - p.dive.pos; p.yaw = atan2(-v.x, -v.z); p.pitch = 0.0; await wait(0.8); await snap("pb_deep"); p.dive.surface(); check("night falls for both", await _till(func() -> bool: return Game.s.clock > 20.5, 25.0)); check("words over his head", await _till(func() -> bool: return q._say > 0.0, 10.0)); v = q.at() - p.boat.position; p.yaw = atan2(-v.x, -v.z); p._snap = true; await wait(0.6); await snap("pb_say")
	check("sent home when he leaves", await _till(func() -> bool: return not Crew.visiting(), 40.0)); await wait(1.0); check("my own island again", m.world.host.is_empty() and m.world._built == 0 and m.world._aq == 0 and Crew.mates.is_empty()); await snap("pb_home"); check("and it opens again", await _till(func() -> bool: return Crew.ready_ and Crew.host == Crew.me(), 20.0))
func _rules_160() -> void: ## the two photos for 1.6.0: layer 5, its eight creatures, prices, and saves of 1.5.0
	check("layer 5", Db.LAYERS[4].short == "沉鐘海溝" and Db.layer_of(3199) == 3 and Db.layer_of(3200) == 4 and absf(Sea.depth(0, Sea.EDGE) - 4200.0) < 1.0); var five := Db.FISH_ORDER.filter(func(s: String) -> bool: return Db.FISH[s].layer == 5)
	check("eight in the order of the sheet", five.map(func(s: String) -> String: return Db.FISH[s].name) == ["戰神魚", "深海狗母魚", "巨型管蟲共生體", "鐘舌鰻", "借音鰩", "綠鏽聽錨", "沉鐘守墓魚", "餘震盲鰻"]); check("four 暗赤橘, four 綠金", five.map(func(s: String) -> int: return Db.FISH[s].ring) == [8, 8, 8, 8, 9, 9, 9, 9]); check("the boss", Db.FISH.warden.boss == 4 and five.filter(func(s: String) -> bool: return Db.FISH[s].has("boss")) == ["warden"])
	check("something bites at every depth", range(3200, 4201, 20).all(func(d: int) -> bool: return Db.species(d).filter(func(s: String) -> bool: return Db.FISH[s].layer == 5).size() >= 2)); check("organs only down here", range(400).all(func(_i: int) -> bool: return not Db.JUNK[Db.pick_junk(4)].has("organ")) and range(400).any(func(_i: int) -> bool: return Db.JUNK[Db.pick_junk(5)].has("organ")))
	check("prices of the shop", Db.SUSHI.map(func(d: Dictionary) -> String: return Db.cash(d.price)) == ["100K", "1.5M", "5M", "45M", "90M", "150M"]); check("prices of the staff", range(6).map(func(i: int) -> String: return Db.cash(Db.staff_price(i))) == ["100K", "500K", "1M", "5M", "10M", "50M"]); check("sushi beats selling the fish", five.all(func(s: String) -> bool: var f := {sp = s, q = 1.0, mut = 0}; return Db.plate_pay(f, "eye", 0) * Db.PLATES > Db.fish_price(f) * 2 and Db.plate_pay(f, "ossicle", 5) > Db.plate_pay(f, "ossicle", 4)))
	check("charts agree", absf(Sea.depth(0, 4000) - Sea.depth(0, 4000.01)) < 0.1 and range(3600, 4800, 7).all(func(z: int) -> bool: return Sea.depth(0, z + 7) > Sea.depth(0, z) - 6.0)); var was := Game.slot
	var old := {v = 6, money = 4321, lv = 210, xp = 5, turns = 2, rods = [0, 1], rod = 1, boats = [0], boat = 0, subs = [], sub = -1, spears = [], spear = -1, equip = [7], rings = [{id = 7, sp = "scope", g = 7, st = 1, q = 1.1}], fish = [], tank = [], junk = {eye = 3}, mats = {wood = 2}, fruits = Game.s.fruits.duplicate(), stock = Game.s.stock.duplicate(), passed = [], got = [], starred = [], board = [], jobs = [], peak = {money = 9, ring = 9, lv = 9, fish = 9}, house = 3, home = 2, hp = 5, uid = 8, seen = {}, best = {}, gear = {}, buff = {}, stamp = 1.0, time = 100.0, clock = 8.0, day = 4, step = 1, trials = 0, chests = 0, rank = 2, rank_n = 0, jobs_done = 1, caught = 3, deepest = 9.0, awake = 9.0, aqua = true, hearts = true, reborn = [], pos = []}
	Game._write(Game.path(3), old); Game.start(3); check("a save of 1.5.0 opens", Game.s.v == Game.VERSION and Game.s.money == 4321 and Game.eyes() == 3 and Game.s.turns == 2 and Game.s.rings.size() == 1 and Game.s.jars == 0 and Game.s.shop.lv == -1 and Game.s.safe.lv == 0 and Game.ring_max() == 8 and Game.s.house == 3); Game.save_game(); Game.start(3); check("and again", Game.s.safe.rings.is_empty() and Game.s.belts == 0 and typeof(Game.s.shop.lv) == TYPE_INT); Game.slot = was; Game.s.clock = 23.0; var day: int = Game.s.day; Game.set_clock(7.0); check("a friend's morning is a new day", Game.s.day == day + 1 and Game.s.clock == 7.0); Game.set_clock(5.0); check("but going back is not", Game.s.day == day + 1)
func _perf160() -> void: ## the new places at the middle tier, nothing else may run at the same time
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var root := get_tree().root; RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true); await _rich(1); var m: Variant = main(); Quality.set_tier(1); root.scaling_3d_scale = sqrt(Quality.TARGET_PX[1] / float(root.size.x * root.size.y)); Game.s.clock = 12.0
	Game.s.aqua = true; for sp: String in ["bream", "sail", "eyeel", "lantern", "urchin", "barrel", "crab", "pelican"]: Game.s.tank.append(Game.add_fish(sp, 1.1, 50.0))
	Game.s.shop = {lv = 5, staff = 6, plates = [{sp = "warden", o = "ossicle", n = 99, pay = 5}], till = 0, sold = 0}; Game.changed.emit(); _face(Vector3(0.5, 1.3, 40.0), Vector3(0, 0, 0)); await wait(1.0); await _ms("island with everything"); _face(World.at_sushi(Vector3(2.0, 0.5, -11.0)), World.SUSHI); for i in 7: Game._come = 0.0; await wait(0.9)
	await _ms("shop from outside"); _face(World.at_sushi(Vector3(-2.4, 0.35, -2.3)), World.at_sushi(Vector3(0.8, 0, 0.8)), -0.10); await wait(0.6); await _ms("full shop from inside"); Game.s.clock = 22.0; await wait(1.0); await _ms("full shop at night"); await snap("pf_shop"); Game.s.clock = 12.0
	var q := Trench.seller_at(11); await _at(q.x - 12.0, q.z - 10.0, 12); await wait(4.0); await _ms("merchant"); var t := Trench.tower_at(3); await _at(t.x - 24.0, t.z - 20.0, 12); await wait(4.0); await _ms("tower"); await _at(0, 4200, 12); var dv := await _down(11, 3640.0); await wait(1.0); await _ms("trench, middle"); dv.surface(); await wait(1.2); await _at(0, 4650, 12); dv = await _down(11, 99999.0); await wait(1.0); await _ms("trench, floor"); dv.surface(); await wait(1.0)
func _mfriend() -> void: ## a friend for a tablet or emulator: asks --who, writes, comes over, sails around and waits for an answer
	var m: Variant = main(); Game.erase(1); Net.told = true; Game.codex = Game.BLANK.duplicate(true); var w: String = args.get("who", ""); check("name", await Net.register("小明", "secret") == ""); await m.enter(1); var p: Player = m.player; await wait(1.0); Game.s.money = 900000; for k: String in ["rod", "boat"]: for i in 3: Game.buy(k, i)
	check("asked", (await Net.ask(w)).ok); for i in 60: if Net.friends.is_empty(): await wait(1.5); await Net.fetch_friends()
	check("friends", not Net.friends.is_empty()); var f: Dictionary = Net.friends[0]; await wait(2.0); check("wrote", (await Net.write(f.id, "我來了，一起去釣魚！")).ok); await wait(6.0); await m._visit(f); check("there", Crew.visiting()); await wait(2.0); await snap("mf_there"); p.position = Vector3(1.5, 2.4, 17.5); p.yaw = PI; await wait(14.0)
	p.act("board"); p.boat.position = Vector3(5, 0, 66); for i in 60: p.boat.yaw += 0.02; await wait(0.25)
	await snap("mf_end"); check("still there", Crew.visiting()); var got := await Net.read(f.id, 0); print("TEST INFO messages ", got.get("list", []).map(func(x: Dictionary) -> String: return x.text))
