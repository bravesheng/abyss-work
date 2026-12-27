extends Node
## Pooled one-shots, volume-driven loops and cross-faded music. All audio is synthesised in art_src/scripts/audio.py.
const DIR := "res://assets/audio/"
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _loops := {}
var _want := {}
var _music: Array[AudioStreamPlayer] = []
var _cur := 0
var _track := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in ["Music", "Sfx"]:
		AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in 14:
		var p := AudioStreamPlayer.new(); p.bus = "Sfx"; add_child(p); _pool.append(p)
	for i in 2:
		var p := AudioStreamPlayer.new(); p.bus = "Music"; p.volume_db = -60.0; add_child(p); _music.append(p)
	apply_volume.call_deferred()

func apply_volume() -> void:
	for b: Array in [["Music", Game.settings.music], ["Sfx", Game.settings.sfx]]:
		var i := AudioServer.get_bus_index(b[0]); AudioServer.set_bus_volume_db(i, linear_to_db(maxf(float(b[1]), 0.0001))); AudioServer.set_bus_mute(i, float(b[1]) < 0.01)

func _looped(n: String) -> AudioStreamWAV:
	var w: AudioStreamWAV = load(DIR + n + ".wav")
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_begin = 0; w.loop_end = int(round(w.get_length() * w.mix_rate))
	return w

func play(n: String, vol := 1.0, pitch := 1.0) -> void:
	var p := _pool[_next]; _next = (_next + 1) % _pool.size()
	p.stream = load(DIR + n + ".wav"); p.volume_db = linear_to_db(maxf(vol, 0.001)); p.pitch_scale = maxf(0.1, pitch * randf_range(0.96, 1.04)); p.play()

## Call every frame while the loop should sound; it fades out by itself when nobody asks for it.
func loop(n: String, vol: float, pitch := 1.0) -> void: _want[n] = [vol, pitch]

func track() -> String: return _track
func music(n: String) -> void:
	if n == _track: return
	_track = n; _cur = 1 - _cur
	if n == "": return
	var p := _music[_cur]; p.stream = _looped("mus_" + n); p.play()

func _process(dt: float) -> void:
	for n: String in _want:
		if not _loops.has(n):
			var p := AudioStreamPlayer.new(); p.bus = "Sfx"; p.stream = _looped(n); p.volume_db = -60.0; add_child(p); _loops[n] = p
	for n: String in _loops:
		var p: AudioStreamPlayer = _loops[n]; var w: Array = _want.get(n, [0.0, p.pitch_scale]); var v := lerpf(db_to_linear(p.volume_db), float(w[0]), 1.0 - exp(-dt * 6.0))
		p.volume_db = linear_to_db(maxf(v, 0.001)); p.pitch_scale = maxf(0.1, float(w[1]))
		if v > 0.004 and not p.playing: p.play()
		elif v <= 0.004 and p.playing: p.stop()
	_want.clear()
	for i in 2:
		var p := _music[i]; var on := i == _cur and _track != ""; var g := 0.62 if on else 0.0; var v := lerpf(db_to_linear(p.volume_db), g, 1.0 - exp(-dt * (2.2 if on else 1.6)))
		p.volume_db = linear_to_db(maxf(v, 0.001))
		if not on and v < 0.004 and p.playing: p.stop()
