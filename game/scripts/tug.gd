class_name Tug extends RefCounted
## 比力氣: one tug-of-war shared by the rod and the harpoon. Every tap adds, the fish keeps pulling and sometimes surges.
## Being strong slows the fish down but never shortens the work: every fish takes about 27 to 40 good taps.
## edge = str^1.3 / power. At edge 1 the bar stands still at about five taps per second; 0.5 is comfortable, 2 is hopeless.
const START := 0.36
const PULL := 0.088
const GAIN := 0.0245
const SURGE := 2.1
var sp := ""
var me := START ## my share of the bar
var t := 0.0
var surge := 0.0
var power := 1.0
var gentle := 1.0
var burst := false ## a surge began this step
var _in := 1.7
func _init(species: String, pw: float, first := false) -> void:
	sp = species; power = pw
	if first: me = 0.42; gentle = 0.62
func edge() -> float: return pow(Db.FISH[sp].str, 1.3) / maxf(power, 0.1)
func tap() -> bool: ## returns true on a 爆發 tap
	var crit := randf() * 100.0 < minf(Game.stat("burst"), 40.0); me += GAIN * clampf(pow(edge(), -0.2), 0.85, 1.3) / (1.0 + 0.06 * Db.FISH[sp].str) * (3.0 if crit else 1.0); return crit
func step(dt: float) -> int: ## 1 won, -1 lost, 0 still pulling
	t += dt; _in -= dt; burst = false
	if surge > 0.0: surge -= dt
	elif _in <= 0.0: surge = randf_range(0.7, 1.25); _in = surge + randf_range(1.3, 2.4); burst = true
	me -= PULL * maxf(edge(), 0.32) * gentle * (SURGE if surge > 0.0 else 1.0) * maxf(0.66, 1.0 - t * 0.014) / (1.0 + Game.stat("guard") / 100.0) * dt
	return 1 if me >= 1.0 else (-1 if me <= 0.0 else 0)
func strain() -> float: return clampf(0.35 + 0.175 * minf(Db.FISH[sp].str, 3.0) + (0.35 if surge > 0.0 else 0.0), 0.0, 1.0)
