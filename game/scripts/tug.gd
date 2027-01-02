class_name Tug extends RefCounted
## 比力氣: one tug-of-war shared by the rod and the harpoon. Every tap adds, the fish keeps pulling and sometimes surges.
## Being strong slows the fish down but never shortens the work: every fish takes about 27 to 40 good taps.
## edge = str^1.3 / power. At edge 1 the bar stands still at about five taps per second; 0.5 is comfortable, 2 is hopeless.
const START := 0.36
const PULL := 0.088
const GAIN := 0.0245
const SURGE := 2.1
## 紅級以上 bite back: a roar, WARN seconds later the bite. 閃 pressed within the last SAFE seconds avoids it, too early costs BLOCK seconds
const WARN := 1.05
const SAFE := 0.55
const BLOCK := 0.7
const TOUGH := 0.72 ## they also take more taps, so every one of these fights has bites in it
var danger := false
var hit_in := -1.0 ## > 0: the bite lands in this many seconds
var cool := 0.0
var segs := 1 ## a 魔王 has to be beaten this many times more
var ev := "" ## what this step brought: warn, hit or phase
var _bite := 3.0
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
	danger = Db.dangerous(sp); segs = Db.info(sp).get("boss", 1); if danger: _bite = 1.5
	if not Db.FISH.has(sp): me = 0.60; gentle = 0.5; _in = 999.0 # 垃圾 and 寶箱 only hang there
func edge() -> float: return pow(Db.info(sp).str, 1.3) / maxf(power, 0.1)
func tap() -> bool: ## returns true on a 爆發 tap
	var crit := randf() * 100.0 < minf(Game.stat("burst"), 40.0); me += GAIN * clampf(pow(edge(), -0.2), 0.85, 1.3) / (1.0 + 0.06 * Db.info(sp).str) * (3.0 if crit else 1.0) * (TOUGH if danger else 1.0); return crit
func step(dt: float) -> int: ## 1 won, -1 lost, 0 still pulling
	t += dt; _in -= dt; burst = false; ev = ""; if danger: _attack(dt)
	if surge > 0.0: surge -= dt
	elif _in <= 0.0: surge = randf_range(0.7, 1.25); _in = surge + randf_range(1.3, 2.4); burst = true
	me -= PULL * maxf(edge(), 0.32) * gentle * (SURGE if surge > 0.0 else 1.0) * maxf(0.66, 1.0 - t * 0.014) / (1.0 + Game.stat("guard") / 100.0) * dt
	if me >= 1.0 and segs > 1: segs -= 1; me = 0.42; hit_in = -1.0; _bite = 1.8; surge = 0.0; _in = 1.4; ev = "phase"; return 0
	return 1 if me >= 1.0 else (-1 if me <= 0.0 else 0)
func left_text() -> String: return ("還剩 %d 道鐘聲！" if sp == "warden" else "還剩 %d 個聲音！") % segs
func strain() -> float: return clampf(0.35 + 0.175 * minf(Db.info(sp).str, 3.0) + (0.35 if surge > 0.0 else 0.0), 0.0, 1.0)
func boss() -> bool: return Db.info(sp).has("boss")
func _gap() -> float: return randf_range(2.6, 4.2) if not boss() else randf_range(2.3, 3.6) - 0.35 * (Db.info(sp).boss - segs)
func _attack(dt: float) -> void:
	cool = maxf(0.0, cool - dt)
	if hit_in > 0.0:
		hit_in -= dt; if hit_in <= 0.0: hit_in = -1.0; _bite = _gap(); me = maxf(0.03, me - 0.05); ev = "hit"
	else:
		_bite -= dt; if _bite <= 0.0: hit_in = WARN; ev = "warn"
func dodge() -> bool: ## 閃
	if not danger or cool > 0.0: return false
	if hit_in > 0.0 and hit_in <= SAFE: hit_in = -1.0; _bite = _gap(); me = minf(0.97, me + 0.04); return true
	cool = BLOCK; return false
