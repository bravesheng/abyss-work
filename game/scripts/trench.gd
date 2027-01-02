class_name Trench extends Node3D
## What stands in 沉鐘海溝: 海上商人 every 500 to 600 metres, and the drowned towers whose bells wake 沉鐘守墓魚.
## Everything is placed by a formula; only what is close to the camera really exists.
const SELLERS := 47
const RING := 4180.0
const TOWERS := 15
const SHOW := 520.0
const TRADE := 9.0 ## metres between the two hulls
const FAR := 62.0 ## a cast this close to a ringing tower reaches the grave keeper
const WAKE := 32.0 ## seconds he stays awake
var world: World
var live := {} ## "m12" / "t3" -> {node, at, ...}
var quiet := {} ## tower -> Sea.time when its bell may ring again
var ring_t := 11.0
var ringing := -1
var left := 0.0 ## seconds the tower at `ringing` keeps him awake
var _tick := 0.0
var _far := 6.0
var _told := false
static func seller_at(i: int) -> Vector3: var a := TAU * i / SELLERS; var r := RING + 180.0 * sin(i * 0.9 + 0.6); return Vector3(cos(a) * r, 0, sin(a) * r)
static func tower_at(i: int) -> Vector3: var a := TAU * (i + 0.5) / TOWERS + 0.05 * sin(i * 2.3); var r := 4520.0 + 110.0 * sin(i * 1.7); return Vector3(cos(a) * r, 0, sin(a) * r)
func setup(w: World) -> void: world = w
func near_seller(p: Vector3, d: float) -> int: ## -1 when nobody is there
	var a := fposmod(atan2(p.z, p.x), TAU); var i := int(round(a / TAU * SELLERS)); for k: int in [i, i + 1, i - 1]: var j := posmod(k, SELLERS); var q := seller_at(j); if Vector2(p.x - q.x, p.z - q.z).length() < d: return j
	return -1
func near_tower(p: Vector3, d: float) -> int:
	for i in TOWERS: var q := tower_at(i); if Vector2(p.x - q.x, p.z - q.z).length() < d: return i
	return -1
func awake(at: Vector3) -> bool: return left > 0.0 and ringing >= 0 and near_tower(at, FAR) == ringing
func hush(_at: Vector3) -> void: quiet[ringing] = Sea.time + 240.0; left = 0.0; ringing = -1; ring_t = 30.0
func block(n: Vector3, h: float) -> Vector3: ## hulls slide around towers and merchants
	for k: String in live:
		var o: Dictionary = live[k]; var r: float = o.r + h * 0.55; var d := Vector2(n.x - o.at.x, n.z - o.at.z); if d.length() < r: d = (d.normalized() if d.length() > 0.01 else Vector2.RIGHT) * r; n.x = o.at.x + d.x; n.z = o.at.z + d.y
	return n
func _make(k: String, at: Vector3) -> Dictionary:
	var n := Node3D.new(); add_child(n); n.position = at; var o := {node = n, at = at, r = 3.1, ph = at.x * 0.37}
	if k[0] == "m":
		var b := Mats.model("seashop"); n.add_child(b); var s := Rig.new(); s.setup("seller"); n.add_child(s); s.position = Vector3(0, -0.14, 0.1); s.scale = Vector3.ONE * 1.16; s.mode = "merchant"; s.t = at.z; o.rig = s; o.r = 3.3; n.rotation.y = at.x
		var li := OmniLight3D.new(); li.light_color = Color(0.62, 1.0, 0.70); li.light_energy = 2.0; li.omni_range = 11.0; li.position = Vector3(0, 2.2, -1.6); li.light_specular = 0.4; n.add_child(li)
	else:
		var t := Mats.model("belfry", {"rock": "stone"}); n.add_child(t); t.rotation = Vector3(0.075 * sin(o.ph), at.z, 0.085 * cos(o.ph)); o.bell = t.find_child("Bell", true, false); o.r = 3.6
		var li := OmniLight3D.new(); li.light_color = Color(0.50, 1.0, 0.72); li.light_energy = 2.4; li.omni_range = 15.0; li.position = Vector3(0, 7.6, 0); n.add_child(li)
	for mi in Mats.find_meshes(n): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o
func _process(dt: float) -> void:
	if world == null or world.under: return
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	var c := cam.global_position; var r := Vector2(c.x, c.z).length(); if r < Sea.DEAD - SHOW and live.is_empty(): return
	_tick -= dt
	if _tick < 0.0:
		_tick = 0.5; var want := {}
		if r > Sea.DEAD - SHOW:
			for i in SELLERS: if seller_at(i).distance_to(c) < SHOW: want["m%d" % i] = seller_at(i)
			for i in TOWERS: if tower_at(i).distance_to(c) < SHOW: want["t%d" % i] = tower_at(i)
		for k: String in live.keys(): if not want.has(k): live[k].node.queue_free(); live.erase(k)
		for k: String in want: if not live.has(k): live[k] = _make(k, want[k]); break # one a time, so nothing stutters
	for k: String in live:
		var o: Dictionary = live[k]
		if o.has("rig"):
			var n: Node3D = o.node; n.position.y = Sea.height(o.at.x, o.at.z) * 0.8 + 0.24; n.rotation.x = sin(Sea.time * 0.8 + o.ph) * 0.03; n.rotation.z = cos(Sea.time * 0.7 + o.ph) * 0.045; if c.distance_to(o.at) < 60.0: var v: Vector3 = n.to_local(c); o.rig.rotation.y = lerp_angle(o.rig.rotation.y, atan2(-v.x, -v.z), 1.0 - exp(-dt * 1.6))
		elif o.bell: var on := 1.0 if int(k.substr(1)) == ringing and left > 0.0 else 0.0; o.sw = lerpf(o.get("sw", 0.0), on, 1.0 - exp(-dt * 1.2)); o.bell.rotation.z = sin(Sea.time * 2.1) * (0.03 + 0.55 * o.sw)
	_bells(dt, c)
func _bells(dt: float, c: Vector3) -> void:
	if world.toll < 0.5: return
	left = maxf(0.0, left - dt); var t := near_tower(c, 95.0)
	if t < 0: _far -= dt; if _far < 0.0: _far = randf_range(16.0, 30.0); Sfx.play("toll", randf_range(0.16, 0.34), randf_range(0.84, 1.05))
	if t < 0 or float(quiet.get(t, -9.0)) > Sea.time: return
	ring_t -= dt
	if left > 0.0 and ringing == t:
		_strike -= dt; if _strike < 0.0: _strike = 4.4; Sfx.play("toll", 0.8, 0.92)
	elif ring_t < 0.0: ring_t = WAKE + 46.0; ringing = t; left = WAKE; _strike = 0.0; Game.toast.emit("鐘響了。在鐘塔旁邊下竿，底下的東西醒著" if not _told else "鐘又響了……", "bad"); _told = true
var _strike := 0.0
