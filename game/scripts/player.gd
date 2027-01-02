class_name Player extends CharacterBody3D
## Third-person walk / run / jump / swim, boarding, and the camera.
var world: World
var hud: Hud
var rig: Rig
var cam: Camera3D
var boat: Boat
var aboard := false
var yaw := PI ## camera yaw; PI looks out to sea
var pitch := -0.20
var face := PI
var run := false
var fishing: Fishing
var dive: Dive ## set while under water
var trial: Trial ## set while 渡劫
var tag: Label3D ## 1轉 56LV 首航清算 name, over the head
var rings: Array[RingFx] = []
var ring_show := 0.0
var _vy := 0.0; var _cpos := Vector3.ZERO; var _clook := Vector3.ZERO; var _snap := true; var _dist := 4.4; var _step := 0.0; var _air := 0.0; var _swim := false
const WALK := 3.4
const RUN := 6.4
func setup(w: World, h: Hud) -> void:
	world = w; hud = h; var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.28; s.height = 1.45; c.shape = s; c.position.y = 0.73; add_child(c); floor_max_angle = deg_to_rad(50); floor_snap_length = 0.35
	rig = Rig.new(); add_child(rig); rig.setup("player"); cam = Camera3D.new(); cam.fov = 60.0; cam.near = 0.08; cam.far = 2800.0; add_child(cam); cam.top_level = true; cam.make_current(); fishing = Fishing.new(); add_child(fishing); fishing.setup(self); fishing.lure = Lure.new(); w.add_child(fishing.lure); fishing.lure.setup(self)
	position = Vector3(0.6, Sea.ground(0.6, 14.0) + 0.1, 14.0); Game.changed.connect(refresh); Net.changed.connect(refresh); tag = Label3D.new(); tag.font = Ui.bold(); tag.font_size = 72; tag.outline_size = 22; tag.pixel_size = 0.0028; tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED; tag.modulate = Color("#fff3c4"); tag.outline_modulate = Color(0.02, 0.09, 0.13, 0.9); tag.position.y = 1.86; tag.visible = false; add_child(tag); refresh()
func stand() -> Vector3: ## where the angler works on this hull
	var v: Vector3 = Db.BOATS[boat.kind].stand; if boat.kind >= 2: v.x *= fishing.hand
	return v
# ---- 下潛
func can_dive() -> bool: return dive == null and fishing.state == "idle" and (aboard or _swim)
func dive_ok(k: int) -> String: ## why not, or "" when everything is ready
	var c := boat.position if aboard else global_position; var need := 1.0 if k < 0 else 4.0
	if k < 0 and not Game.s.gear.has("mask"): return "要有潛水鏡才能下潛，先去跟商人買"
	if Sea.depth(c.x, c.z) < need: return "水深 %d 公尺以上才能下潛" % int(need)
	return ""
func begin_dive(k: int) -> void:
	var at := global_position; var r: float = 0.42 if k < 0 else Db.SUBS[k].R + 0.35
	if aboard: boat.vel = Vector3.ZERO; at = boat.global_transform * Vector3(boat._side() + 1.2 + r, 0, 0); if Sea.depth(at.x, at.z) < r * 2.0 + 0.6: at = boat.position
	rig.visible = false; fishing.visible = false; fishing.set_process(false); velocity = Vector3.ZERO; run = false; pitch = -0.25; dive = Dive.new(); world.add_child(dive); dive.setup(self, k, Vector3(at.x, -r - (0.7 if k < 0 else 1.6), at.z))
func end_dive() -> void: ## the boat comes over to pick the diver up
	var at := dive.pos; dive.close(); dive = null; rig.visible = true; fishing.visible = true; fishing.set_process(true); _snap = true; pitch = -0.2; ring_show = 0.0
	if aboard and Sea.depth(at.x, at.z) > 1.8: boat.position = Vector3(at.x, 0, at.z); boat.vel = Vector3.ZERO
	if not aboard: global_position = Vector3(at.x, -0.95, at.z); _vy = 0.0
	Sfx.play("splash"); Game.save_game()
func refresh() -> void:
	tag.text = ("%d轉 " % Game.s.turns if Game.s.turns > 0 else "") + "%dLV" % Game.s.lv + ("　" + Db.BADGES[Net.badge()] if Net.badge() > 0 else "") + ("　" + Net.my_name() if Net.my_name() != "" else "")
	if Game.s.boat >= 0 and (boat == null or boat.kind != Game.s.boat):
		if boat == null: boat = Boat.new(); world.add_child(boat); boat.setup(Game.s.boat, world); boat.moor()
		else: boat.setup(Game.s.boat, world); if not aboard: boat.moor()
	var eq := Game.equipped(); while rings.size() > eq.size(): rings.pop_back().queue_free()
	for i in eq.size():
		if i >= rings.size(): var r := RingFx.create(eq[i].g, 0.62, true, eq[i].st); add_child(r); rings.append(r); ring_show = maxf(ring_show, 3.5)
		elif rings[i].grade != eq[i].g or rings[i].stars != eq[i].st: rings[i].set_grade(eq[i].g, eq[i].st)
func home(at := Vector3.INF) -> void: ## 回島: straight back to the pier without sailing
	if dive: dive.close(); dive = null; rig.visible = true; fishing.visible = true; fishing.set_process(true); ring_show = 0.0
	if boat: boat.moor()
	aboard = false; run = false; velocity = Vector3.ZERO; _vy = 0.0; global_position = at if at != Vector3.INF else Vector3(0.2, 1.12, clampf(boat.position.z, World.DOCK_Z + 2.0, World.DOCK_Z + 15.0)); face = 0.0; yaw = 0.0; pitch = -0.2; _snap = true; Game.save_game()
func wake() -> void: ## after fainting: at the own front door, or next to the camp fire
	var h: bool = Game.s.house > 0; var at := World.DOOR + (World.DOOR - World.HOUSE).normalized() * 1.0 if h else World.CAMP + Vector3(-2.0, 0, -0.6); at.y = Sea.ground(at.x, at.z) + 0.15; home(at); var d := (World.HOUSE if h else World.CAMP) - at; yaw = atan2(-d.x, -d.z); face = yaw
func away() -> bool: return aboard and boat != null and (dive != null or Vector2(boat.position.x - World.MOOR.x, boat.position.z - World.MOOR.z).length() > 24.0)
func near(p: Vector3, d: float) -> bool: return Vector2(global_position.x - p.x, global_position.z - p.z).length() < d
func context() -> Dictionary: ## the single contextual action offered by the HUD
	if dive: return {id = "surface", text = "回到船上" if aboard else "回到水面"} if dive.state == "idle" else {}
	if fishing.state != "idle": return {}
	if aboard:
		var m := world.trench.near_seller(boat.position, Trench.TRADE + boat.half() * 0.6) if world.trench else -1; if m >= 0: return {id = "trade", text = "和海上商人交易", at = m}
		if near(World.MOOR, 6.5) or Sea.depth(boat.position.x, boat.position.z) < 1.35: return {id = "leave", text = "上岸"}
		return {}
	if boat and near(boat.position, boat.half() + 2.1): return {id = "board", text = "上船"}
	if boat and near(Vector3(0, 0, World.DOCK_Z + 14.0), 4.0): return {id = "call", text = "把船拉回碼頭"}
	if near(World.STALL, 4.6): return {id = "shop", text = "和商人交談"}
	if near(World.ALTAR, 2.5) and global_position.y > World.ALTAR.y - 0.6: return {id = "altar", text = "渡劫"}
	if Crew.visiting(): # the buildings belong to somebody else
		for q: Array in [[World.DOOR, 2.7, world._built > 0, "房子"], [World.aqua_door(), 2.6, world._aq > 0, "水族館"], [World.SUSHI, 4.2, world._su >= 0, "壽司店"]]: if q[2] and near(q[0], q[1]): return {id = "look", text = "%s的%s" % [Crew.host_name(), q[3]]}
	elif near(World.DOOR, 2.7) and absf(global_position.y - World.DOOR.y) < 1.6: return {id = "house", text = "回家" if Game.s.house > 0 else "看看空地"}
	if near(World.desk(), 2.3) and absf(global_position.y - World.GUILD.y) < 1.6: return {id = "guild", text = "接任務"}
	if near(World.reborn_at(), 2.8) and absf(global_position.y - World.GUILD.y) < 1.8: return {id = "reborn", text = "重生臺"}
	if not Crew.visiting() and near(World.aqua_door(), 2.6) or not Crew.visiting() and (not Game.s.aqua and near(World.AQUA, 4.6)): return {id = "aqua", text = "水族館" if Game.s.aqua else "看看空地"}
	if not Crew.visiting() and absf(global_position.y - World.SUSHI.y) < 1.6:
		var l: int = Game.s.shop.lv; var q := (global_position - World.SUSHI).rotated(Vector3.UP, -World.SUSHI_ROT)
		if l < 0 and near(World.SUSHI, 5.0): return {id = "sushi", text = "看看空地"}
		if l >= 0 and absf(q.z - 0.73) < 1.9 and absf(q.x) < 4.4: return {id = "serve", text = "上菜"} if q.x < 2.2 and not Game.waiting().is_empty() and Game.plates() > 0 else {id = "sushi", text = "壽司店"}
	if near(World.CAMP, 2.9): return {id = "cook", text = "煮魚"}
	return {}
func act(id: String) -> void:
	match id:
		"surface": dive.surface()
		"board": aboard = true; velocity = Vector3.ZERO; Sfx.play("wood"); yaw = boat.yaw; run = false
		"call": boat.moor(); Sfx.play("splash")
		"leave":
			aboard = false; Sfx.play("wood"); _snap = false
			if near(World.MOOR, 6.5): global_position = Vector3(0.2, 1.12, clampf(boat.position.z, World.DOCK_Z + 2.0, World.DOCK_Z + 15.0))
			else:
				var o := -Vector3(boat.position.x, 0, boat.position.z).normalized(); var p := boat.position
				for i in 60: p += o * 0.35; if Sea.depth(p.x, p.z) < 0.1: break
				global_position = Vector3(p.x, Sea.ground(p.x, p.z) + 0.15, p.z)
		"shop", "cook", "altar", "house", "guild", "reborn", "aqua", "sushi", "trade": hud.open_panel(id)
		"look": Game.toast.emit("這是%s蓋的。你自己的在自己的島上" % Crew.host_name(), "info")
		"serve": var n := Game.serve(); if n > 0: Sfx.play("serve"); Sfx.play("coin", 0.7); hud.pop("＋%s 元" % Db.cash(n)); rig.kick = 1.0
func _physics_process(dt: float) -> void:
	if aboard or dive or trial: return
	var st := hud.stick(); var b := Basis(Vector3.UP, yaw); var dir := b * Vector3(st.x, 0, st.y); var k := minf(st.length(), 1.0); var dep := Sea.depth(position.x, position.z); var surf := Sea.height(position.x, position.z)
	var was := _swim; _swim = dep > 0.95 and position.y < surf - 0.55 and position.y < 0.6
	if _swim and not was: Sfx.play("splash"); Fx.splash(world, Vector3(position.x, surf, position.z), 0.8)
	var top := (RUN if run else WALK) * (1.0 + Game.stat("agile") / 100.0) * (0.45 if _swim else 1.0); var hv := Vector3(velocity.x, 0, velocity.z).lerp(dir * top, 1.0 - exp(-dt * (11.0 if is_on_floor() else 4.0)))
	if _swim: _vy = lerpf(_vy, (surf - 0.92 - position.y) * 6.0, 1.0 - exp(-dt * 6.0))
	elif is_on_floor(): _air = 0.0; _vy = maxf(_vy, -1.0) if _vy > 0.1 else -1.0
	else: _air += dt; _vy -= 17.0 * dt
	if hud.take_jump() and (_air < 0.12 or _swim) and _vy < 1.0: _vy = 6.6 if not _swim else 4.4; _air = 1.0; Sfx.play("jump")
	velocity = Vector3(hv.x, _vy, hv.z); var before := is_on_floor(); move_and_slide()
	if is_on_floor() and not before and _vy < -5.0: Sfx.play("step_sand")
	if Vector2(position.x, position.z).length() > 88.0: var p := Vector2(position.x, position.z).normalized() * 88.0; position.x = p.x; position.z = p.y
	if position.y < -12.0: position = Vector3(0.6, 3.0, 14.0)
	var sp := Vector2(velocity.x, velocity.z).length(); if k > 0.1: face = lerp_angle(face, atan2(-dir.x, -dir.z), 1.0 - exp(-dt * 12.0))
	rig.rotation.y = face; rig.speed = sp; rig.mode = "swim" if _swim else ("air" if _air > 0.14 else ("move" if sp > 0.35 else "idle"))
	if sp > 0.5 and is_on_floor() and not _swim:
		_step += dt * (5.5 + sp * 1.15) / PI
		if _step > 1.0: _step -= 1.0; Sfx.play("step_wood" if absf(position.x) < 1.2 and position.z > World.DOCK_Z - 0.5 else ("step_water" if position.y < 0.05 else ("step_sand" if position.y < 1.5 else "step_grass")), 0.55)
func _process(dt: float) -> void:
	tag.visible = (Game.s.turns > 0 or Net.named()) and not hud.telling() and trial == null and dive == null and fishing.state == "idle" and cam.global_position.distance_squared_to(global_position + Vector3(0, 1.5, 0)) > 5.0
	if trial: _rings(dt); return
	var lk := hud.take_look(); yaw = wrapf(yaw - lk.x * 0.0042, -PI, PI); pitch = clampf(pitch - lk.y * 0.0032, -1.05 if dive == null else -1.35, 0.42 if dive == null else 1.15)
	if dive:
		if not hud.locked: dive.step(dt)
		global_position = dive.pos - Vector3(0, 0.75, 0); _rings(dt); return
	if aboard and boat:
		var d: Dictionary = Db.BOATS[boat.kind]; var fish := fishing.state != "idle"; var st := hud.stick() if not fish else Vector2.ZERO; boat.drive(Basis(Vector3.UP, yaw) * Vector3(st.x, 0, st.y), dt)
		var seat: Vector3 = stand() if fish else d.seat; global_position = boat.global_transform * seat
		if fish: rig.global_basis = Basis(Vector3.UP, fishing.aim_yaw)
		else: rig.global_basis = boat.global_basis.orthonormalized(); rig.mode = "hold" if boat.kind >= 2 else "sit"
		if boat.vel.length() > 1.0 and not fish and lk == Vector2.ZERO: yaw = lerp_angle(yaw, boat.yaw, 1.0 - exp(-dt * 0.55 * clampf(st.length(), 0, 1)))
	_camera(dt); _rings(dt); Mats.lib.grass.set_shader_parameter("player", global_position)
func _camera(dt: float) -> void:
	var head := global_position + Vector3(0, 1.32, 0); var want: Vector3; var look: Vector3; var fov := 60.0
	if fishing.state != "idle":
		var f := Vector3(-sin(fishing.aim_yaw), 0, -cos(fishing.aim_yaw)); var r := Vector3(-f.z, 0, f.x); var pull := fishing.strain; head = Vector3(global_position.x, lerpf(global_position.y, 0.0, 0.75) + 1.32, global_position.z)
		var k3 := clampf(boat.half() - 1.75, 0.0, 2.2) * 0.42 if boat else 0.0; var tall := boat != null and boat.kind >= 5; if tall: k3 = 0.15 # working decks are crowded: come closer and look over the gear
		want = head - f * (3.0 + k3 - pull * 0.25) - r * (1.15 if not tall else 0.55) + Vector3(0, 0.80 + k3 * 0.4 if not tall else 1.45, 0); look = head + f * 4.2 - r * 0.62 + Vector3(0, -0.42, 0); fov = 58.0 - pull * 3.0
		if fishing.state == "fight": want += Vector3(sin(Sea.time * 31.0), cos(Sea.time * 27.0), 0) * 0.012 * pull
	else:
		var dist := (3.2 + boat.half() * 2.0) if aboard else 4.3; var up := (0.3 + boat.half() * 0.32) if aboard else 0.12; var q := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch); look = head + Vector3(0, up + (0.0 if aboard else 0.62 * smoothstep(3.4, 1.4, _dist)), 0); var d := q * Vector3(0, 0, 1) # pushed close by a wall: look over the hat
		if not aboard:
			var rq := PhysicsRayQueryParameters3D.create(look, look + d * (dist + 0.3)); rq.exclude = [get_rid()]; var h := get_world_3d().direct_space_state.intersect_ray(rq); if h: dist = maxf(0.9, look.distance_to(h.position) - 0.3)
		_dist = minf(dist, lerpf(_dist, dist, 1.0 - exp(-dt * 4.0))) if not aboard else lerpf(_dist, dist, 1.0 - exp(-dt * 3.0)); want = look + d * _dist
		var gy := maxf(Sea.ground(want.x, want.z) + 0.35, Sea.height(want.x, want.z) + 0.35); want.y = maxf(want.y, gy)
	if _snap: _cpos = want; _clook = look; _snap = false
	var k := 1.0 - exp(-dt * (5.0 if fishing.state != "idle" else 16.0)); _cpos = _cpos.lerp(want, k); _clook = _clook.lerp(look, k); cam.global_position = _cpos
	if _cpos.distance_to(_clook) > 0.05: cam.look_at(_clook)
	cam.fov = lerpf(cam.fov, fov, 1.0 - exp(-dt * 4.0))
func _rings(dt: float) -> void:
	ring_show = maxf(0.0, ring_show - dt); var on := 1.0 if fishing.state == "fight" or (dive and dive.state == "fight") else clampf(ring_show, 0.0, 1.0); var big := 1.0 if dive == null or dive.sub < 0 else float(dive._S.R) * 1.9 + float(dive._S.get("twin", 0.0))
	for i in rings.size():
		var r := rings[i]; var f := lerpf(r.get_meta("f", 0.0), on, 1.0 - exp(-dt * 5.0)); r.set_meta("f", f); r.visible = f > 0.02
		if not r.visible: continue
		var h := 0.16 + (i + 0.5) / maxf(rings.size(), 1) * 1.05 + sin(Sea.time * 1.3 + i) * 0.02; r.position = Vector3(0, lerpf(0.02, h, f) if big == 1.0 else 0.75 + (h - 0.68) * big, 0); r.rotation = Vector3(sin(Sea.time * 0.7 + i * 1.7) * 0.07, Sea.time * (0.5 if i % 2 == 0 else -0.5) + i, cos(Sea.time * 0.6 + i) * 0.07); r.scale = Vector3.ONE * (0.60 + 0.05 * (i % 2)) * (1.0 + rig.kick * 0.10) * big; r.setp("fade", f * (0.75 + rig.kick * 0.5))
