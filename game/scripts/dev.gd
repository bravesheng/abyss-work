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
	get_tree().quit()

func _thumbs() -> void: ## bake grid icons with alpha for gear and rings
	var vp := SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_8X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var env := Environment.new(); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.75, 0.86, 0.95); env.ambient_light_energy = 0.75; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var k := DirectionalLight3D.new(); k.light_energy = 2.0; k.light_color = Color(1, 0.96, 0.88); k.rotation = Vector3(-0.8, 0.6, 0); vp.add_child(k); var cam := Camera3D.new(); cam.fov = 30.0; cam.position.z = 3.0; vp.add_child(cam)
	var names: Array = ["mask"]; for q: Array in [["rod", 4], ["boat", 10], ["sub", 10], ["spear", 3]]: for i in range(1, q[1] + 1): names.append("%s%d" % [q[0], i])
	if args.has("only"): names = names.filter(func(n: String) -> bool: return n.begins_with(args.only))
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
		elif n.begins_with("boat"): r.scale *= 1.05; r.basis = Basis(Vector3.RIGHT, 0.42) * Basis(Vector3.UP, 0.95) * Basis.from_scale(r.scale)
		else: r.scale *= 0.8; r.basis = Basis(Vector3.RIGHT, 0.2) * Basis(Vector3.UP, PI + 0.45) * Basis.from_scale(r.scale)
		await frames(4); await RenderingServer.frame_post_draw; var im := vp.get_texture().get_image(); im.resize(256, 256, Image.INTERPOLATE_LANCZOS); im.save_png(ProjectSettings.globalize_path("res://assets/ui/th_%s.png" % n)); r.queue_free(); print("SNAP ", n)
	if args.has("only"): return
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
	Game.peel(Game.add_fish("bream", 1.6, 70.0)); for r: Dictionary in Game.s.rings: Game.toggle_equip(r.id)
	check("equip cap", Game.s.equip.size() == Db.EQUIP_MAX); await tap(h.b_bag.center()); await wait(0.8); check("bag button opens bag", m.book is Books.Bag); m.back(); await wait(0.6); await tap(h.b_pause.center()); await wait(0.8); check("pause button opens pause", m.book is Books.Pause); m.back(); await wait(0.6); m.back(); await wait(0.9); check("back opens pause", m.book != null and get_tree().paused); m.back(); await wait(0.6); check("back resumes", m.book == null and not get_tree().paused)
	m._want("bag"); await wait(0.7); m.book.go(1); await wait(0.6); await snap("e_rings"); m.book._merge_all(); await wait(1.6); await snap("e_merged"); m.book._best(); await wait(0.5); await snap("e_best"); m.book.go(2); await wait(0.6); await snap("e_gear"); m.back(); await wait(0.6); m._want("shop"); await wait(0.6); m.book.go(1); await wait(0.6); await snap("e_shopboat"); m.book.go(2); await wait(0.5); await snap("e_shopdive"); m.book.go(3); await wait(0.6); await snap("e_shopsub"); m.back(); await wait(0.6)
	m._want("pause"); await wait(0.5); m._pause_act("title"); await wait(2.4); m._title_pick("codex"); await wait(0.8); await snap("e_codex"); m.book.go(1); await wait(0.6); await snap("e_codex_fish"); m.book.go(5); await wait(0.6); await snap("e_codex_sub"); m.back(); await wait(0.5)
	m._title_pick("save"); await wait(0.6); Game.erase(2); check("erase removes the slot", Game.slot_info(2).is_empty()); m.back(); await wait(0.5); check("title after erase", m.title != null and m.book == null)

func _gallery() -> void: ## contact sheet of models: --set=fish|boat|sub|misc
	main().fade.visible = false; var L := CanvasLayer.new(); L.layer = 50; add_child(L); var bg := ColorRect.new(); bg.color = Color(0.02, 0.05, 0.07); Ui.full(bg); L.add_child(bg); var gr := GridContainer.new(); gr.columns = int(args.get("cols", "4")); Ui.full(gr); L.add_child(gr); var v := get_viewport().get_visible_rect().size; var set: String = args.get("set", "fish"); var names: Array = []
	match set:
		"fish": names = Db.FISH_ORDER.slice(5)
		"boat": for i in range(1, 11): names.append("boat%d" % i)
		"sub": for i in range(1, 11): names.append("sub%d" % i)
		"misc": names = ["spear1", "spear2", "spear3", "bolt"]
	if args.has("n"): names = Array(String(args.n).split(","))
	var rows := ceili(names.size() / float(gr.columns))
	for n: String in names:
		var s := Showcase.new(); s.custom_minimum_size = Vector2(v.x / gr.columns - 6, v.y / rows - 6); gr.add_child(s); if set == "fish": s.fish(n)
		else: s.model(n)
		s.idle = 0.0; s.hold = true
	await frames(40); await snap("g_" + set)

func _rich(slot: int) -> void: ## a player who owns everything, for tests
	for i in 3: Game.erase(i + 1)
	Game.codex = Game.BLANK.duplicate(true); await main().enter(slot); await wait(0.5); Game.s.money = 999999
	for k: String in ["rod", "boat", "gear", "spear", "sub"]: for i in Db.table(k).size(): Game.buy(k, i)
	for q: Array in [["bream", 1.4], ["mackerel", 1.3], ["crab", 1.2], ["eel", 1.2], ["diver", 1.3]]: Game.peel(Game.add_fish(q[0], q[1], 50.0))
	Game.equip_best(); main().player.refresh(); await wait(0.3)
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
	check("old save opens", Game.s.money == 777 and Game.s.rings[0].st == 0 and Game.s.v == 2 and Game.s.equip == [2]); check("old save gets levels", Game.s.lv == 2 and Game.s.xp == 150); check("old save mask in codex", Game.codex.gear.has("mask")); Game.save_game(); Game.start(2); check("levels only once", Game.s.lv == 2 and Game.s.xp == 150)
	for s: String in Db.FISH_ORDER: check("assets " + s, ResourceLoader.exists("res://assets/models/fish_%s.glb" % s) and ResourceLoader.exists(Books.fish_tex(s)))
	for k: String in ["rod", "boat", "sub", "spear", "gear"]: for i in Db.table(k).size(): if not ResourceLoader.exists(Books.gear_thumb(k, i)) or not ResourceLoader.exists("res://assets/models/%s.glb" % Books.gear_model(k, i)): check("assets %s %d" % [k, i], false)
	for d in [2, 5, 10, 30, 60, 100, 150, 199, 210, 300, 500, 700, 900, 999]: check("something lives at %d m" % d, d < 4 or not Db.species(d).is_empty())
	Game.active = false; for i in 3: Game.erase(i + 1)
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
	await snap("h_mimic1"); check("disguised as a rock", q.camo > 0.9); q.flee = 0.5; for i in 60: look.call(); await frames(1)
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
