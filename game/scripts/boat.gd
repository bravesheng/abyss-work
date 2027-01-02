class_name Boat extends Node3D
## Arcade hull: heading follows the stick, attitude follows the swell sampled at bow, stern and beam.
var kind := 0
var vel := Vector3.ZERO
var yaw := 0.0
var body: Node3D
var world: World
var spray: CPUParticles3D
var lamp: OmniLight3D ## deck light at night, also shines on the water
var warned := 0.0
var pace := 1.0 ## 0..1, drops the farther the hull is from its comfortable range
var _y := 0.0; var _p := 0.0; var _r := 0.0; var _lean := 0.0
func setup(k: int, w: World) -> void:
	kind = k; world = w
	if body: body.queue_free()
	body = Mats.model(Db.BOATS[k].model); add_child(body)
	if lamp == null: lamp = OmniLight3D.new(); lamp.light_color = Color(1.0, 0.80, 0.52); lamp.light_specular = 0.5; add_child(lamp)
	lamp.position = Vector3(0, 2.8 + Db.BOATS[k].half * 0.55, Db.BOATS[k].half * 0.30); lamp.omni_range = 10.0 + Db.BOATS[k].half * 2.2; lamp.omni_attenuation = 0.8
	if spray == null: spray = Fx.parts("dot", 40, 0.9, 0.34, [Color(0.95, 1, 1, 0.5), Color(0.95, 1, 1, 0.0)], {add = false, spread = 38.0, v0 = 0.8, v1 = 2.2, g = Vector3(0, -4.5, 0), box = Vector3(0.5, 0.05, 0.2), curve = [0.4, 1.4]}); add_child(spray); spray.emitting = false
func half() -> float: return Db.BOATS[kind].half
func moor() -> void: position = World.MOOR + Vector3(maxf(0.0, _side() - 0.75) * 1.35, 0, maxf(0.0, half() - 3.3) * 0.9); yaw = PI; vel = Vector3.ZERO
func _side() -> float: return 2.05 if kind == 4 else Db.BOATS[kind].beam
func fwd() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func drive(dir: Vector3, dt: float) -> void: ## dir: world-space stick, length 0..1
	var far := maxf(0.0, Vector2(position.x, position.z).length() - Db.BOATS[kind].range); pace = maxf(0.22, 1.0 / (1.0 + far / (Db.BOATS[kind].range * 0.55))); var top: float = Db.BOATS[kind].speed * pace * (1.0 + Game.stat("agile") / 100.0); var k := dir.length(); var turn := 0.0
	if k > 0.12:
		var want := atan2(-dir.x, -dir.z); turn = wrapf(want - yaw, -PI, PI); yaw += clampf(turn, -1.0, 1.0) * dt * (1.9 if half() < 3.5 else 1.35); var al := maxf(0.15, cos(clampf(turn, -1.5, 1.5)))
		vel = vel.lerp(fwd() * top * k * al, 1.0 - exp(-dt * 1.3))
	else: vel = vel.lerp(Vector3.ZERO, 1.0 - exp(-dt * 0.75))
	_lean = lerpf(_lean, clampf(-turn, -1.0, 1.0) * k * 0.16, 1.0 - exp(-dt * 3.0))
func _process(dt: float) -> void:
	warned = maxf(0.0, warned - dt); var sp := vel.length(); var n := position + vel * dt; var h := half()
	# shore, pier and layer limit
	var f := vel.normalized() if sp > 0.05 else fwd()
	if Sea.depth(n.x + f.x * h * 0.8, n.z + f.z * h * 0.8) < 0.75 and Sea.depth(n.x + f.x * h * 0.8, n.z + f.z * h * 0.8) < Sea.depth(position.x, position.z): vel *= 0.0; n = position
	var hw := 1.1 + _side() * 1.02
	if absf(n.x) < hw and n.z < World.DOCK_Z + 16.4 + h * 0.6 and n.z > World.DOCK_Z:
		if position.z > World.DOCK_Z + 16.0 + h * 0.5: n.z = position.z; vel.z = 0.0
		else: n.x = hw * signf(n.x if n.x != 0.0 else 1.0); vel.x = 0.0
	if world.trench: var q := world.trench.block(n, h); if q != n: n = q; vel *= 0.6
	var r := Vector2(n.x, n.z).length()
	if r > Sea.EDGE:
		var o := Vector3(n.x, 0, n.z) / r; vel -= o * maxf(0.0, vel.dot(o)) * 1.0; n -= o * (r - Sea.EDGE)
		if warned <= 0.0: warned = 6.0; Game.toast.emit("再過去的海域還沒有海圖，先回頭吧", "bad")
	position.x = n.x; position.z = n.z
	var fw := fwd(); var rt := Vector3(-fw.z, 0, fw.x); var b := Sea.height(position.x + fw.x * h, position.z + fw.z * h); var s := Sea.height(position.x - fw.x * h, position.z - fw.z * h); var w := h * 0.42; var a := Sea.height(position.x + rt.x * w, position.z + rt.z * w); var c := Sea.height(position.x - rt.x * w, position.z - rt.z * w)
	var k := 1.0 - exp(-dt * 6.0); _y = lerpf(_y, (a + b + c + s) * 0.25 + Db.BOATS[kind].up, k); _p = lerpf(_p, atan2(b - s, h * 2.0) + minf(sp / 13.0, 1.0) * 0.075, k); _r = lerpf(_r, atan2(a - c, w * 2.0) * 0.8 + _lean, k)
	position.y = _y; basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, _p) * Basis(Vector3.BACK, _r)
	(spray.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color = Color(Fx.lum, Fx.lum, Fx.lum); if lamp: lamp.light_energy = (1.5 + h * 0.10) * smoothstep(0.15, 0.6, world.night); lamp.visible = lamp.light_energy > 0.01
	spray.emitting = sp > 3.0; spray.position = Vector3(0, 0.05, -h * 0.72); spray.scale = Vector3.ONE * clampf(h / 3.0, 0.8, 2.0); spray.initial_velocity_max = 0.8 + sp * 0.24
	world.ocean_mat.set_shader_parameter("hulls", [Vector4(position.x, position.z, yaw, h), Crew.hull()]); world.ocean_mat.set_shader_parameter("hull_speed", sp); world.ocean_mat.set_shader_parameter("hull_beam", Db.BOATS[kind].beam)
	Sfx.loop("motor" if kind > 0 else "row", clampf(sp / 8.0, 0.0, 1.0) * (0.55 if kind > 0 else 0.8), 0.75 + minf(sp, 14.0) * 0.045 - minf(kind, 9) * 0.02)
