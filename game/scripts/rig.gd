class_name Rig extends Node3D
## Procedural animation for the jointed toy-like characters.
var j := {}
var rest := {}
var mode := "idle" ## idle, move, air, swim, sit, cast, wait, reel, hold, merchant, eat, brace, kneel, cheer
var speed := 0.0
var t := 0.0
var pull := 0.0 ## 0..1 strain while fighting
var kick := 0.0 ## decays after every tap
var look := 0.0
var sit := false ## eat while sitting
var hand: Node3D
var _blink := 2.0
var _w := {}
func setup(n: String) -> void:
	var m := Mats.model(n); m.rotation.y = 0.0; add_child(m)
	for mi in Mats.find_meshes(m): j[String(mi.name)] = mi; rest[String(mi.name)] = mi.position
	hand = Node3D.new(); j.ArmLR.add_child(hand); hand.position = Vector3(0.012, -0.2, -0.02)
func _process(dt: float) -> void:
	t += dt; kick = maxf(0.0, kick - dt * 6.0); var a := {}; var br := sin(t * 1.9); var hip := Vector3.ZERO
	a.Torso = Vector3(0.02 + br * 0.012, 0, 0); a.Head = Vector3(-br * 0.018, look + sin(t * 0.6) * 0.06, 0); a.ArmUL = Vector3(0.06 + br * 0.03, 0, -0.10); a.ArmUR = Vector3(0.06 + br * 0.03, 0, 0.10); a.ArmLL = Vector3(0.28, 0, 0); a.ArmLR = Vector3(0.28, 0, 0); a.LegUL = Vector3.ZERO; a.LegUR = Vector3.ZERO; a.LegLL = Vector3.ZERO; a.LegLR = Vector3.ZERO
	match mode:
		"move":
			var k := clampf(speed / 6.0, 0.25, 1.15); var f := t * (5.5 + speed * 1.15); var s := sin(f); var am := 0.55 + 0.45 * k
			a.LegUL.x = s * am; a.LegUR.x = -s * am; a.LegLL.x = -maxf(0.0, -cos(f)) * 1.25 * am - 0.08; a.LegLR.x = -maxf(0.0, cos(f)) * 1.25 * am - 0.08
			a.ArmUL = Vector3(-s * am * 0.95, 0, -0.16); a.ArmUR = Vector3(s * am * 0.95, 0, 0.16); a.ArmLL.x = 0.5 + 0.8 * k; a.ArmLR.x = 0.5 + 0.8 * k; a.Torso = Vector3(-0.05 - 0.17 * k, s * 0.10, sin(f) * 0.03); a.Head.x = 0.06 + 0.10 * k; hip.y = absf(cos(f)) * 0.045 * am - 0.02
		"air": a.LegUL.x = 0.7; a.LegUR.x = -0.25; a.LegLL.x = -1.0; a.LegLR.x = -0.6; a.ArmUL = Vector3(0.5, 0, -0.9); a.ArmUR = Vector3(0.5, 0, 0.9); a.Torso.x = -0.1
		"swim":
			var s := sin(t * 4.2); a.Torso = Vector3(-0.75, 0, 0); a.Head.x = 0.62; a.ArmUL = Vector3(1.5 + s * 0.5, 0, -0.7 - 0.4 * cos(t * 4.2)); a.ArmUR = Vector3(1.5 + s * 0.5, 0, 0.7 + 0.4 * cos(t * 4.2)); a.LegUL.x = sin(t * 8.0) * 0.4; a.LegUR.x = -sin(t * 8.0) * 0.4; a.LegLL.x = -0.3; a.LegLR.x = -0.3; hip.y = -0.52 + sin(t * 2.0) * 0.03
		"dive": # level in the water, right arm forward with the harpoon
			var k := clampf(speed / 4.0, 0.15, 1.0); var s := sin(t * (3.0 + 5.0 * k)); a.Torso = Vector3(-1.22 + br * 0.02, 0, 0); a.Head.x = 0.95; a.ArmUR = Vector3(2.25 - pull * 0.35 + kick * 0.12, 0, 0.05); a.ArmLR.x = 0.45 + pull * 0.6; a.ArmUL = Vector3(0.55 + 0.35 * sin(t * 1.4) + pull * 1.3, 0, -0.55 + pull * 0.5); a.ArmLL.x = 0.5 + pull * 0.5
			a.LegUL.x = s * 0.42 * k + 0.05; a.LegUR.x = -s * 0.42 * k + 0.05; a.LegLL.x = -0.18 - 0.22 * cos(t * (3.0 + 5.0 * k)) * k; a.LegLR.x = -0.18 + 0.22 * cos(t * (3.0 + 5.0 * k)) * k
		"sit": a.LegUL = Vector3(1.45, 0, -0.10); a.LegUR = Vector3(1.45, 0, 0.10); a.LegLL.x = -1.2; a.LegLR.x = -1.2; hip.y = -0.36; a.ArmUL = Vector3(0.75, 0, -0.12); a.ArmUR = Vector3(0.75, 0, 0.12); a.ArmLL.x = 0.7; a.ArmLR.x = 0.7
		"wait": a.ArmUR = Vector3(0.75 + br * 0.03, 0, 0.02); a.ArmLR.x = 0.72; a.ArmUL = Vector3(0.62, 0, 0.22); a.ArmLL.x = 0.95; a.Torso = Vector3(-0.03, 0.08, 0); a.LegUL = Vector3(0.12, 0, -0.08); a.LegUR = Vector3(-0.08, 0, 0.08)
		"cast": var c := clampf(speed, 0.0, 1.0); var w := sin(clampf(c / 0.55, 0, 1) * PI * 0.5) * (1.0 - smoothstep(0.55, 0.75, c)); a.ArmUR = Vector3(0.8 + w * 1.9, 0, 0.1); a.ArmLR.x = 0.6 + w * 0.9; a.ArmUL = Vector3(0.7 + w * 1.3, 0, 0.1); a.ArmLL.x = 0.9; a.Torso = Vector3(w * 0.22 - (1.0 - w) * 0.10, 0.1 - w * 0.25, 0)
		"reel":
			var s := pull; a.Torso = Vector3(0.10 + s * 0.28 + kick * 0.10 + sin(t * 17.0) * 0.012 * s, 0.10, sin(t * 5.0) * 0.05 * s); a.ArmUR = Vector3(0.95 + s * 0.25 + kick * 0.2, 0, 0.0); a.ArmLR.x = 0.85 + kick * 0.25; a.ArmUL = Vector3(0.8 + 0.12 * sin(t * 15.0), 0, 0.26); a.ArmLL.x = 1.15 + 0.22 * cos(t * 15.0); a.LegUL = Vector3(0.42, 0, -0.14); a.LegUR = Vector3(-0.22, 0, 0.14); a.LegLL.x = -0.35; a.LegLR.x = -0.2; hip.y = -0.05 - s * 0.03; a.Head.x = -0.10
		"hold": a.ArmUL = Vector3(1.2, 0, 0.12); a.ArmUR = Vector3(1.2, 0, -0.12); a.ArmLL.x = 0.7; a.ArmLR.x = 0.7; a.Torso.x = 0.06; a.Head.x = 0.12
		"eat": var ch := sin(t * 9.0); a.ArmUR = Vector3(1.05, 0, -0.42); a.ArmLR.x = 1.75 + ch * 0.07; a.ArmUL = Vector3(0.5, 0, 0.16); a.ArmLL.x = 1.0; a.Head = Vector3(0.05 + ch * 0.05, 0, 0); a.Torso.x = 0.04
		"brace": # arms crossed over the head, knees bent; every bolt pushes the body down
			a.ArmUL = Vector3(2.95 - kick * 0.25, 0, -0.30); a.ArmUR = Vector3(2.95 - kick * 0.25, 0, 0.30); a.ArmLL.x = 0.40 + kick * 0.4; a.ArmLR.x = 0.40 + kick * 0.4; a.LegUL = Vector3(0.42 + kick * 0.3, 0, -0.26); a.LegUR = Vector3(0.12 + kick * 0.3, 0, 0.26); a.LegLL.x = -0.55 - kick * 0.45; a.LegLR.x = -0.40 - kick * 0.45; hip.y = -0.05 - kick * 0.10; a.Torso = Vector3(-0.06 - kick * 0.16 + sin(t * 19.0) * 0.010, 0, 0); a.Head.x = 0.28
		"kneel": a.LegUL.x = 1.45; a.LegLL.x = -1.55; a.LegUR.x = -0.12; a.LegLR.x = -1.60; hip.y = -0.36; a.Torso = Vector3(-0.42 + br * 0.04, 0, 0.05); a.Head.x = -0.32 + br * 0.03; a.ArmUL = Vector3(0.75, 0, 0.05); a.ArmLL.x = 0.75; a.ArmUR = Vector3(0.25, 0, 0.08); a.ArmLR.x = 0.15
		"cheer": var up := absf(sin(t * 4.4)); a.ArmUL = Vector3(2.75, 0, -0.38 - up * 0.10); a.ArmUR = Vector3(2.75, 0, 0.38 + up * 0.10); a.ArmLL.x = 0.25; a.ArmLR.x = 0.25; hip.y = up * 0.10 - 0.03; a.LegLL.x = -0.35 * (1.0 - up); a.LegLR.x = -0.35 * (1.0 - up); a.Head.x = 0.20
		"merchant": var wv := smoothstep(0.55, 0.9, sin(t * 0.55)); a.Torso = Vector3(-0.04 + br * 0.015, sin(t * 0.5) * 0.10, 0); a.ArmUL = Vector3(0.55, 0, -0.18); a.ArmLL.x = 1.05; a.ArmUR = Vector3(0.55 + wv * 1.9, 0, 0.18 + wv * 0.35); a.ArmLR.x = 1.05 - wv * 0.35 + wv * sin(t * 9.0) * 0.28; a.Head = Vector3(-0.05 + br * 0.02, look + sin(t * 0.7) * 0.12, sin(t * 0.9) * 0.04)
	if sit and mode == "eat": a.LegUL = Vector3(1.45, 0, -0.10); a.LegUR = Vector3(1.45, 0, 0.10); a.LegLL.x = -1.2; a.LegLR.x = -1.2; hip.y = -0.36
	var kf := 1.0 - exp(-dt * (22.0 if mode in ["reel", "cast"] else 13.0))
	for n: String in a:
		if j.has(n): var c: Vector3 = _w.get(n, Vector3.ZERO); c = c.lerp(a[n], kf); _w[n] = c; j[n].rotation = c
	var hp: Vector3 = _w.get("hip", Vector3.ZERO); hp = hp.lerp(hip, kf); _w["hip"] = hp; j.Torso.position = rest.Torso + hp
	_blink -= dt; if _blink < 0.0: _blink = randf_range(2.0, 5.0)
	j.Eyes.scale.y = 0.12 if _blink < 0.12 else 1.0
