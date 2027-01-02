extends Node
## 線上: name and password, the cloud save, 排行榜, 徽章 and 公告. Everything in the game goes on without it when there is no network.
signal changed ## name, badge or sign-in of the current slot
signal news_changed
signal friends_changed
signal won(list: Array) ## prizes of the 排行榜 that were just added
const URL := "https://abyss-work.bravesheng.workers.dev"
const SYNC_SEC := 60.0 ## seconds of play between two uploads
const ROUNDS := 60000
const NEWS := "每兩個星期更新一次，祝 everyone 新年快樂！\n如已玩完更新內容，可先去玩生存12夜喔！\n\n作者：屁恩 上"
const PW_MIN := 4
const NAME_MAX := 10
var base := URL
var slot := 1
var me := {} ## {name, token, id, rev, badge, stamp}. rev: the cloud save this tablet is built on, stamp: the local save that is the same as it
var news := {text = "", at = 0}
var online := false ## the server has answered since the start of the app
var told := false ## the 公告 was shown
var asked := false ## the name was asked for
var tried := false ## looked for the server on the way into the game
var other := false ## another tablet went on with this name, so nothing is uploaded until somebody chooses
var cloud := {} ## {rev, save}: that other save
var friends := [] ## {id, name, turns, lv, badge, on, sea, unread}
var asks := [] ## who wants to be a friend: {id, name}
var sent := [] ## who was asked and has not answered
var _t := 0.0
var _busy := false
var _bye: Thread

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_RESUMED: _t = maxf(_t, SYNC_SEC - 4.0)
	elif w == NOTIFICATION_PREDELETE and _bye and _bye.is_started(): _bye.wait_to_finish()
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; for a in OS.get_cmdline_user_args(): if a.begins_with("--shot"): base = ""; told = a != "--shot=net"
	if OS.is_debug_build(): for a in OS.get_cmdline_user_args(): if a.begins_with("--api="): base = a.substr(6)
	news.merge(Game._read("user://news.json"), true); load_slot(maxi(1, Game.latest()))
func _process(dt: float) -> void:
	if not Game.active or not named() or other: return
	_t += dt; if _t < SYNC_SEC: return
	match await push():
		"other": Game.toast.emit("這個名字在另一台也有新的進度，先不上傳。回標題再按「開始」就能選", "bad")
		"token": Game.toast.emit("密碼改過了，到標題的設定重新登入", "bad")

# ---- talking to the server
func api(path: String, body: Variant = null, auth := false, sec := 9.0) -> Dictionary: ## always has ok, status and, when not ok, error
	if base == "": return {ok = false, status = 0, error = "net"}
	var h := PackedStringArray(["Content-Type: application/json"]); if auth: h.append("Authorization: Bearer " + str(me.get("token", "")))
	var a := []
	for i in 3: # again when nothing was sent yet. Not with use_threads: in Godot 4.8 every third threaded request ends at once with "can't connect"
		var r := HTTPRequest.new(); r.timeout = sec; r.body_size_limit = 2000000; add_child(r); if r.request(base + path, h, HTTPClient.METHOD_GET if body == null else HTTPClient.METHOD_POST, "" if body == null else JSON.stringify(body)) != OK: r.queue_free(); return {ok = false, status = 0, error = "net"}
		a = await r.request_completed; r.queue_free(); if a[0] not in [HTTPRequest.RESULT_CANT_CONNECT, HTTPRequest.RESULT_CANT_RESOLVE, HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR]: break
		await get_tree().create_timer(0.4).timeout
	if a[0] != HTTPRequest.RESULT_SUCCESS: print("NET ", path, " result ", a[0]); return {ok = false, status = 0, error = "net"}
	var j := JSON.new(); var d: Dictionary = j.data if j.parse((a[3] as PackedByteArray).get_string_from_utf8()) == OK and j.data is Dictionary else {error = "server"}
	d.status = int(a[1]); d.ok = d.status == 200 and not d.has("error"); if d.ok: online = true
	elif not d.has("error"): d.error = "server"
	return d
static func why(d: Dictionary) -> String:
	match String(d.get("error", "")):
		"net": return "連不上網路，等一下再試"
		"name": return "名字要 1 到 %d 個字，不能用特殊符號" % NAME_MAX
		"taken": return "這個名字已經有人用了，換一個"
		"nobody": return "沒有這個名字，看看有沒有打錯"
		"password", "code": return "密碼不對"
		"wait": return "試太多次了，%d 分鐘後再試" % ceili(float(d.get("wait", 60)) / 60.0)
		"token": return "名字要重新登入。到標題，按左上角的舵柄"
		"self": return "那是你自己的名字"
		"stranger": return "你們還不是朋友"
		"full": return "朋友已經滿了，先刪除一位"
		"asks": return "還有太多人沒有回答，先等一下"
		"chat": return "訊息要有字，最多 120 個字"
		"text": return "公告要有字，最多 300 個字"
	return "伺服器忙不過來，等一下再試"

# ---- 名字 and 密碼
func named() -> bool: return me.has("token")
func my_name() -> String: return str(me.get("name", "")) if named() else ""
func badge() -> int: return clampi(int(me.get("badge", 0)), 0, 3) if named() else 0
func path(i: int) -> String: return "user://net_%d.json" % i
func name_of(i: int) -> String: var d := Game._read(path(i)); return str(d.get("name", "")) if d.has("token") else ""
func load_slot(i: int) -> void:
	var was := int(me.get("id", -1)); slot = i; me = Game._read(path(i)); if int(me.get("id", -2)) != was: friends = []; asks = []; sent = []
	other = false; cloud = {}; _t = 0.0; changed.emit()
func keep() -> void: Game._write(path(slot), me); changed.emit()
func forget(i: int) -> void: ## the slot was deleted. What is in the cloud stays there
	if FileAccess.file_exists(path(i)): DirAccess.remove_absolute(path(i))
	if i == slot: me = {}; changed.emit()
static func _stretch(pw: String, salt: String, out: Dictionary) -> void: ## slow on purpose, so a stolen list could not be tried out quickly. The password itself never leaves the tablet
	var c := Crypto.new(); var k := pw.to_utf8_buffer(); var h := c.hmac_digest(HashingContext.HASH_SHA256, k, ("abyss-work " + salt).to_utf8_buffer())
	for i in ROUNDS: h = c.hmac_digest(HashingContext.HASH_SHA256, k, h)
	out.key = h.hex_encode()
func key(pw: String, salt: String) -> String:
	var out := {}; var id := WorkerThreadPool.add_task(_stretch.bind(pw, salt, out)); while not WorkerThreadPool.is_task_completed(id): await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(id); return out.key
func _salt() -> String: return Crypto.new().generate_random_bytes(16).hex_encode()
func register(nm: String, pw: String) -> String: ## "" or what went wrong
	var salt := _salt(); var d := await api("/v1/register", {name = nm, salt = salt, key = await key(pw, salt)}); if not d.ok: return why(d)
	me = {name = d.name, token = d.token, id = int(d.id), rev = 0, badge = 0, stamp = -9.0}; keep(); return ""
func login(nm: String, pw: String) -> String: ## puts the cloud save into this slot if it is empty, else into the next empty one
	var q := await api("/v1/salt", {name = nm}); if not q.ok: return why(q)
	var d := await api("/v1/login", {name = nm, key = await key(pw, q.salt)}); if not d.ok: return why(d)
	var at := 0; for i in range(1, Game.SLOTS + 1): if int(Game._read(path(i)).get("id", -1)) == int(d.id): at = i # back in the slot it always had
	var has: bool = d.get("save", "") != ""
	if at == 0: at = slot if not has or Game.slot_info(slot).is_empty() else 0
	if at == 0: for i in range(Game.SLOTS, 0, -1): if Game.slot_info(i).is_empty() and name_of(i) == "": at = i
	if at == 0: me = {token = d.token}; await api("/v1/logout", {}, true); load_slot(slot); return "三格存檔都滿了，先到「存檔」刪掉一格"
	var old := Game._read(path(at)); slot = at; me = {name = d.name, token = d.token, id = int(d.id), rev = int(d.rev), badge = int(d.badge), stamp = -9.0}
	if has and not Game.slot_info(at).is_empty(): me.rev = int(old.get("rev", 0)); me.stamp = old.get("stamp", -9.0) # its own progress: compared when the game starts
	elif has: if not _adopt(d.save): load_slot(slot); return "這份存檔是比較新的版本做的，先更新遊戲"
	keep(); return ""
func rename(nm: String) -> String:
	var d := await api("/v1/rename", {name = nm}, true); if d.ok: me.name = d.name; keep()
	return "" if d.ok else why(d)
func password(pw: String) -> String: var salt := _salt(); var d := await api("/v1/password", {salt = salt, key = await key(pw, salt)}, true); return "" if d.ok else why(d)
func logout() -> void: await api("/v1/logout", {}, true, 4.0); me.erase("token"); keep()

# ---- cloud save
func _pack() -> String: var d: Dictionary = Game.s.duplicate(); d.codex = Game.codex; return JSON.stringify(d)
func _open(text: String) -> Dictionary: var j := JSON.new(); return j.data if j.parse(text) == OK and j.data is Dictionary and j.data.has("money") else {}
func _adopt(text: String) -> bool: ## the cloud save becomes the save of this slot, the old one is kept beside it
	var d := _open(text); if d.is_empty() or int(d.get("v", 0)) > int(Game.VERSION): return false
	var c: Variant = d.get("codex", {}); d.erase("codex"); if c is Dictionary: for k: String in Game.BLANK: if c.get(k) is Dictionary: Game.codex[k].merge(c[k], true)
	Game._write("user://codex.json", Game.codex); var p := Game.path(slot); if FileAccess.file_exists(p): DirAccess.copy_absolute(p, p + ".bak")
	d.stamp = Time.get_unix_time_from_system(); me.stamp = d.stamp; return Game._write(p, d)
func push(sec := 12.0) -> String: ## "", "net", "other" or "token"
	if not named() or not Game.active or Game.slot != slot or _busy: return ""
	_busy = true; _t = 0.0; Game.save_game(); var s := Game.s; var at: float = s.stamp; var got: Array = s.got.duplicate(); var i := slot; var text := _pack(); var was: Array = me.get("sent", []); me.sent = (was + [text.sha256_text()]).slice(-9); keep()
	var d := await api("/v1/sync", {rev = me.rev, save = text, now = {lv = s.lv, turns = s.turns}, peak = s.peak, got = got, sea = 1}, true, sec); _busy = false; if i != slot: return ""
	if d.status == 409 and str(d.save).sha256_text() in was: me.rev = int(d.rev); return await push(sec) # an earlier upload had arrived after all, only the answer was lost
	if d.ok:
		me.rev = int(d.rev); me.name = d.name; me.badge = int(d.badge); me.stamp = at; me.erase("sent"); keep(); if not is_same(s, Game.s): return ""
		for g: int in got: s.got.erase(g)
		if Game.active: _prizes(d.prizes)
		return ""
	if d.status == 409: me.erase("sent"); keep(); other = true; cloud = {rev = int(d.rev), save = str(d.save)}; return "other"
	if d.status == 401: me.erase("token"); keep(); return "token"
	return "net"
func farewell() -> void: ## the app goes to the background, where the main loop stands still: this upload goes out from a thread. Nobody waits for the answer, the next push() finds out by itself
	if base == "" or not named() or other or _busy or not Game.active or Game.slot != slot or (_bye and _bye.is_alive()): return
	if _bye and _bye.is_started(): _bye.wait_to_finish()
	Game.save_game(); var s := Game.s; var text := _pack(); me.sent = ((me.get("sent", []) as Array) + [text.sha256_text()]).slice(-9); keep()
	_bye = Thread.new(); _bye.start(_send_off.bind(base, str(me.token), JSON.stringify({rev = me.rev, save = text, now = {lv = s.lv, turns = s.turns}, peak = s.peak, got = s.got})))
static func _send_off(b: String, token: String, body: String) -> void:
	var tls := b.begins_with("https"); var hp := b.get_slice("://", 1).split(":"); var t0 := Time.get_ticks_msec()
	for i in 4:
		var c := HTTPClient.new(); c.connect_to_host(hp[0], int(hp[1]) if hp.size() > 1 else (443 if tls else 80), TLSOptions.client() if tls else null)
		while c.get_status() in [HTTPClient.STATUS_RESOLVING, HTTPClient.STATUS_CONNECTING] and Time.get_ticks_msec() - t0 < 8000: c.poll(); OS.delay_msec(8)
		if c.get_status() != HTTPClient.STATUS_CONNECTED: OS.delay_msec(150); continue
		c.request(HTTPClient.METHOD_POST, "/v1/sync", PackedStringArray(["Content-Type: application/json", "Authorization: Bearer " + token]), body)
		while c.get_status() == HTTPClient.STATUS_REQUESTING and Time.get_ticks_msec() - t0 < 12000: c.poll(); OS.delay_msec(8)
		return
func _prizes(a: Array) -> void: ## the id stays in the save until the server knows, so nothing is paid twice
	var l := []; for p: Dictionary in a: if int(p.id) not in Game.s.got: Game.s.got.append(int(p.id)); Game.s.money += int(p.money); Game.add_xp(int(p.xp), true); l.append(p)
	if l.is_empty(): return
	Game.changed.emit(); Game.save_game(); won.emit(l)
func check() -> String: ## when a slot is opened: "" go on, "ask" two saves went different ways, "newer" this app is too old, "token" sign in again
	var clean: bool = not Game.s.has("stamp") or absf(float(Game.s.stamp) - float(me.get("stamp", -9.0))) < 1.5; var r := await push(6.0); if r != "other": return r
	if _open(cloud.save).get("v", 0) > Game.VERSION: return "newer"
	if not clean: return "ask"
	take_cloud(); return ""
func take_cloud() -> void:
	if not _adopt(cloud.save): return
	me.rev = cloud.rev; keep(); Game.start(slot); other = false; cloud = {}
func take_mine() -> void: me.rev = cloud.rev; keep(); other = false; cloud = {}; push()

# ---- 朋友
func mail() -> int: return asks.size() + friends.reduce(func(n: int, f: Dictionary) -> int: return n + int(f.unread), 0) ## what has not been looked at
func fetch_friends() -> String:
	if not named(): return ""
	var i := slot; var d := await api("/v1/friends?sea=%d" % (1 if Game.active else 0), null, true); if i != slot: return ""
	if not d.ok: return why(d)
	for l: Array in [d.friends, d.asks, d.sent]: for f: Dictionary in l: f.id = int(f.id)
	friends = d.friends; asks = d.asks; sent = d.sent; friends_changed.emit(); return ""
func ask(nm: String) -> Dictionary:
	var d := await api("/v1/friend", {name = nm}, true); if d.ok: await fetch_friends()
	return d
func answer(id: int, yes: bool) -> String: var d := await api("/v1/answer", {id = id, yes = yes}, true); await fetch_friends(); return "" if d.ok else why(d)
func unfriend(id: int) -> String: var d := await api("/v1/unfriend", {id = id}, true); await fetch_friends(); return "" if d.ok else why(d)
func write(id: int, text: String) -> Dictionary: return await api("/v1/chat", {to = id, text = text}, true)
func read(id: int, after: int) -> Dictionary: return await api("/v1/chat?with=%d&after=%d&sea=%d" % [id, after, 1 if Game.active else 0], null, true)

# ---- 公告
func news_text() -> String: return news.text if str(news.text) != "" else NEWS
func fetch_news(sec := 12.0) -> void: var d := await api("/v1/news", null, false, sec); if d.ok: _news(d) ## asked by the title once it can be seen: while the app is still loading, requests stand still and time out
func _news(d: Dictionary) -> void: news = {text = str(d.get("text", "")), at = int(d.get("at", 0))}; Game._write("user://news.json", news); news_changed.emit()
func try_code(c: String) -> String: var d := await api("/v1/news", {code = c}); return "" if d.ok else why(d)
func post_news(c: String, text: String) -> String:
	var d := await api("/v1/news", {code = c, text = text}); if d.ok: _news(d)
	return "" if d.ok else why(d)
