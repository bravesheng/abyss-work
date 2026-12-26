extends Node
## Player progress, economy and the three save slots. Everything the UI shows comes from here.
signal changed
signal toast(text: String, kind: String)
const SLOTS := 3
var slot := 1
var active := false
var hold := false ## a page is open: play time and food timers stand still
var s := {}
var codex := {ring = {}, fish = {}, rod = {}, boat = {}}
var settings := {music = 0.7, sfx = 0.9, vibrate = true, tier = -1}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; TranslationServer.set_locale("zh_TW"); fresh()
	codex.merge(_read("user://codex.json"), true); settings.merge(_read("user://settings.json"), true)
	if int(settings.tier) >= 0: Quality.auto = false; Quality.set_tier.call_deferred(int(settings.tier))
func fresh() -> void:
	s = {v = 1, money = Db.START_MONEY, rods = [], rod = -1, boats = [], boat = -1, gear = {}, fish = [], rings = [], equip = [], uid = 1, caught = 0, best = {}, buff = {}, time = 0.0, step = 0, pos = []}
func _process(dt: float) -> void:
	if not active or hold or get_tree().paused: return
	s.time += dt
	if not s.buff.is_empty():
		s.buff.left -= dt
		if s.buff.left <= 0.0: toast.emit("「%s」的效果結束了" % s.buff.name, "info"); s.buff = {}; changed.emit()

# ---- files
func _read(p: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p)); return d if d is Dictionary else {}
func _write(p: String, d: Dictionary) -> bool:
	var f := FileAccess.open(p + ".tmp", FileAccess.WRITE)
	if f == null: return false
	f.store_string(JSON.stringify(d)); f.close(); return DirAccess.rename_absolute(p + ".tmp", p) == OK
func path(i: int) -> String: return "user://save_%d.json" % i
func slot_info(i: int) -> Dictionary: return _read(path(i))
func latest() -> int:
	var b := 0; var bt := -1.0
	for i in range(1, SLOTS + 1):
		var d := slot_info(i); if not d.is_empty() and float(d.get("stamp", 0)) > bt: bt = d.stamp; b = i
	return b
func save_game(quiet := true) -> void:
	if not active: return
	s.stamp = Time.get_unix_time_from_system(); var ok := _write(path(slot), s); _write("user://codex.json", codex)
	if not ok: toast.emit("存檔失敗，請檢查平板的儲存空間", "bad")
	elif not quiet: toast.emit("已存檔到第 %d 格" % slot, "good")
func save_settings() -> void: _write("user://settings.json", settings)
func start(i: int) -> void:
	slot = i; fresh(); var d := slot_info(i)
	if not d.is_empty():
		s.merge(d, true)
		for k in ["money", "rod", "boat", "uid", "caught", "step"]: s[k] = int(s[k])
		for k in ["rods", "boats", "equip"]: s[k] = s[k].map(func(x: Variant) -> int: return int(x))
		for a: Dictionary in s.fish + s.rings: a.id = int(a.id); a.g = int(a.g)
	active = true; changed.emit()
func erase(i: int) -> void:
	for p: String in [path(i), "user://save_%d.png" % i]:
		if FileAccess.file_exists(p): DirAccess.remove_absolute(p)

# ---- rules
func see(kind: String, key: Variant) -> bool:
	var k := str(key); if codex[kind].has(k): return false
	codex[kind][k] = true; return true
func stat(k: String) -> float: ## summed percent from equipped rings plus food
	var v := 0.0
	for r: Dictionary in equipped(): if Db.FISH[r.sp].stat == k: v += Db.ring_value(r)
	if s.buff.get("stat", "") == k: v += float(s.buff.val)
	return v
func power() -> float: return (Db.RODS[s.rod].power if s.rod >= 0 else 0.0) * (1.0 + stat("pull") / 100.0)
func ring(id: int) -> Dictionary:
	for r: Dictionary in s.rings: if r.id == id: return r
	return {}
func equipped() -> Array: return s.equip.map(func(i: int) -> Dictionary: return ring(i)).filter(func(r: Dictionary) -> bool: return not r.is_empty())
func pay(n: int) -> bool:
	if s.money < n: toast.emit("錢不夠，還差 %d 元" % (n - s.money), "bad"); Sfx.play("deny"); return false
	s.money -= n; Sfx.play("coin"); return true
func buy(kind: String, i: int) -> bool:
	var it: Dictionary = {rod = Db.RODS, boat = Db.BOATS, gear = Db.GEAR}[kind][i]
	if not pay(it.price): return false
	match kind:
		"rod": s.rods.append(i); s.rod = i; see("rod", i)
		"boat": s.boats.append(i); s.boat = i; see("boat", i)
		"gear": s.gear[it.id] = true
	toast.emit("買到「%s」了" % it.name, "good"); changed.emit(); save_game(); return true
func add_fish(sp: String, q: float, cm: float) -> Dictionary:
	var f := {id = s.uid, sp = sp, q = q, cm = cm, g = Db.FISH[sp].ring, ring = true}; s.uid += 1; s.fish.append(f); s.caught += 1
	f.new = see("fish", sp); f.record = cm > float(s.best.get(sp, 0.0)); s.best[sp] = maxf(cm, float(s.best.get(sp, 0.0))); changed.emit(); return f
func peel(f: Dictionary) -> Dictionary: ## 剝離: fish keeps its flesh value, the ring becomes its own item
	if not f.ring: return {}
	f.ring = false; var r := {id = s.uid, sp = f.sp, g = f.g, q = f.q}; s.uid += 1; s.rings.append(r); see("ring", f.g); changed.emit(); return r
func toggle_equip(id: int) -> bool:
	if id in s.equip: s.equip.erase(id); changed.emit(); return true
	if s.equip.size() >= Db.EQUIP_MAX: toast.emit("最多只能裝備 %d 個魚環" % Db.EQUIP_MAX, "bad"); return false
	s.equip.append(id); changed.emit(); return true
func fish_total(f: Dictionary) -> int: return Db.fish_price(f) + (Db.ring_price({sp = f.sp, g = f.g, q = f.q}) if f.ring else 0)
func sell_fish(f: Dictionary) -> void: s.money += fish_total(f); s.fish.erase(f); Sfx.play("coin"); changed.emit(); save_game()
func sell_ring(r: Dictionary) -> void: s.money += Db.ring_price(r); s.equip.erase(r.id); s.rings.erase(r); Sfx.play("coin"); changed.emit(); save_game()
func eat(f: Dictionary) -> void:
	var d: Dictionary = Db.FISH[f.sp]; s.fish.erase(f); s.buff = {name = d.dish, stat = d.stat, val = snappedf(d.sv * 2.2 * f.q, 0.1), left = 240.0, total = 240.0}; changed.emit(); save_game()
func step_text() -> String: ## the next line of the work log
	if s.rod < 0 or s.boat < 0: return "跟攤位的商人買魚竿（30 元）和小船（20 元）"
	if s.caught == 0: return "從碼頭上船，開到水深 6 公尺以上，按「釣」下竿"
	if s.rings.is_empty() and s.step < 1: return "把魚身上的魚環「剝離」下來"
	if s.equip.is_empty() and s.step < 1: return "打開背包，把魚環裝備到自己身上"
	if s.step < 1: s.step = 1
	if s.best.size() < Db.FISH.size(): return "找齊第一層的生物：%d／%d 種" % [s.best.size(), Db.FISH.size()]
	return "近海區作業完成，繼續升級裝備與魚環吧"
