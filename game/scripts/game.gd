extends Node
## Player progress, economy and the three save slots. Everything the UI shows comes from here.
signal changed
signal toast(text: String, kind: String)
const SLOTS := 3
const VERSION := 6 ## of the save
var slot := 1
var active := false
var hold := false ## a page is open: play time and food timers stand still
var s := {}
signal xp_gained(n: int)
signal leveled(lv: int)
signal dawn ## a new day: the merchant has new fruit
signal bitten(left: int) ## a heart was lost
signal fainted ## the last one
signal job_moved(q: Dictionary) ## a job of 獵魚公會 got closer to its goal
const HEAL_SEC := 50.0 ## one heart grows back in this time
const REST_H := 4.0 ## hours awake before the bed helps again
var _heal := 0.0
const BLANK := {ring = {}, fish = {}, rod = {}, boat = {}, sub = {}, spear = {}, gear = {}, fruit = {}}
const DAWN := 6.0
const DUSK := 18.5
const DAY_SEC := 540.0 ## real seconds of daylight, then of night
const NIGHT_SEC := 300.0
var codex := BLANK.duplicate(true)
var settings := {music = 0.7, sfx = 0.9, vibrate = true, tier = -1}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; TranslationServer.set_locale("zh_TW"); fresh()
	codex.merge(_read("user://codex.json"), true); settings.merge(_read("user://settings.json"), true)
	if int(settings.tier) >= 0: Quality.auto = false; Quality.set_tier.call_deferred(int(settings.tier))
func fresh() -> void:
	s = {v = VERSION, peak = {money = 0, ring = 0, lv = 1, fish = 0}, got = [], home = 0, turns = 0, reborn = [], starred = [], rank = 1, rank_n = 0, jobs_done = 0, board = [], jobs = [], aqua = false, tank = [], hp = Db.HP, hearts = false, junk = {}, mats = {}, house = 0, passed = [], awake = 24.0, chests = 0, clock = 8.0, day = 1, stock = [], fruits = [], trials = 0, lv = 1, xp = 0, seen = {}, subs = [], sub = -1, spears = [], spear = -1, deepest = 0.0, money = Db.START_MONEY, rods = [], rod = -1, boats = [], boat = -1, gear = {}, fish = [], rings = [], equip = [], uid = 1, caught = 0, best = {}, buff = {}, time = 0.0, step = 0, pos = []}
	s.fruits.resize(Db.FRUITS.size()); s.fruits.fill(0); restock()
func _process(dt: float) -> void:
	if not active or hold or get_tree().paused: return
	s.time += dt; tick_clock(dt); _heal = _heal + dt if s.hp < max_hp() else 0.0; if _heal >= HEAL_SEC: _heal = 0.0; heal(1)
	if not s.buff.is_empty():
		s.buff.left -= dt
		if s.buff.left <= 0.0: toast.emit("「%s」的效果結束了" % s.buff.name, "info"); s.buff = {}; changed.emit()

# ---- 日夜
func is_day() -> bool: return s.clock >= DAWN and s.clock < DUSK
func tick_clock(dt: float) -> void:
	var was: float = s.clock; var step := dt * ((DUSK - DAWN) / DAY_SEC if is_day() else (24.0 - DUSK + DAWN) / NIGHT_SEC); s.clock += step; s.awake += step
	if was < DAWN and s.clock >= DAWN: s.day += 1; restock(); dawn.emit(); changed.emit()
	if s.clock >= 24.0: s.clock -= 24.0
func clock_text() -> String: var h: float = s.clock; return "%s %d:%d0" % ["夜晚" if h >= 19.0 or h < 5.0 else ("清晨" if h < 7.0 else ("傍晚" if h >= 17.5 else "白天")), int(h), int(fmod(h, 1.0) * 6.0)]
func restock() -> void: ## 渡劫果: the better the fruit, the more days it is simply not there
	s.stock = []
	for i in Db.FRUITS.size(): var has: bool = randf() < Db.FRUITS[i].rare; s.stock.append((1 + randi() % (3 if i < 4 else (2 if i < 9 else 1))) if has else 0)
	s.stock[0] = maxi(s.stock[0], 2); new_board()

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
	note_peak(); s.stamp = Time.get_unix_time_from_system(); var ok := _write(path(slot), s); _write("user://codex.json", codex)
	if not ok: toast.emit("存檔失敗，請檢查平板的儲存空間", "bad")
	elif not quiet: toast.emit("已存檔到第 %d 格" % slot, "good")
func save_settings() -> void: _write("user://settings.json", settings)
func start(i: int) -> void:
	slot = i; fresh(); var d := slot_info(i)
	if not d.is_empty():
		var from := int(d.get("v", 1)); var old := from < 2; s.merge(d, true); s.v = VERSION
		for k in ["money", "rod", "boat", "sub", "spear", "lv", "xp", "uid", "caught", "step", "day", "trials", "hp", "house", "chests", "home", "turns", "rank", "rank_n", "jobs_done"]: s[k] = int(s[k])
		for k in ["rods", "boats", "subs", "spears", "equip", "stock", "fruits", "passed", "got"]: s[k] = s[k].map(func(x: Variant) -> int: return int(x))
		for a: Dictionary in s.fish + s.rings + s.tank: a.id = int(a.id); a.g = int(a.g); a.st = int(a.get("st", 0)); if a.has("mut"): a.mut = int(a.mut)
		for a: Dictionary in [s.junk, s.mats, s.peak]: for k: String in a: a[k] = int(a[k])
		for q: Dictionary in s.board + s.jobs: for k: String in q: if q[k] is float: q[k] = int(q[k])
		if from < 5: # 1.4.0: the house on the plot can be chosen, and the guild starts at the rank this player is worth
			s.home = s.house; for r: Dictionary in s.rings: s.rank = maxi(s.rank, mini(r.g, 6))
			new_board()
		s.home = clampi(s.home, mini(1, s.house), s.house); s.hp = clampi(s.hp, 1, max_hp())
		if old: # saves from before levels existed: count what is already owned
			for k: String in ["rod", "boat"]: for n: int in s[k + "s"]: gain(k, n)
			for k: String in s.gear: see("gear", k); gain("gear", k)
			for k: String in s.best: gain("fish", k)
			for r: Dictionary in s.rings: gain("ring", "%d-%d" % [r.g, r.st], Db.xp_ring(r.g, r.st))
		if from < 3: veteran()
	active = true; note_peak(); changed.emit()
var gift := "" ## told once the island is on screen
func veteran() -> void: ## 老玩家更新時已有黃環 +10 LV, 已有紫環再 +20 LV
	var a: Array[String] = []; var lv0: int = s.lv
	for g: int in Db.VETERAN:
		var had: bool = s.seen.keys().any(func(k: String) -> bool: return k.begins_with("ring:%d-" % g)) or s.rings.any(func(r: Dictionary) -> bool: return r.g == g) or s.fish.any(func(f: Dictionary) -> bool: return f.ring and f.g == g)
		if had: s.lv += Db.VETERAN[g]; a.append("已有%s +%d LV" % [Db.RINGS[g - 1].name, Db.VETERAN[g]])
	gift = "%s　LV %d → LV %d" % ["、".join(a), lv0, s.lv] if not a.is_empty() else ""
func erase(i: int) -> void:
	for p: String in [path(i), path(i) + ".bak", "user://save_%d.png" % i]:
		if FileAccess.file_exists(p): DirAccess.remove_absolute(p)
	Net.forget(i)

# ---- rules
func see(kind: String, key: Variant) -> bool:
	var k := str(key); if codex[kind].has(k): return false
	codex[kind][k] = true; return true
func stat(k: String) -> float: ## summed percent from equipped rings plus food
	var v := 0.0
	for r: Dictionary in equipped(): if Db.FISH[r.sp].stat == k: v += Db.ring_value(r)
	if s.buff.get("stat", "") == k: v += float(s.buff.val)
	return minf(v, Db.CAPS.get(k, 9999.0))
func strength() -> float: return 1.0 + (stat("pull") + (s.lv - 1) * Db.LV_PULL) / 100.0
func power() -> float: return (Db.RODS[s.rod].power if s.rod >= 0 else 0.0) * strength()
func tolerance() -> float: return minf(200.0, (30.0 + Db.LV_DEPTH * (s.lv - 1)) * (1.0 + stat("guard") / 100.0)) ## metres a diver bears without strain
## 經驗值: the first time something is obtained is worth more than the next ones
func gain(kind: String, key: Variant, fresh_xp := Db.XP_NEW) -> int:
	var k := "%s:%s" % [kind, key]; var n := Db.XP_AGAIN if s.seen.has(k) else fresh_xp; s.seen[k] = 1; add_xp(n); return n
func add_xp(n: int) -> void:
	s.xp += n; var up := false
	while s.xp >= Db.xp_need(s.lv): s.xp -= Db.xp_need(s.lv); s.lv += 1; up = true
	xp_gained.emit(n); if up: leveled.emit(s.lv)
## 排行榜 goes by the best there ever was, also after 重生
func ring_score() -> int: return s.rings.reduce(func(n: int, r: Dictionary) -> int: return n + r.g, 0) ## 金環 is grade 6, so six of them are 36
func note_peak() -> void:
	var p: Dictionary = s.peak; p.money = maxi(p.money, s.money); p.ring = maxi(p.ring, ring_score()); p.lv = maxi(p.lv, s.turns * Db.TURN_LV + s.lv); p.fish = maxi(p.fish, s.caught)
func lv_text() -> String: return ("%d轉 " % s.turns if s.turns > 0 else "") + "LV %d" % s.lv
func ring(id: int) -> Dictionary:
	for r: Dictionary in s.rings: if r.id == id: return r
	return {}
func equipped() -> Array: return s.equip.map(func(i: int) -> Dictionary: return ring(i)).filter(func(r: Dictionary) -> bool: return not r.is_empty())
func pay(n: int) -> bool:
	if s.money < n: toast.emit("錢不夠，還差 %s 元" % Db.cash(n - s.money, true), "bad"); Sfx.play("deny"); return false
	s.money -= n; Sfx.play("coin"); return true
func buy(kind: String, i: int) -> bool:
	var it: Dictionary = Db.table(kind)[i]
	if kind == "fruit" and s.stock[i] < 1: toast.emit("這種渡劫果今天賣完了，天亮再來看看", "bad"); Sfx.play("deny"); return false
	if not pay(it.price): return false
	if kind == "fruit": s.stock[i] -= 1; s.fruits[i] += 1; see("fruit", i); gain("fruit", i)
	elif kind == "gear": s.gear[it.id] = true; see("gear", it.id); gain("gear", it.id)
	else: s[kind + "s"].append(i); s[kind] = i; see(kind, i); gain(kind, i)
	toast.emit("買到「%s」了" % it.name, "good"); changed.emit(); save_game(); return true
func mut_now() -> int: return 0 if is_day() else Db.roll_mut() ## 晚上抓魚魚會變異
func add_fish(sp: String, q: float, cm: float, mut := 0) -> Dictionary:
	var f := {mut = mut, id = s.uid, sp = sp, q = q, cm = cm, g = Db.FISH[sp].ring, ring = true}; s.uid += 1; s.fish.append(f); s.caught += 1
	f.st = 0; see("fish", sp); f.new = not s.seen.has("fish:" + sp); f.xp = gain("fish", sp); f.record = cm > float(s.best.get(sp, 0.0)); s.best[sp] = maxf(cm, float(s.best.get(sp, 0.0))); job_event("fish", sp, mut); changed.emit(); return f
func peel(f: Dictionary) -> Dictionary: ## 剝離: fish keeps its flesh value, the ring becomes its own item
	if not f.ring: return {}
	f.ring = false; var r := _add_ring(f.sp, f.g, 0, f.q); changed.emit(); return r
func _add_ring(sp: String, g: int, st: int, q: float, w := 0.0) -> Dictionary:
	var r := {id = s.uid, sp = sp, g = g, st = st, q = q}; if w > 0.0: r.w = w
	s.uid += 1; s.rings.append(r); see("ring", g); if st > 0: see("ring", "%ds%d" % [g, st])
	r.xp = gain("ring", "%d-%d" % [g, st], Db.xp_ring(g, st)); return r
## 合成: three rings of the same grade and stars become one with a star more; three-star rings step up a grade
func same_rings(r: Dictionary) -> Array: ## r first, then spare rings from the weakest up, equipped ones last
	var a: Array = s.rings.filter(func(x: Dictionary) -> bool: return x.id != r.id and x.g == r.g and x.st == r.st)
	a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: var ex: bool = x.id in s.equip; var ey: bool = y.id in s.equip; return Db.ring_value(x) < Db.ring_value(y) if ex == ey else ey); return [r] + a
func can_merge(r: Dictionary) -> bool: return same_rings(r).size() >= 3 and not (r.g >= Db.RINGS.size() and r.st >= Db.STAR_MAX)
func merge_rings(r: Dictionary, quiet := false) -> Dictionary:
	if not can_merge(r): return {}
	var use := same_rings(r).slice(0, 3); var best: Dictionary = use[0]; var w := 0.0; var worn := false
	for x: Dictionary in use:
		if Db.ring_value(x) > Db.ring_value(best): best = x
		w += Db.ring_price(x); worn = worn or x.id in s.equip; s.equip.erase(x.id); s.rings.erase(x)
	var up: bool = r.st >= Db.STAR_MAX; var n := _add_ring(best.sp, r.g + 1 if up else r.g, 0 if up else r.st + 1, best.q, w * 1.05); if worn and can_wear(n): s.equip.append(n.id)
	if worn and not can_wear(n) and not quiet: toast.emit("%s要 LV %d 才能穿戴，先收進背包" % [Db.RINGS[n.g - 1].name, Db.ring_lv(n.g)], "info")
	if not quiet: changed.emit(); save_game()
	return n
func merge_all() -> int: ## leaves equipped rings alone
	var n := 0; var go := true
	while go:
		go = false
		for r: Dictionary in s.rings:
			if r.id in s.equip or same_rings(r).filter(func(x: Dictionary) -> bool: return x.id not in s.equip).size() < 3 or not can_merge(r): continue
			merge_rings(r, true); n += 1; go = true; break
	if n > 0: changed.emit(); save_game()
	return n
const WORTH := {pull = 1.0, guard = 0.9, burst = 1.6, sense = 0.45, agile = 0.45}
func equip_best() -> bool: ## 裝備最佳: whatever helps most against the pull of a fish, respecting the caps
	var a: Array = s.rings.filter(can_wear); var ids: Array = []; var sum := {}
	while ids.size() < Db.EQUIP_MAX and not a.is_empty():
		var top := -1.0; var pick := {}
		for r: Dictionary in a:
			var k: String = Db.FISH[r.sp].stat; var v := Db.ring_value(r); var room: float = Db.CAPS.get(k, 9999.0) - sum.get(k, 0.0); var w: float = minf(v, maxf(room, 0.0)) * WORTH[k] + v * 0.001
			if w > top: top = w; pick = r
		var ks: String = Db.FISH[pick.sp].stat; sum[ks] = sum.get(ks, 0.0) + Db.ring_value(pick); ids.append(pick.id); a.erase(pick)
	var same: bool = ids.size() == s.equip.size() and ids.all(func(i: int) -> bool: return i in s.equip); s.equip = ids; changed.emit(); save_game(); return not same
func toggle_equip(id: int) -> bool:
	if id in s.equip: s.equip.erase(id); changed.emit(); return true
	if not can_wear(ring(id)): var g: int = ring(id).g; toast.emit("%s要 LV %d 才能穿戴。想現在就戴，帶渡劫果去島頂的渡劫臺" % [Db.RINGS[g - 1].name, Db.ring_lv(g)], "bad"); Sfx.play("deny"); return false
	if s.equip.size() >= Db.EQUIP_MAX: toast.emit("最多只能裝備 %d 個魚環" % Db.EQUIP_MAX, "bad"); return false
	s.equip.append(id); changed.emit(); return true
## 渡劫: a ring whose level is still out of reach can be forced on at the altar
func can_wear(r: Dictionary) -> bool: return s.lv >= Db.ring_lv(r.g) or r.id in s.equip
## 剛好 45 LV 也能渡劫: every grade can be taken to the altar once even when the level is already high enough
func trial_ok(r: Dictionary) -> bool: return not r.is_empty() and (grade_open(r) or star_open(r))
func grade_open(r: Dictionary) -> bool: return r.g > 1 and (r.g not in s.passed or not can_wear(r))
func star_open(r: Dictionary) -> bool: return r.st > 0 and "%d-%d" % [r.g, r.st] not in s.starred ## 帶星的魚環也要渡劫, once for every colour and number of stars
func trial_gain(r: Dictionary) -> int: return (Db.trial_gain(r.g, s.lv) if grade_open(r) else 0) + (Db.STAR_LV[r.st] if star_open(r) else 0)
func trial_rings() -> Array: ## all locked rings, and of the wearable ones the strongest of each colour and star that never went through
	var best := {}; for r: Dictionary in s.rings: var k: int = r.g * 10 + r.st; if trial_ok(r) and can_wear(r) and (not best.has(k) or Db.ring_value(r) > Db.ring_value(best[k])): best[k] = r
	return s.rings.filter(func(r: Dictionary) -> bool: return not can_wear(r) or best.get(r.g * 10 + r.st, {}).get("id", -1) == r.id)
func trial_eat(k: int) -> bool:
	if s.fruits[k] < 1: return false
	s.fruits[k] -= 1; s.trials += 1; changed.emit(); save_game(); return true
func trial_win(r: Dictionary) -> Dictionary: ## levels first, then the ring takes the place of the weakest one if all eight are worn
	var lv0: int = s.lv; var out := {}; var star := star_open(r); s.lv += trial_gain(r); if r.g > 1 and r.g not in s.passed: s.passed.append(r.g)
	if star: s.starred.append("%d-%d" % [r.g, r.st])
	if r.id in s.equip: changed.emit(); save_game(); return {from = lv0, to = s.lv, off = out}
	if s.equip.size() >= Db.EQUIP_MAX: var eq := equipped(); eq.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return Db.ring_value(x) * WORTH[Db.FISH[x.sp].stat] < Db.ring_value(y) * WORTH[Db.FISH[y.sp].stat]); out = eq[0]; s.equip.erase(out.id)
	s.equip.append(r.id); changed.emit(); save_game(); return {from = lv0, to = s.lv, off = out}
func trial_lose(r: Dictionary) -> Array: ## 失敗: half of the rings on the body, the forced one included, are stripped off at random and lost
	var a := equipped(); if r.id not in s.equip: a.append(r)
	a.shuffle(); var gone := a.slice(0, maxi(1, a.size() / 2))
	for x: Dictionary in gone: s.equip.erase(x.id); s.rings.erase(x)
	changed.emit(); save_game(); return gone
func fish_total(f: Dictionary) -> int: return Db.fish_price(f) + (Db.ring_price({sp = f.sp, g = f.g, st = 0, q = f.q}) if f.ring else 0)
func sell_fish(f: Dictionary) -> void: s.money += fish_total(f); s.fish.erase(f); Sfx.play("coin"); changed.emit(); save_game()
func sell_ring(r: Dictionary) -> void: s.money += Db.ring_price(r); s.equip.erase(r.id); s.rings.erase(r); Sfx.play("coin"); changed.emit(); save_game()
func eat(f: Dictionary) -> void:
	var d: Dictionary = Db.FISH[f.sp]; s.fish.erase(f); s.buff = {name = d.dish, stat = d.stat, val = snappedf(d.sv * 2.2 * f.q, 0.1), left = 240.0, total = 240.0}; heal(2); changed.emit(); save_game()

# ---- 愛心
func max_hp() -> int: return Db.HP + maxi(0, s.house - 1)
func heal(n: int) -> void: s.hp = clampi(s.hp + n, 0, max_hp()); changed.emit()
func hurt() -> bool: ## true when that was the last heart
	s.hp = maxi(0, s.hp - 1); s.hearts = true; _heal = 0.0; bitten.emit(s.hp); changed.emit(); return s.hp <= 0
func faint() -> void: s.hp = ceili(max_hp() * 0.5); _heal = 0.0; changed.emit(); save_game()

# ---- 垃圾, 寶箱 and the house
func add_junk(k: String) -> Dictionary:
	var f := {junk = k, new = not s.seen.has("junk:" + k), xp = 0}; f.xp = gain("junk", k); s.junk[k] = s.junk.get(k, 0) + 1; job_event("junk", k); changed.emit(); return f
func break_junk(k: String, n := 1) -> Dictionary: ## 分解
	var got := {}; n = mini(n, s.junk.get(k, 0)); if n < 1 or Db.JUNK[k].has("keep"): return got
	s.junk[k] -= n; if s.junk[k] < 1: s.junk.erase(k)
	for m: String in Db.JUNK[k].mats: got[m] = Db.JUNK[k].mats[m] * n; s.mats[m] = s.mats.get(m, 0) + got[m]
	changed.emit(); save_game(); return got
func break_all() -> Dictionary:
	var got := {}; for k: String in s.junk.keys(): var g := break_junk(k, s.junk[k]); for m: String in g: got[m] = got.get(m, 0) + g[m]
	return got
func open_chest(l: int) -> Dictionary:
	var C: Dictionary = Db.CHESTS[l - 1]; var f := {chest = l, new = not s.seen.has("chest:%d" % l), xp = 0, money = roundi(randi_range(C.money[0], C.money[1]) / 10.0) * 10, mats = {}, fruit = -1}; f.xp = gain("chest", l); s.chests += 1; s.money += f.money
	for i: int in C.mats: var m: String = Db.MATS.keys().pick_random(); f.mats[m] = f.mats.get(m, 0) + 1; s.mats[m] = s.mats.get(m, 0) + 1
	if randf() < C.fruit: f.fruit = randi() % int(C.top); s.fruits[f.fruit] += 1; see("fruit", f.fruit)
	changed.emit(); return f
func house_next() -> Dictionary: return Db.HOUSES[s.house] if s.house < Db.HOUSES.size() else {}
func can_build() -> bool: var n := house_next(); return not n.is_empty() and s.money >= n.price and n.mats.keys().all(func(k: String) -> bool: return s.mats.get(k, 0) >= n.mats[k])
func build() -> bool:
	if not can_build(): return false
	var n := house_next(); s.money -= n.price; for k: String in n.mats: s.mats[k] -= n.mats[k]
	s.house += 1; s.home = s.house; s.hp = max_hp(); gain("house", s.house); changed.emit(); save_game(); return true
func move_in(i: int) -> void: ## any finished house can stand on the plot again; the hearts stay
	if i >= 1 and i <= s.house: s.home = i; changed.emit(); save_game()
func can_rest() -> bool: return s.house > 0 and s.awake >= REST_H
func rest() -> void: ## by day until the evening, by night until dawn
	if is_day(): s.clock = 19.0
	else: s.clock = DAWN + 0.05; s.day += 1; restock(); dawn.emit()
	s.awake = 0.0; s.hp = max_hp(); _heal = 0.0; changed.emit(); save_game()
# ---- 獵魚公會
func make_job(rank: int, first := false) -> Dictionary:
	var L: Array = Db.JOBS[rank - 1]; var i := 0 if first else randi() % L.size(); var q: Dictionary = L[i].duplicate()
	if q.kind == "fish" and q.has("ring"): var g: int = q.ring; q.sp = Db.FISH_ORDER.filter(func(x: String) -> bool: return Db.FISH[x].ring == g and not Db.FISH[x].has("boss") and x not in ["diver", "bones"]).pick_random(); q.erase("ring")
	q.merge({id = s.uid, rank = rank, got = 0, pay = Db.RANK_PAY[rank - 1] if i == 0 else roundi(Db.RANK_PAY[rank - 1] * randf_range(0.9, 1.25) / 50.0) * 50}); s.uid += 1; return q
func job_key(q: Dictionary) -> String: return "%s%s%s%s%s" % [q.kind, q.get("sp", ""), q.get("g", ""), q.get("st", ""), q.get("k", "")]
func new_board() -> void: ## every morning: the best open rank twice, the one below twice, two from anywhere below
	var t: int = s.rank; s.board = []; var seen: Array = s.jobs.map(job_key); for r: int in ([1, 1, 1, 1] if t == 1 else [t, t, t - 1, t - 1, randi_range(1, t), randi_range(1, t)]):
		for i in 8:
			var q := make_job(r, s.board.is_empty() and i == 0); var tx := job_key(q)
			if tx not in seen: seen.append(tx); s.board.append(q); break
func job(id: int) -> Dictionary:
	for q: Dictionary in s.jobs: if q.id == id: return q
	return {}
func take_job(id: int) -> bool:
	if s.jobs.size() >= Db.JOBS_MAX: toast.emit("最多同時接 %d 個任務，先完成或放棄一個" % Db.JOBS_MAX, "bad"); Sfx.play("deny"); return false
	for q: Dictionary in s.board: if q.id == id: s.board.erase(q); s.jobs.append(q); changed.emit(); save_game(); return true
	return false
func drop_job(id: int) -> void: s.jobs.erase(job(id)); changed.emit(); save_game()
func spare_rings(g: int, st: int) -> Array: var a: Array = s.rings.filter(func(r: Dictionary) -> bool: return r.g == g and r.st == st and r.id not in s.equip); a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return Db.ring_value(x) < Db.ring_value(y)); return a
func job_have(q: Dictionary) -> int: return mini(q.n, spare_rings(q.g, q.get("st", 0)).size() if q.kind == "ring" else q.got)
func job_ready(q: Dictionary) -> bool: return not q.is_empty() and job_have(q) >= q.n
func job_event(kind: String, key: String, mut := 0) -> void: ## something was caught or picked up
	for q: Dictionary in s.jobs:
		var hit: bool = (q.kind == "fish" and kind == "fish" and q.sp == key) or (q.kind == "junk" and kind == "junk" and q.get("k", key) == key) or (q.kind == "mut" and kind == "fish" and mut > 0 and q.get("ring", Db.FISH.get(key, {}).get("ring", 0)) == Db.FISH.get(key, {}).get("ring", 0))
		if hit and q.got < q.n: q.got += 1; job_moved.emit(q)
func finish_job(id: int) -> Dictionary: ## {} when it is not done yet
	var q := job(id); if not job_ready(q): return {}
	if q.kind == "ring": for r: Dictionary in spare_rings(q.g, q.get("st", 0)).slice(0, q.n): s.rings.erase(r)
	s.jobs.erase(q); s.money += q.pay; s.jobs_done += 1; var out := {pay = q.pay, xp = 100 * q.rank * q.rank, up = false}; add_xp(out.xp)
	if q.rank == s.rank and s.rank < Db.RANKS.size(): s.rank_n += 1; if s.rank_n >= Db.RANK_UP: s.rank += 1; s.rank_n = 0; out.up = true; s.board.append(make_job(s.rank, true))
	changed.emit(); save_game(); return out

# ---- 重生
func reborn_need() -> int: return Db.rebirth_lv(s.turns)
func can_reborn() -> bool: return s.lv >= reborn_need()
func rebirth() -> bool: ## 200 LV become one 轉, then 250, then 300. Money, rings and tools are gone, houses and 渡劫果 stay
	if not can_reborn(): return false
	note_peak(); s.lv = maxi(1, s.lv - reborn_need()); s.xp = mini(s.xp, Db.xp_need(s.lv) - 1); s.turns += 1; s.reborn.append(int(Time.get_unix_time_from_system())); s.money = 0; s.rings = []; s.equip = []; s.fish = []; s.buff = {}; s.passed = []; s.starred = []
	s.rods = [0]; s.rod = 0; s.boats = [0]; s.boat = 0; s.subs = []; s.sub = -1; s.spears = []; s.spear = -1; s.gear = {}; s.hp = max_hp(); changed.emit(); save_game(); return true

# ---- 水族館
func can_aqua() -> bool: return not s.aqua and s.turns > 0 and s.money >= Db.AQUA_PRICE
func build_aqua() -> bool:
	if not can_aqua(): return false
	s.money -= Db.AQUA_PRICE; s.aqua = true; gain("aqua", 1); changed.emit(); save_game(); return true
func tank_in(f: Dictionary) -> bool:
	if not s.aqua or f not in s.fish: return false
	if s.tank.size() >= Db.TANK_MAX: toast.emit("水族館滿了，最多 %d 隻，先放一隻回大海" % Db.TANK_MAX, "bad"); Sfx.play("deny"); return false
	if f.ring: peel(f)
	s.fish.erase(f); s.tank.append(f); changed.emit(); save_game(); return true
func tank_out(f: Dictionary) -> void: s.tank.erase(f); changed.emit(); save_game() ## back into the sea
func step_text() -> String: ## the next line of the work log
	if s.rod < 0 or s.boat < 0: return "跟攤位的商人買魚竿（30 元）和小船（20 元）"
	if s.caught == 0: return "從碼頭上船，開到水深 6 公尺以上，按「釣」下竿"
	if s.rings.is_empty() and s.step < 1: return "把魚身上的魚環「剝離」下來"
	if s.equip.is_empty() and s.step < 1: return "打開背包，把魚環裝備到自己身上"
	if s.step < 1: s.step = 1
	var n := [0, 0, 0, 0]; for k: String in s.best: n[Db.FISH[k].layer - 1] += 1
	if s.house == 0 and s.money >= Db.HOUSES[0].price and s.caught >= 3: return "有 200 元了，到小島西邊的空地蓋房子吧"
	if s.jobs_done == 0 and s.jobs.is_empty() and s.caught >= 4: return "到小島西北邊的獵魚公會接任務"
	for q: Dictionary in s.jobs: if job_ready(q): return "任務完成了，回獵魚公會領 %s 元" % Db.cash(q.pay)
	if can_reborn(): return "LV %d 了，獵魚公會的重生臺在等你" % reborn_need()
	if s.turns > 0 and not s.aqua and s.money >= Db.AQUA_PRICE: return "有 %s 元了，到小島東邊蓋水族館吧" % Db.cash(Db.AQUA_PRICE)
	if s.deepest < 1.0: return "買潛水鏡和魚叉，水深 1 公尺以上按「潛」下潛" if not s.gear.has("mask") or s.spears.is_empty() else "水深 1 公尺以上按「潛」，用魚叉抓魚"
	if n[0] < 5: return "找齊第一層的生物：%d／5 種" % n[0]
	if s.trials == 0 and s.rings.any(func(r: Dictionary) -> bool: return not can_wear(r)): return "想提前戴上高級魚環，帶渡劫果到島頂的渡劫臺"
	if n[1] == 0: return "開到更遠的外海，或搭潛水艇潛到 200 公尺以下"
	if n[1] < 10: return "找齊第二層的生物：%d／10 種" % n[1]
	if n[2] == 0: return "往更遠的黑色海面開，第三層從水深 1000 公尺開始"
	if n[2] < 10: return "找齊第三層的生物：%d／10 種" % n[2]
	if n[3] == 0: return "再往外開，穿過濃霧，第四層從水深 1800 公尺開始"
	if n[3] < 8: return "找齊第四層的生物：%d／8 種" % n[3]
	return "第四層作業完成，合成更高級的魚環吧"
