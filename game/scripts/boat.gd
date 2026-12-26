class_name Boat extends Node3D
## Arcade hull: heading follows the stick, attitude follows the swell sampled at bow, stern and beam.
var kind := 0
var vel := Vector3.ZERO
var yaw := 0.0
var body: Node3D
var world: World
var spray: CPUParticles3D
var warned := 0.0
const FLOAT := [0.17, 0.20, 0.30] ## freeboard: model origin above the waterline
const BEAM := [0.71, 0.875, 1.25]
var _y := 0.0; var _p := 0.0; var _r := 0.0; var _lean := 0.0
func setup(k: int, w: World) -> void:
	kind = k; world = w
	if body: body.queue_free()
	body = Mats.model(Db.BOATS[k].model); add_child(body)
	if spray == null: spray = Fx.parts("dot", 40, 0.9, 0.34, [Color(0.95, 1, 1, 0.5), Color(0.95, 1, 1, 0.0)], {add = false, spread = 38.0, v0 = 0.8, v1 = 2.2, g = Vector3(0, -4.5, 0), box = Vector3(0.5, 0.05, 0.2), curve = [0.4, 1.4]}); add_child(spray); spray.emitting = false
func half() -> float: return Db.BOATS[kind].half
func moor() -> void: position = World.MOOR + Vector3(kind * 0.45, 0, 0); yaw = PI; vel = Vector3.ZERO
func fwd() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func drive(dir: Vector3, dt: float) -> void: ## dir: world-space stick, length 0..1
	var top: float = Db.BOATS[kind].speed * (1.0 + Game.stat("agile") / 100.0); var k := dir.length(); var turn := 0.0
	if k > 0.12:
		var want := atan2(-dir.x, -dir.z); turn = wrapf(want - yaw, -PI, PI); yaw += clampf(turn, -1.0, 1.0) * dt * 1.9; var al := maxf(0.15, cos(clampf(turn, -1.5, 1.5)))
		vel = vel.lerp(fwd() * top * k * al, 1.0 - exp(-dt * 1.3))
	else: vel = vel.lerp(Vector3.ZERO, 1.0 - exp(-dt * 0.75))
	_lean = lerpf(_lean, clampf(-turn, -1.0, 1.0) * k * 0.16, 1.0 - exp(-dt * 3.0))
func _process(dt: float) -> void:
	warned = maxf(0.0, warned - dt); var sp := vel.length(); var n := position + vel * dt; var h := half()
	# shore, pier and layer limit
	var f := vel.normalized() if sp > 0.05 else fwd()
	if Sea.depth(n.x + f.x * h * 0.8, n.z + f.z * h * 0.8) < 0.75 and Sea.depth(n.x + f.x * h * 0.8, n.z + f.z * h * 0.8) < Sea.depth(position.x, position.z): vel *= 0.0; n = position
	var hw := 1.1 + 0.75 + kind * 0.42
	if absf(n.x) < hw and n.z < World.DOCK_Z + 16.4 + h * 0.6 and n.z > World.DOCK_Z:
		if position.z > World.DOCK_Z + 16.0 + h * 0.5: n.z = position.z; vel.z = 0.0
		else: n.x = hw * signf(n.x if n.x != 0.0 else 1.0); vel.x = 0.0
	var r := Vector2(n.x, n.z).length()
	if r > Sea.LIMIT - 20.0:
		var o := Vector3(n.x, 0, n.z) / r; vel -= o * maxf(0.0, vel.dot(o)) * 1.0; n -= o * (r - Sea.LIMIT + 20.0)
		if warned <= 0.0: warned = 6.0; Game.toast.emit("浮標外的水深超過 200 公尺，小船撐不住", "bad")
	position.x = n.x; position.z = n.z
	var fw := fwd(); var rt := Vector3(-fw.z, 0, fw.x); var b := Sea.height(position.x + fw.x * h, position.z + fw.z * h); var s := Sea.height(position.x - fw.x * h, position.z - fw.z * h); var w := h * 0.42; var a := Sea.height(position.x + rt.x * w, position.z + rt.z * w); var c := Sea.height(position.x - rt.x * w, position.z - rt.z * w)
	var k := 1.0 - exp(-dt * 6.0); _y = lerpf(_y, (a + b + c + s) * 0.25 + FLOAT[kind], k); _p = lerpf(_p, atan2(b - s, h * 2.0) + minf(sp / 13.0, 1.0) * 0.075, k); _r = lerpf(_r, atan2(a - c, w * 2.0) * 0.8 + _lean, k)
	position.y = _y; basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, _p) * Basis(Vector3.BACK, _r)
	spray.emitting = sp > 3.0; spray.position = Vector3(0, 0.05, -h * 0.72); spray.initial_velocity_max = 0.8 + sp * 0.24
	world.ocean_mat.set_shader_parameter("hulls", [Vector4(position.x, position.z, yaw, h), Vector4.ZERO]); world.ocean_mat.set_shader_parameter("hull_speed", sp); world.ocean_mat.set_shader_parameter("hull_beam", BEAM[kind])
	Sfx.loop("motor" if kind > 0 else "row", clampf(sp / 8.0, 0.0, 1.0) * (0.55 if kind > 0 else 0.8), 0.75 + sp * 0.045)
