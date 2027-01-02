class_name Mate extends Node3D
## A friend on the same island: figure, boat or submarine, drawn from the few numbers that arrive five times a second.
var world: World
var info := {} ## {id, name, badge, turns, host}
var s := {} ## the newest message
var age := 0.0
var rig: Rig; var tag: Label3D; var bubble: Label3D; var hull: Node3D; var rod: Node3D
var deep: Node3D; var deep_rig: Rig ## what is seen of him under water, a child of the world because diving hides everything else
var _boat := -1; var _rod := -1; var _sub := -2; var _say := 0.0
var _p := Vector3.ZERO; var _v := Vector3.ZERO; var _b := Vector3.ZERO; var _bv := Vector3.ZERO; var _yaw := 0.0; var _pos := Vector3.ZERO; var _bpos := Vector3.ZERO; var _byaw := 0.0; var _seen := false
func setup(w: World, i: Dictionary) -> void:
	world = w; info = i; rig = Rig.new(); add_child(rig); rig.setup("player"); tag = Ui.shade3(""); add_child(tag); tag.modulate = Color("#c8ffd8"); tag.no_depth_test = true; bubble = Ui.shade3("", 80); add_child(bubble); bubble.modulate = Color.WHITE; bubble.width = 1400.0; bubble.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY; visible = false; _name()
func _name() -> void: var n := int(s.get("g", info.get("turns", 0))); tag.text = ("%d轉 " % n if n > 0 else "") + ("%dLV　" % int(s.l) if s.has("l") else "") + (Db.BADGES[int(info.get("badge", 0))] + "　" if int(info.get("badge", 0)) > 0 else "") + str(info.name)
func say(t: String) -> void: bubble.text = t; _say = 6.0
static func _ok(m: Dictionary) -> bool: ## nothing that came over the net is trusted
	for k: String in ["p", "q"]: if not (m.get(k) is Array and m[k].size() == 3 and m[k].all(func(x: Variant) -> bool: return (x is float or x is int) and is_finite(x) and absf(x) < 9000.0)): return false
	for k: String in ["f", "v", "b", "u", "r", "l", "g"]: if not (m.get(k) is float or m.get(k) is int): return false
	return m.get("m") is String
func feed(m: Dictionary) -> void:
	if not _ok(m): return
	var p := Vector3(m.p[0], m.p[1], m.p[2]); var b := Vector3(m.q[0], 0, m.q[1]); var dt := clampf(age, 0.1, 1.5)
	if _seen and p.distance_to(_p) / dt < (90.0 if int(m.get("o", 0)) == 1 else 24.0): _v = (p - _p) / dt; _bv = (b - _b) / dt if b.distance_to(_b) / dt < 90.0 else Vector3.ZERO
	else: _v = Vector3.ZERO; _bv = Vector3.ZERO; _pos = p; _bpos = b; _byaw = m.q[2]; _yaw = m.f
	_p = p; _b = b; age = 0.0; _seen = true; var lv: Variant = s.get("l"); s = m; if lv != m.l: _name()
	var k := clampi(int(m.b), -1, Db.BOATS.size() - 1); if k != _boat: _boat = k; if hull: hull.queue_free(); hull = null
	if k >= 0 and hull == null: hull = Mats.model(Db.BOATS[k].model); add_child(hull); hull.top_level = true
	k = clampi(int(m.r), -1, Db.RODS.size() - 1); if k != _rod: _rod = k; if rod: rod.queue_free(); rod = null
	if k >= 0 and rod == null: rod = Mats.model("rod%d" % (k + 1)); add_child(rod); rod.top_level = true
	k = clampi(int(m.u), -2, Db.SUBS.size() - 1); if k != _sub: _sub = k; _deep()
func _deep() -> void:
	if deep: deep.queue_free(); deep = null
	if _sub < -1: return
	deep = Node3D.new(); world.add_child(deep); deep.visible = false; deep_rig = Rig.new(); deep_rig.setup("player"); var li := OmniLight3D.new(); li.light_color = Color(0.78, 0.94, 1.0); li.light_energy = 2.2; li.omni_range = 13.0; deep.add_child(li); var t := Ui.shade3(str(info.name), 110); deep.add_child(t); t.modulate = Color("#c8ffd8"); t.no_depth_test = true; t.position.y = 1.5
	if _sub < 0: deep.add_child(deep_rig); deep_rig.mode = "dive"; deep_rig.position = Vector3(0, -0.55, 0.25); var mk := Mats.model("mask"); deep_rig.j.Head.add_child(mk); mk.position = Vector3(0, 0.335, -0.215); mk.scale = Vector3.ONE * 1.75; li.position = Vector3(0, 1.2, 0.8); return
	var S: Dictionary = Db.SUBS[_sub]; var rd: float = S.R * S.dome; deep.add_child(Mats.model(S.model)); deep.add_child(deep_rig); deep_rig.mode = "sit"; deep_rig.scale = Vector3.ONE * 0.74 * minf(rd / 0.9, 1.15); deep_rig.position = Vector3(-float(S.get("twin", 0.0)), -rd * 0.66, -(S.L * 0.2 + rd * 0.30)); li.position = Vector3(0, S.R + 2.0, S.L * 0.4); li.omni_range = 18.0; t.position.y = S.R + 1.4; t.font_size = 170
func aboard() -> bool: return s.get("o", 0) == 1 and _boat >= 0
func at() -> Vector3: return _bpos if aboard() or _sub > -2 and _boat >= 0 else _pos
func _process(dt: float) -> void:
	if not _seen: return
	age += dt; var k := 1.0 - exp(-dt * 7.0); var ahead := minf(age, 0.6); _pos = _pos.lerp(_p + _v * ahead, k); _bpos = _bpos.lerp(_b + _bv * ahead, k); _yaw = lerp_angle(_yaw, float(s.f), k); _byaw = lerp_angle(_byaw, float(s.q[2]), k); _say = maxf(0.0, _say - dt)
	var me := get_viewport().get_camera_3d(); var far := me.global_position.distance_to(at()) if me else 999.0; visible = not world.under and far < 900.0
	if deep: deep.visible = world.under and _pos.distance_to(me.global_position) < 75.0; if deep.visible: deep.position = _pos + Vector3(0, 0.75, 0); deep.rotation.y = _yaw; deep_rig.speed = float(s.v)
	if not visible: return
	if hull:
		hull.visible = _boat >= 0; var h: float = Db.BOATS[_boat].half; var f := Vector3(-sin(_byaw), 0, -cos(_byaw)); var a := Sea.height(_bpos.x + f.x * h, _bpos.z + f.z * h); var c := Sea.height(_bpos.x - f.x * h, _bpos.z - f.z * h)
		hull.global_transform = Transform3D(Basis(Vector3.UP, _byaw) * Basis(Vector3.RIGHT, atan2(a - c, h * 2.0)), Vector3(_bpos.x, (a + c) * 0.5 + float(Db.BOATS[_boat].up), _bpos.z))
	rig.visible = _sub < -1; if rod: rod.visible = rig.visible
	if rig.visible:
		if aboard() and hull: global_position = hull.global_transform * ((Db.BOATS[_boat].stand if _rod >= 0 else Db.BOATS[_boat].seat) as Vector3)
		else: global_position = _pos
		rig.rotation.y = _yaw; rig.mode = s.m if s.m in ["idle", "move", "air", "swim", "sit", "cast", "wait", "reel", "hold"] else "idle"; rig.speed = clampf(float(s.v), 0.0, 20.0); rig.pull = 0.4
		if rod: var d := Vector3(-sin(_yaw), 0, -cos(_yaw)) * cos(0.62) + Vector3.UP * sin(0.62); rod.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP), rig.hand.global_position - d * 0.22)
	elif hull: global_position = _bpos
	var z := clampf(far / 9.0, 1.0, 7.0); tag.scale = Vector3.ONE * z; tag.position = Vector3(0, 1.86 + 0.16 * (z - 1.0), 0); bubble.visible = _say > 0.0; if bubble.visible: bubble.scale = Vector3.ONE * z; bubble.position = tag.position + Vector3(0, 0.34 * z, 0); bubble.modulate.a = minf(1.0, _say * 2.0)
func gone() -> void:
	if deep: deep.queue_free()
	queue_free()
