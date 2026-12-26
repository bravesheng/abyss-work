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
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n]); print("SNAP ", n)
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
			var V := {spawn = [Vector3(1.5, 4.2, 11.0), Vector3(-1.5, 2.2, 30)], stall = [Vector3(-4.6, 3.3, 18.2), Vector3(-10, 2.9, 25.5)], dock = [Vector3(9, 3.0, 48), Vector3(-3, 1.6, 32)], isle = [Vector3(46, 26, 78), Vector3(0, 0, 4)], sea = [Vector3(-3, 2.2, 52), Vector3(30, 1.0, 110)], hill = [Vector3(4, 5, -6), Vector3(19, 10, -17)], shore = [Vector3(16, 2.6, 41), Vector3(2, 0.2, 38)]}
			for k: String in args.get("v", ",".join(V.keys())).split(","): cam.look_at_from_position(V[k][0], V[k][1]); await frames(25); await snap("v_" + k)
		"thumbs": await _thumbs()
		"title": await _title()
		"flow": await _flow()
		"people": await _people()
		"icon": await _icon()
		"perf": await _perf()
		"extra": await _extra()
	get_tree().quit()

func _thumbs() -> void: ## bake grid icons with alpha for gear and rings
	var vp := SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var env := Environment.new(); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.75, 0.86, 0.95); env.ambient_light_energy = 0.75; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var k := DirectionalLight3D.new(); k.light_energy = 2.0; k.light_color = Color(1, 0.96, 0.88); k.rotation = Vector3(-0.8, 0.6, 0); vp.add_child(k); var cam := Camera3D.new(); cam.fov = 30.0; cam.position.z = 3.0; vp.add_child(cam)
	for n: String in ["rod1", "rod2", "rod3", "rod4", "boat1", "boat2", "boat3", "mask"]:
		var r := Node3D.new(); vp.add_child(r); var m := Mats.model(n); r.add_child(m); var bb := AABB(); var first := true
		for mi in Mats.find_meshes(m):
			var x := Transform3D.IDENTITY; var p: Node = mi
			while p != m: x = p.transform * x; p = p.get_parent()
			bb = x * mi.mesh.get_aabb() if first else bb.merge(x * mi.mesh.get_aabb()); first = false
		m.position = -bb.get_center(); var L := maxf(bb.size.x, maxf(bb.size.y, bb.size.z)); r.scale = Vector3.ONE * 1.5 / L
		if n.begins_with("rod"): r.scale *= 1.32; r.basis = Basis(Vector3.BACK, 0.78) * Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(r.scale)
		elif n.begins_with("boat"): r.scale *= 1.05; r.basis = Basis(Vector3.RIGHT, 0.42) * Basis(Vector3.UP, 0.95) * Basis.from_scale(r.scale)
		else: r.scale *= 0.8; r.basis = Basis(Vector3.RIGHT, 0.2) * Basis(Vector3.UP, PI + 0.45) * Basis.from_scale(r.scale)
		await frames(4); await RenderingServer.frame_post_draw; var im := vp.get_texture().get_image(); im.resize(256, 256, Image.INTERPOLATE_LANCZOS); im.save_png(ProjectSettings.globalize_path("res://assets/ui/th_%s.png" % n)); r.queue_free(); print("SNAP ", n)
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
	Game.codex = {ring = {}, fish = {}, rod = {}, boat = {}}; await m.enter(1); var h: Hud = m.hud; var p: Player = m.player; await wait(1.4); await snap("f_spawn")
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
	p.boat.position = Vector3(0, 0, 420); p.boat.yaw = PI; p.yaw = PI; touch(0, Vector2(250, 950), true); await frames(2); drag(0, Vector2(250, 950), Vector2(250, 800)); await wait(2.5); await snap("e_limit"); touch(0, Vector2(250, 800), false); check("layer limit holds", Vector2(p.boat.position.x, p.boat.position.z).length() < Sea.LIMIT + 2.0)
	for s: String in Db.FISH_ORDER: Game.peel(Game.add_fish(s, 1.2, Db.FISH[s].len[1]))
	Game.peel(Game.add_fish("bream", 1.6, 70.0)); for r: Dictionary in Game.s.rings: Game.toggle_equip(r.id)
	check("equip cap", Game.s.equip.size() == Db.EQUIP_MAX); await tap(h.b_bag.center()); await wait(0.8); check("bag button opens bag", m.book is Books.Bag); m.back(); await wait(0.6); await tap(h.b_pause.center()); await wait(0.8); check("pause button opens pause", m.book is Books.Pause); m.back(); await wait(0.6); m.back(); await wait(0.9); check("back opens pause", m.book != null and get_tree().paused); m.back(); await wait(0.6); check("back resumes", m.book == null and not get_tree().paused)
	m._want("bag"); await wait(0.7); m.book.go(1); await wait(0.6); await snap("e_rings"); m.book.go(2); await wait(0.6); await snap("e_gear"); m.back(); await wait(0.6)
	m._want("pause"); await wait(0.5); m._pause_act("title"); await wait(2.4); m._title_pick("codex"); await wait(0.8); await snap("e_codex"); m.book.go(1); await wait(0.6); await snap("e_codex_fish"); m.back(); await wait(0.5)
	m._title_pick("save"); await wait(0.6); Game.erase(2); check("erase removes the slot", Game.slot_info(2).is_empty()); m.back(); await wait(0.5); check("title after erase", m.title != null and m.book == null)
