class_name Lure extends Node3D
## 複聲腔鰻, the first 魔王, holds something shaped like a person above the water and calls for help with stolen voices.
## It sinks as soon as a boat comes close; whoever casts there next has the real thing on the line.
var p: Player
var world: World
var state := "none" ## none, call, sink, trap
var t := 0.0
var next := 16.0 ## seconds until somebody calls again
var fig: Node3D; var arm: Node3D; var _cry := 0.0; var _rip := 0.0; var _n := 0
const NEAR := 26.0
const SPOT := 36.0
const TRAP := 50.0
func setup(pl: Player) -> void: p = pl; world = p.world; fig = Mats.model("lure"); add_child(fig); arm = fig.find_child("Arm", true, false); fig.scale = Vector3.ONE * 1.9; fig.visible = false; var li := OmniLight3D.new(); li.light_color = Color(0.80, 0.92, 1.0); li.light_energy = 2.2; li.omni_range = 4.0; li.position = Vector3(0, 1.0, -1.1); fig.add_child(li) # pale enough to be found on black water
func here(at: Vector3) -> bool: return state == "trap" and Vector2(at.x - position.x, at.z - position.z).length() < SPOT
func gone(sec := 80.0) -> void: state = "none"; next = sec; fig.visible = false
func appear(at: Vector3) -> void:
	position = at; state = "call"; t = 0.0; _cry = 0.6; fig.visible = true; _n += 1; if _n == 1: Game.toast.emit("遠處有人在海上喊救命……", "info")
func _seek() -> void:
	var b := p.boat.position; var out := Vector3(b.x, 0, b.z).normalized()
	for i in 30:
		var a := p.boat.yaw + randf_range(-0.8, 0.8); var d := Vector3(-sin(a), 0, -cos(a)); if i > 12: d = out.rotated(Vector3.UP, randf_range(-0.7, 0.7))
		var c := b + d * randf_range(75.0, 125.0); if Vector2(c.x, c.z).length() < Sea.TIDE - 15.0 and Sea.depth(c.x, c.z) >= Db.FISH.echo.d[0]: appear(Vector3(c.x, 0, c.z)); return
	next = 5.0
func _process(dt: float) -> void:
	if world.under or p.dive: return
	if not p.aboard or p.boat == null:
		if state != "none": gone(30.0)
		return
	t += dt; var to := position - p.boat.position; to.y = 0.0; var dist := to.length()
	match state:
		"none":
			var here_ := Sea.depth(p.boat.position.x, p.boat.position.z); if here_ >= 1300.0 and here_ < 1800.0: next -= dt
			if next <= 0.0 and p.fishing.state == "idle": _seek()
		"call":
			var y := Sea.height(position.x, position.z); fig.position.y = y - 0.10 + sin(t * 1.3) * 0.12; fig.rotation = Vector3(sin(t * 0.9) * 0.10, atan2(to.x, to.z), sin(t * 1.1) * 0.16); if arm: arm.rotation.z = sin(t * 5.2) * 0.55 + 0.10
			_cry -= dt; if _cry < 0.0: _cry = randf_range(3.6, 6.0); Sfx.play(["cry1", "cry1", "cry2"][randi() % 3], clampf(1.05 - dist / 170.0, 0.14, 0.95), randf_range(0.94, 1.06)); _ring(1.6)
			if dist < NEAR: state = "sink"; t = 0.0; Sfx.play("cry3", 0.9, 0.86); Fx.splash(world, position, 1.0)
			elif dist > 330.0: gone(12.0)
		"sink":
			fig.position.y = -t * t * 0.9; fig.rotation.z = lerpf(fig.rotation.z, 0.5, dt); if t > 1.7: state = "trap"; t = 0.0; fig.visible = false; Game.toast.emit("他沉下去了，水裡卻還有聲音。在這裡下竿試試", "bad"); Sfx.play("call", 0.6, 0.7)
		"trap":
			_rip -= dt; if _rip < 0.0: _rip = 1.3; _ring(randf_range(2.0, 4.5))
			if t > TRAP: gone()
func _ring(k: float) -> void: var r := Fx.ripple(k, 1.8); world.add_child(r); r.position = Vector3(position.x, Sea.height(position.x, position.z) + 0.05, position.z); get_tree().create_timer(1.9).timeout.connect(r.queue_free)
