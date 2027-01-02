extends Node
## 一起玩: one WebSocket to an island. While playing, everybody with friends keeps the own island open; joining a friend means talking to his instead.
## Each one catches, sells and saves for himself. Shared are the sight of each other, the time of day and the buildings of the host.
signal changed ## somebody came or left
signal kicked(why: String) ## a visit ended without being asked for
signal spoke(id: int, name: String, text: String) ## a message that came in through the island
const RATE := 0.2
var ws: WebSocketPeer
var host := 0 ## whose island the socket belongs to, 0 = none
var mates := {} ## id -> Mate
var ready_ := false ## the other side said hello
var away := {} ## the island of the host while visiting: {name, clock, home, aqua, tank, sushi}
var _here := false ## standing on the other island
var _t := 0.0; var _still := 0.0; var _wt := 0.0; var _last := ""; var _retry := 2.0; var _wait := 8.0; var _poll := 1.0; var _said := {}; var _fish := 0.0; var _look := ""
func me() -> int: return int(Net.me.get("id", -1)) if Net.named() else -1
func visiting() -> bool: return host != 0 and host != me() and ready_
func host_name() -> String: return str(away.get("name", ""))
func main() -> Node: return get_tree().current_scene
func _world() -> World: var m := main(); return m.world if m and "world" in m else null
func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS; Game.changed.connect(func() -> void: _wt = minf(_wt, 0.6))

func _notification(w: int) -> void: ## in the background the main loop stands still: better gone than frozen in front of a friend
	if w == NOTIFICATION_APPLICATION_PAUSED and ws: ws.close(1000, "pause"); ws.poll()
func _open(id: int) -> void:
	_shut(); host = id; ready_ = false; ws = WebSocketPeer.new(); ws.handshake_headers = PackedStringArray(["Authorization: Bearer " + str(Net.me.get("token", ""))]); ws.heartbeat_interval = 20.0; ws.inbound_buffer_size = 1 << 17
	if ws.connect_to_url(Net.base.replace("http", "ws") + "/v1/room?host=%d" % id) != OK: ws = null; host = 0
func _shut() -> void:
	if ws: ws.close(); ws = null
	host = 0; ready_ = false; _last = ""; for id: int in mates: if is_instance_valid(mates[id]): mates[id].gone()
	mates.clear(); changed.emit()
func visit(f: Dictionary) -> String: ## "" when standing on his island, otherwise what went wrong
	if Net.base == "" or not Net.named(): return "連不上網路，等一下再試"
	_open(int(f.id)); var t0 := Time.get_ticks_msec(); while ws and not ready_ and Time.get_ticks_msec() - t0 < 9000: await get_tree().process_frame
	if not ready_: _shut(); _retry = 2.0; return "%s現在不在自己的島上，或是島上已經滿了" % f.name
	t0 = Time.get_ticks_msec(); while ready_ and away.is_empty() and Time.get_ticks_msec() - t0 < 5000: await get_tree().process_frame
	if not ready_: return "連線斷了，等一下再試"
	if away.is_empty(): away = {name = f.name}
	away.name = f.name; _here = true; _look = ""; _island(away); return ""
func leave() -> void: _here = false; away = {}; _shut(); _retry = 1.0; _dress()
func stop() -> void: _here = false; away = {}; _shut(); _retry = 2.0; _wait = 8.0 ## back to the title
func _dress() -> void: ## the buildings of whoever lives here
	var w := _world(); if w == null: return
	w.host = {} if away.is_empty() else {home = clampi(int(away.get("home", 0)), 0, Db.HOUSES.size()), aqua = away.get("aqua", false) == true, tank = _tank(away.get("tank", [])), sushi = clampi(int(away.get("sushi", -1)), -1, Db.SUSHI.size() - 1)}; w._house(); w._aqua(); w._sushi()
static func _tank(a: Variant) -> Array:
	var out := []; if a is Array: for f: Variant in a: if f is Array and f.size() == 2 and f[0] is String and Db.FISH.has(f[0]) and out.size() < Db.TANK_MAX: out.append({id = "%s%d" % [f[0], out.size()], sp = f[0], mut = clampi(int(f[1]), 0, 3)})
	return out
func send(m: Dictionary) -> void: if ws and ready_: ws.send_text(JSON.stringify(m))
func say(id: int, text: String, n: int) -> void: ## written to a friend who is here: he sees it over the head at once
	if mates.has(id): send({t = "e", k = "say", text = text, n = n, to = id})
func caught(f: Dictionary) -> void: if not mates.is_empty() and f.has("sp"): send({t = "e", k = "fish", sp = f.sp, cm = f.cm, mut = f.get("mut", 0)})
func kick(id: int) -> void: send({t = "k", to = id})

func _process(dt: float) -> void:
	_fish = maxf(0.0, _fish - dt); if ws == null: _idle(dt); return
	ws.poll(); var st := ws.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN: while ws and ws.get_available_packet_count() > 0: _hear(ws.get_packet().get_string_from_utf8())
	elif st == WebSocketPeer.STATE_CLOSED: _lost(); return
	if visiting(): _poll -= dt; if _poll < 0.0: _poll = 60.0; Net.fetch_friends() # messages of others arrive at the own island, which is closed now
	if ws and ready_ and not mates.is_empty(): _talk(dt)
func _idle(dt: float) -> void: ## open the own island again, a little later every time it does not work
	if not Game.active or not Net.named() or Net.base == "" or _world() == null: return
	if Net.friends.is_empty(): _poll -= dt; if _poll < 0.0: _poll = 90.0; Net.fetch_friends()
	if Net.friends.is_empty(): return
	_retry -= dt; if _retry < 0.0: _retry = _wait; _wait = minf(_wait * 2.0, 90.0); _open(me())
func _lost() -> void:
	var was := visiting(); var code := ws.get_close_code(); var nm := host_name(); ws = null; _shut(); if not was: _retry = maxf(_retry, 30.0) if code == 4001 else _retry; return
	_here = false; away = {}; _dress(); _retry = 2.0; kicked.emit({4002: "%s離線了，回到自己的島" % nm, 4003: "回到自己的島了"}.get(code, "連線斷了，回到自己的島"))
func _hear(t: String) -> void:
	var j := JSON.new(); if j.parse(t) != OK or not (j.data is Dictionary): return
	var m: Dictionary = j.data; var id := int(m.get("id", 0)) if m.get("id") is float or m.get("id") is int else 0
	match str(m.get("t", "")):
		"hi": ready_ = true; _wait = 8.0; _look = ""; for a: Variant in m.get("all", []): if a is Dictionary: _come(a)
		"in": _come(m); _look = ""; if id != host: Game.toast.emit("%s來了" % str(m.get("name", "")), "good"); Sfx.play("join")
		"out": var nm := str(m.get("name", "")); if mates.has(id): mates[id].gone(); mates.erase(id); changed.emit(); if id != host: Game.toast.emit("%s回去了" % nm, "info")
		"s": if mates.has(id) and is_instance_valid(mates[id]): mates[id].feed(m)
		"w": if id == host and host != me(): _island(m)
		"e": _event(id, m)
		"chat": _heard(id, str(m.get("name", "")), str(m.get("text", "")), int(m.get("n", 0)))
		"ask": Net.fetch_friends(); Game.toast.emit("%s想加你為朋友" % str(m.get("name", "")), "info"); Sfx.play("message")
		"friend": Net.fetch_friends(); Game.toast.emit("你和%s是朋友了" % str(m.get("name", "")), "good"); Sfx.play("join")
		"kick": Net.fetch_friends()
func _come(a: Dictionary) -> void:
	var id := int(a.get("id", 0)); var w := _world(); if id == 0 or id == me() or w == null or mates.size() > 6: return
	if mates.has(id): mates[id].gone()
	var q := Mate.new(); w.add_child(q); q.setup(w, {id = id, name = str(a.get("name", "")).left(12), badge = clampi(int(a.get("badge", 0)), 0, 3), turns = int(a.get("turns", 0)), host = a.get("host", false)}); mates[id] = q; _last = ""; _wt = 0.0; changed.emit()
func _island(m: Dictionary) -> void:
	var nm := host_name(); away = m; away.name = nm; if not _here: return
	if m.get("clock") is float: Game.set_clock(clampf(m.clock, 0.0, 23.99))
	var k := JSON.stringify([m.get("home"), m.get("aqua"), m.get("tank"), m.get("sushi")]); if k != _look: _look = k; _dress()
func _event(id: int, m: Dictionary) -> void:
	if not mates.has(id): return
	var q: Mate = mates[id]; var nm := str(q.info.name)
	match str(m.get("k", "")):
		"fish": var sp := str(m.get("sp", "")); if Db.FISH.has(sp) and _fish <= 0.0: _fish = 3.0; Game.toast.emit("%s抓到了%s（%.0f 公分）" % [nm, Db.FISH[sp].name, clampf(float(m.get("cm", 0)), 0.0, 9999.0)], "info")
		"say": _heard(id, nm, str(m.get("text", "")), int(m.get("n", 0)))
func _heard(id: int, nm: String, text: String, n: int) -> void: ## the same message can come from the server and from the island
	if n > 0 and _said.has(n): return
	_said[n] = 1; text = text.left(130); if mates.has(id): mates[id].say(text)
	spoke.emit(id, nm, text)
func _talk(dt: float) -> void:
	var m := main(); if m.player == null: return
	_t -= dt; _still -= dt; _wt -= dt
	if _t <= 0.0:
		_t = RATE; var s := _mine(m.player); var k := JSON.stringify(s); if k != _last or _still <= 0.0: _last = k; _still = 2.0; ws.send_text(k)
	if host == me() and _wt <= 0.0: _wt = 10.0; ws.send_text(JSON.stringify({t = "w", clock = snappedf(Game.s.clock, 0.01), home = Game.s.home, aqua = Game.s.aqua, sushi = Game.s.shop.lv, tank = Game.s.tank.map(func(f: Dictionary) -> Array: return [f.sp, f.get("mut", 0)])}))
func _mine(p: Player) -> Dictionary:
	var g := p.global_position; var fish: bool = p.fishing.state != "idle"; var b := p.boat; var f: float = p.fishing.aim_yaw if fish else (p.dive._face if p.dive else (b.yaw if p.aboard and b else p.face)); var r := func(x: float) -> float: return snappedf(x, 0.02)
	return {t = "s", p = [r.call(g.x), r.call(g.y), r.call(g.z)], q = [r.call(b.position.x), r.call(b.position.z), r.call(b.yaw)] if b else [0, 0, 0], f = r.call(wrapf(f, -PI, PI)), m = p.rig.mode, v = snappedf(p.rig.speed if not p.dive else p.dive.vel.length(), 0.1), b = b.kind if b else -1, o = 1 if p.aboard else 0, u = p.dive.sub if p.dive else -2, r = Game.s.rod if fish else -1, l = Game.s.lv, g = Game.s.turns}
func hull() -> Vector4: ## the nearest boat of somebody else, so the sea is not drawn inside it
	var c := get_viewport().get_camera_3d(); var best := 400.0; var out := Vector4.ZERO; if c == null: return out
	for id: int in mates: var q: Mate = mates[id]; if is_instance_valid(q) and q.visible and q._boat >= 0 and q._bpos.distance_to(c.global_position) < best: best = q._bpos.distance_to(c.global_position); out = Vector4(q._bpos.x, q._bpos.z, q._byaw, Db.BOATS[q._boat].half)
	return out
