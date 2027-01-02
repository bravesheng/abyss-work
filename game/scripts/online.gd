class_name Online
## Pages of the online part: 公告, name and password, 排行榜, friends, and the choice between two saves.
static func field(hint: String, n: int, secret := false) -> LineEdit:
	var e := LineEdit.new(); e.placeholder_text = hint; e.max_length = n; e.secret = secret; e.custom_minimum_size = Vector2(600, 88); e.context_menu_enabled = false; e.add_theme_font_size_override("font_size", 40); if secret: e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD
	_look(e); return e
static func _look(e: Control) -> void:
	for k in ["normal", "focus"]: e.add_theme_stylebox_override(k, Ui.box(Color("#fffdf6"), Ui.AQUA if k == "focus" else Color(Ui.INK, 0.6), 4 if k == "focus" else 3, 12, 24))
	e.add_theme_color_override("font_color", Ui.INK); e.add_theme_color_override("font_placeholder_color", Color(Ui.INK2, 0.6)); e.add_theme_color_override("caret_color", Ui.INK); e.add_theme_constant_override("caret_width", 4)
static func chip(text: String, col: Color, size := 24) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Ui.box(col.darkened(0.45), col, 3, 8, 12)); p.add_child(Ui.lab(text, size, col.lightened(0.55), true)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; return p
static func badge(n: int, size := 24) -> PanelContainer: return chip(Db.BADGES[n], Color(Db.BADGE_C[n]), size)
static func date(unix: float) -> Dictionary: return Time.get_datetime_dict_from_unix_time(int(unix) + int(Time.get_time_zone_from_system().bias) * 60)
static func para(text: String, size: int, w: float, col := Ui.INK) -> Label: var l := Ui.lab(text, size, col); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = w; return l

## 公告: in front of the title, with a small 輸 in the corner for whoever knows the code
class News extends Book:
	var mode := "" ## "", "code", "edit"
	var code := ""
	var msg := ""
	var edit: TextEdit
	func _init() -> void: title = "公告"; scale_k = Vector2(0.80, 0.74)
	func _ready() -> void: super._ready(); Net.news_changed.connect(refresh)
	func build() -> void: pass
	func refresh() -> void:
		if _closing: return
		for c in sheet.get_children(): if c.has_meta("row"): c.queue_free()
		var w := area.x; var V := VBoxContainer.new(); V.set_meta("row", true); V.position = Vector2(w * 0.07, area.y * TOP + 60.0); V.size = Vector2(w * 0.86, 0); V.add_theme_constant_override("separation", 22); sheet.add_child(V); money_l.text = ""
		match mode:
			"":
				V.add_child(Online.para(Net.news_text(), 42, w * 0.86)); var b := RoundBtn.new("輸", 40, 30, true); b.set_meta("row", true); sheet.add_child(b); b.at(Vector2(84, area.y - 78)); b.tapped.connect(func() -> void: Sfx.play("click"); mode = "code"; msg = ""; refresh())
				var ok := Ui.btn("知道了", "red", close, 36); ok.set_meta("row", true); ok.custom_minimum_size = Vector2(260, 92); ok.position = Vector2(w * 0.5 - 130.0, area.y - 126.0); sheet.add_child(ok)
			"code":
				V.add_child(Online.para("輸入密碼，就可以更換公告。", 34, w * 0.86)); var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 18); V.add_child(H); var e := Online.field("公告密碼", 24); H.add_child(e); H.add_child(Ui.btn("確定", "red", func() -> void: _code(e.text), 34)); H.add_child(Ui.btn("返回", "line", func() -> void: mode = ""; refresh(), 34)); e.text_submitted.connect(_code); e.grab_focus.call_deferred(); V.add_child(Online.para(msg, 30, w * 0.86, Ui.RED))
			"edit":
				V.add_theme_constant_override("separation", 14); edit = TextEdit.new(); edit.custom_minimum_size = Vector2(w * 0.86, area.y * 0.36); edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY; edit.context_menu_enabled = false; edit.add_theme_font_size_override("font_size", 36); edit.text = Net.news_text(); Online._look(edit); V.add_child(edit)
				var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 18); V.add_child(H); H.add_child(Ui.btn("發布給所有人", "red", _post, 34)); H.add_child(Ui.btn("取消", "line", func() -> void: mode = ""; refresh(), 34)); var l := Online.para(msg if msg != "" else "發布之後，所有玩家打開遊戲都會看到。最多 300 個字。", 28, 520.0, Ui.RED if msg != "" else Ui.INK2); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; H.add_child(l); edit.grab_focus.call_deferred()
	func _wait(t: String) -> void:
		for c in sheet.get_children(): if c.has_meta("row"): c.queue_free()
		var l := Ui.lab(t, 36, Ui.INK2); l.set_meta("row", true); l.position = Vector2(area.x * 0.07, area.y * TOP + 60.0); sheet.add_child(l)
	func _code(t: String) -> void:
		code = t.strip_edges(); _wait("確認中……"); msg = await Net.try_code(code); if msg == "": mode = "edit"
		refresh()
	func _post() -> void:
		var t := edit.text; _wait("發布中……"); msg = await Net.post_news(code, t); if msg == "": mode = ""; Sfx.play("stamp"); Game.toast.emit("公告換好了，所有玩家都會看到", "good")
		refresh(); if mode == "edit": edit.text = t

## name and password: new, login, rename, password
class Name extends Book:
	var mode := "new"
	var go_on := false ## the game may start
	var first := false ## asked on the way into the game
	var msg := ""
	var busy := false
	var _n := ""; var _p := ""
	const T := {new = "取名字", login = "登入", rename = "改名字", password = "改密碼"}
	func _init() -> void: title = "取名字"
	func build() -> void: pass
	func refresh() -> void:
		if _closing: return
		for c in sheet.get_children(): if c.has_meta("row"): c.queue_free()
		money_l.text = ""; title_l.text = T[mode]; var w := area.x; var V := VBoxContainer.new(); V.set_meta("row", true); V.position = Vector2(w * 0.07, area.y * TOP + 34.0); V.size = Vector2(w * 0.86, 0); V.add_theme_constant_override("separation", 16); sheet.add_child(V)
		if busy: V.add_child(Ui.lab("連線中……", 36, Ui.INK2)); return
		var fs := {}
		for k: Array in [["n", "名字", "1 到 %d 個字" % Net.NAME_MAX, Net.NAME_MAX, mode != "password"], ["p", "密碼" if mode != "password" else "新密碼", "至少 %d 個字" % Net.PW_MIN, 30, mode != "rename"]]:
			if not k[4]: continue
			var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 18); V.add_child(H); var l := Ui.lab(k[1], 38, Ui.INK, true); l.custom_minimum_size.x = 150; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; H.add_child(l); var e := Online.field(k[2], k[3], k[0] == "p"); e.text = _n if k[0] == "n" else _p; H.add_child(e); fs[k[0]] = e
			e.text_changed.connect(func(t: String) -> void: if k[0] == "n": _n = t else: _p = t); e.text_submitted.connect(func(_t: String) -> void: if k[0] == "n" and fs.has("p"): fs.p.grab_focus() else: _send())
			if k[0] == "p": var s := Ui.btn("顯示", "line", func() -> void: pass, 30); s.pressed.connect(func() -> void: e.secret = not e.secret; s.text = "顯示" if e.secret else "隱藏"); H.add_child(s)
		var B := HBoxContainer.new(); B.add_theme_constant_override("separation", 18); V.add_child(B); var go_b := Ui.btn({new = "就用這個名字", login = "登入", rename = "改好了", password = "改好了"}[mode], "red", _send, 36); go_b.custom_minimum_size = Vector2(300, 96); B.add_child(go_b)
		if mode == "new": B.add_child(Ui.btn("我有名字了，登入", "aqua", _mode.bind("login"), 34))
		if mode == "login": B.add_child(Ui.btn("還沒有名字", "line", _mode.bind("new"), 34))
		if first: B.add_child(Ui.btn("先不取名", "line", func() -> void: go_on = true; close(), 34))
		for b: Control in B.get_children(): b.custom_minimum_size.y = 96
		V.add_child(Online.para(msg if msg != "" else " ", 32, w * 0.86, Ui.RED))
		for t: String in {new = ["取了名字就能上排行榜，存檔也會放到雲端。換手機時輸入名字和密碼，就可以繼續玩。", "名字大家都看得到，不要用真的姓名。", "密碼忘記了沒有辦法找回來，要記好；也不要用別的地方用過的密碼。"], login = ["輸入名字和密碼，雲端的存檔就會回來。", "這一格已經有別的存檔時，會放到另一個空的格子。"], rename = ["排行榜和頭上的名字會一起換，密碼不變。"], password = ["改好之後，其他手機和平板要用新密碼重新登入。", "密碼忘記了沒有辦法找回來，要記好。"]}[mode]: V.add_child(Online.para(t, 30, w * 0.86, Ui.INK2))
	func _mode(m: String) -> void: mode = m; msg = ""; refresh()
	func _send() -> void:
		_n = _n.strip_edges(); DisplayServer.virtual_keyboard_hide()
		if mode != "password" and _n == "": msg = "先打上名字"; refresh(); return
		if mode != "rename" and _p.length() < Net.PW_MIN: msg = "密碼至少要 %d 個字" % Net.PW_MIN; refresh(); return
		busy = true; refresh()
		match mode:
			"new": msg = await Net.register(_n, _p)
			"login": msg = await Net.login(_n, _p)
			"rename": msg = await Net.rename(_n)
			"password": msg = await Net.password(_p)
		busy = false; if msg != "": refresh(); return
		Sfx.play("stamp"); Game.toast.emit({new = "名字取好了：%s", login = "歡迎回來，%s", rename = "名字改成%s了", password = "%s的密碼改好了"}[mode] % Net.my_name(), "good"); go_on = true; close()
	func close() -> void: if not busy: super.close()

## two saves of the same name: the one in the cloud and the one on this tablet
class Choose extends Book:
	var pick_ := "" ## cloud or mine
	var sure := ""
	func _init() -> void: title = "選一份存檔"
	func build() -> void: pass
	func refresh() -> void:
		if _closing: return
		for c in sheet.get_children(): if c.has_meta("row"): c.queue_free()
		money_l.text = ""; var w := area.x; var V := VBoxContainer.new(); V.set_meta("row", true); V.position = Vector2(w * 0.06, area.y * TOP + 44.0); V.size = Vector2(w * 0.88, 0); V.add_theme_constant_override("separation", 30); sheet.add_child(V)
		V.add_child(Online.para("「%s」在別的手機或平板上也玩過，兩邊的進度不一樣。要用哪一份繼續？" % Net.my_name(), 36, w * 0.88)); var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 40); V.add_child(H)
		for k: Array in [["cloud", "雲端的存檔", Net._open(Net.cloud.get("save", ""))], ["mine", "這台的存檔", Game.s]]:
			var d: Dictionary = k[2]; var p := PanelContainer.new(); var sb := Ui.box(Color("#fffdf6"), Ui.RED if sure == k[0] else Color(Ui.INK, 0.45), 5 if sure == k[0] else 3, 14, 40); sb.content_margin_top = 30; sb.content_margin_bottom = 30; p.add_theme_stylebox_override("panel", sb); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; H.add_child(p); var C := VBoxContainer.new(); C.add_theme_constant_override("separation", 14); p.add_child(C); C.add_child(Ui.lab(k[1], 44, Ui.INK, true)); var dt := Online.date(float(d.get("stamp", 0)))
			for t: String in ["%sLV %d" % ["%d轉 " % int(d.get("turns", 0)) if int(d.get("turns", 0)) > 0 else "", int(d.get("lv", 1))], "%s 元" % Db.cash(int(d.get("money", 0))), "抓到 %d 隻　魚環 %d 個" % [int(d.get("caught", 0)), (d.get("rings", []) as Array).size()], "作業 %d 分鐘" % int(float(d.get("time", 0)) / 60.0), "最後存檔　%d/%d %02d:%02d" % [dt.month, dt.day, dt.hour, dt.minute]]: C.add_child(Ui.lab(t, 34))
			C.add_child(Ui.gap(8)); C.add_child(Ui.btn("用這一份" if sure != k[0] else "確定用這一份", "red" if sure == k[0] else "aqua", _take.bind(k[0]), 36))
		V.add_child(Online.para("沒有選的那一份會被蓋掉。" if sure == "" else "再按一次就決定了，另一份會被蓋掉。", 32, w * 0.88, Ui.RED))
	func _take(k: String) -> void:
		if sure != k: sure = k; refresh(); return
		pick_ = k; close()

## 排行榜: 錢, 魚環, 等級, 魚. Everybody with a name is on it, by the best they ever had
class Board extends Book:
	var data := {} ## board id -> answer
	var _loading := ""
	var list: VBoxContainer
	func _init() -> void: title = "排行榜"; tabs = Db.BOARDS.duplicate()
	func go(i: int) -> void: tab = i; scroll.scroll_vertical = 0; refresh(); _load(false)
	func build() -> void:
		super.build(); scroll.size.x = area.x * 0.625 - scroll.position.x - 34.0; scroll.size.y = area.y - scroll.position.y - 44.0; list = VBoxContainer.new(); list.add_theme_constant_override("separation", 8); list.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.remove_child(grid); grid.queue_free(); scroll.add_child(list); _load.call_deferred(false)
	static func value(k: String, v: int) -> String: return {money = "%s 元" % Db.cash(v), ring = "%d LV" % v, lv = "%d LV" % v, fish = "%d 隻" % v}[k]
	func _load(again: bool) -> void:
		var k: String = tabs[tab][0]; if _loading == k or (data.has(k) and data[k].ok and not again): return
		_loading = k; if again: data.erase(k); refresh()
		var d := await Net.api("/v1/board?k=" + k, null, Net.named()); if not is_inside_tree() or _closing: return
		d.at = Time.get_unix_time_from_system(); data[k] = d; if _loading == k: _loading = ""
		refresh()
	func refresh() -> void:
		if _closing or list == null: return
		money_l.text = ""; var k: String = tabs[tab][0]; Ui.clear(list); Ui.clear(side); foot_l.text = ""; side.visible = true
		for i in tab_box.get_child_count():
			var b: Button = tab_box.get_child(i); var on := i == tab; var st := Ui.box(Ui.INK if on else Color(Ui.PAPER2, 0.85), Ui.INK, 3, 10, 12)
			for q in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(q, st)
			for q in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(q, Ui.PAPER if on else Ui.INK)
		var d: Dictionary = data.get(k, {}); empty.text = "" if d.get("ok", false) and not d.top.is_empty() else ("讀取中……" if d.is_empty() else ("還沒有人上榜，第一個就是你。" if d.ok else Net.why(d)))
		if not d.is_empty() and not d.ok: side.add_child(Ui.btn("再試一次", "red", _load.bind(true), 34))
		if d.get("ok", false): for i in d.top.size(): list.add_child(_row(i + 1, d.top[i], k))
		var w := side.size.x; side.add_child(Ui.lab("我的名次", 38, Ui.INK, true)); var me: Variant = d.get("me")
		if me is Dictionary: var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 22); side.add_child(H); H.add_child(Ui.lab("No.%d" % int(me.rank), 64, Ui.RED, true)); var l := Ui.lab(value(k, int(me.v)), 38, Ui.INK, true); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; H.add_child(l)
		else: side.add_child(Online.para("取了名字、開始玩之後就會上榜。到標題左上角的齒輪取名字。" if not Net.named() else "還沒有紀錄，玩一下再回來看。", 30, w))
		side.add_child(Online.para({money = "比誰的錢最多。", ring = "每個魚環算它的級數，全部加起來。例如金環是第 6 級，6 個就是 36。", lv = "比誰的等級最高。1 轉算 1000 LV。", fish = "比誰抓過的魚最多隻。"}[k] + "都用最高的時候來排。", 28, w, Ui.INK2)); side.add_child(Ui.gap(6)); side.add_child(Ui.lab("每週日晚上 8 點結算", 34, Ui.INK, true))
		if d.get("ok", false): var left := int(d.next) - int(d.now) - int(Time.get_unix_time_from_system() - d.at); side.add_child(Ui.lab("還有 %s" % ("%d 天 %d 小時" % [left / 86400, left % 86400 / 3600] if left >= 86400 else "%d 小時 %d 分" % [maxi(0, left) / 3600, maxi(0, left) % 3600 / 60]), 28, Ui.INK2))
		for i in 3: side.add_child(Ui.lab("No.%d　%s 經驗　%s 元" % [i + 1, Db.cash(Db.PRIZES[i][0]), Db.cash(Db.PRIZES[i][1])], 30))
		if d.get("ok", false) and not d.last.is_empty(): side.add_child(Ui.gap(6)); side.add_child(Ui.lab("上次結算", 34, Ui.INK, true)); for z: Dictionary in d.last: side.add_child(Ui.lab("No.%d　%s　%s" % [int(z.place), z.name, value(k, int(z.v))], 28))
	func _row(n: int, r: Dictionary, k: String) -> Control:
		var mine: bool = int(r.id) == int(Net.me.get("id", -1)) and Net.named(); var p := PanelContainer.new(); var sb := Ui.box(Color("#fff1cf") if mine else Color("#fffaf0", 0.9), Ui.RED if mine else Color(Ui.INK, 0.25), 4 if mine else 2, 10, 20); p.add_theme_stylebox_override("panel", sb); p.custom_minimum_size.y = 84; p.mouse_filter = Control.MOUSE_FILTER_PASS
		var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 16); H.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(H); var no := Ui.lab("No.%d" % n, 36 if n < 4 else 30, [Color("#b07a00"), Color("#5d7480"), Color("#a35a24")][n - 1] if n < 4 else Ui.INK2, true); no.custom_minimum_size.x = 112; no.size_flags_vertical = Control.SIZE_SHRINK_CENTER; H.add_child(no)
		var C := VBoxContainer.new(); C.add_theme_constant_override("separation", -4); C.size_flags_vertical = Control.SIZE_SHRINK_CENTER; C.size_flags_horizontal = Control.SIZE_EXPAND_FILL; C.mouse_filter = Control.MOUSE_FILTER_IGNORE; H.add_child(C); var N := HBoxContainer.new(); N.add_theme_constant_override("separation", 12); N.mouse_filter = Control.MOUSE_FILTER_IGNORE; C.add_child(N); N.add_child(Ui.lab(r.name, 34, Ui.INK, true)); if int(r.badge) > 0: N.add_child(Online.badge(int(r.badge), 19))
		C.add_child(Ui.lab("現在 %sLV %d" % ["%d轉 " % int(r.turns) if int(r.turns) > 0 else "", int(r.lv)], 22, Ui.INK2)); var v := Ui.lab(value(k, int(r.v)), 34, Ui.INK, true); v.size_flags_vertical = Control.SIZE_SHRINK_CENTER; H.add_child(v); return p

## 朋友: who is there, messages, and the way to their islands
class Friends extends Book:
	signal join(f: Dictionary)
	signal go_home
	signal need_name
	var mode := "" ## "", "add", "chat"
	var who := {} ## the friend of the open chat
	var msg := ""
	var _sure := -1; var _t := 0.0; var _first := true; var _busy := false; var _list: VBoxContainer; var _field: LineEdit; var _top := 0; var _n := ""
	func _init() -> void: title = "朋友"
	func _ready() -> void: super._ready(); Net.friends_changed.connect(_news); Crew.changed.connect(_news); Crew.spoke.connect(func(id: int, _nm: String, _tx: String) -> void: if mode == "chat" and id == int(who.id): _t = 0.0); _t = 0.0
	func build() -> void: pass
	func _news() -> void: if mode == "": refresh()
	func _process(dt: float) -> void:
		if _closing or not Net.named() or mode == "add": return
		_t -= dt; if _t > 0.0 or _busy: return
		_busy = true; _t = 6.0 if mode == "" else 3.5
		if mode == "chat": await _more(); _busy = false; return
		var e := await Net.fetch_friends(); if _first or e != msg: _first = false; msg = e; refresh()
		_busy = false
	func _wipe() -> void: for c in sheet.get_children(): if c.has_meta("row"): c.queue_free()
	func _put(c: Control, at: Vector2) -> Control: c.set_meta("row", true); c.position = at; sheet.add_child(c); return c
	func refresh() -> void:
		if _closing or mode == "chat" and _list != null: return
		_wipe(); money_l.text = ""; title_l.text = {"": "朋友", "add": "加朋友", "chat": "和%s聊天" % who.get("name", "")}[mode]; var w := area.x; var y := area.y * TOP + 30.0
		if mode != "": _put(Ui.btn("返回", "line", _mode.bind(""), 32), Vector2(w - 320.0, area.y * TOP - 92.0)).custom_minimum_size = Vector2(160, 76)
		if not Net.named():
			_put(Online.para("取了名字，才能加朋友、聊天，還有到朋友的島上一起玩。", 36, w * 0.86), Vector2(w * 0.07, y + 20.0)); _put(Ui.btn("取名字", "red", func() -> void: need_name.emit(), 36), Vector2(w * 0.07, y + 130.0)).custom_minimum_size = Vector2(260, 96); return
		match mode:
			"": _people(w, y)
			"add": _adding(w, y)
			"chat": _chatting(w, y)
	func _mode(m: String) -> void: mode = m; msg = ""; _sure = -1; _list = null; _t = 0.0; DisplayServer.virtual_keyboard_hide(); refresh()
	# ---- the list
	func _people(w: float, y: float) -> void:
		_put(Ui.btn("＋ 加朋友", "red", _mode.bind("add"), 32), Vector2(w - 380.0, area.y * TOP - 92.0)).custom_minimum_size = Vector2(220, 76)
		var sc := ScrollContainer.new(); sc.size = Vector2(w * 0.90, area.y - y - 40.0); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 14; _put(sc, Vector2(w * 0.05, y)); var V := VBoxContainer.new(); V.add_theme_constant_override("separation", 12); V.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(V)
		if Crew.visiting(): V.add_child(_row({name = "你在%s的島上" % Crew.host_name(), on = true}, "時間和房子都是他的，釣到的魚是你自己的。", [["回自己的島", "red", func() -> void: go_home.emit()]]))
		for a: Dictionary in Net.asks: V.add_child(_row({name = a.name, on = false}, "想加你為朋友", [["好", "aqua", _answer.bind(a.id, true)], ["不要", "line", _answer.bind(a.id, false)]]))
		for f: Dictionary in Net.friends:
			var here: bool = Crew.mates.has(f.id); var b := [["聊", "ink", _chat.bind(f)]]; if here and Crew.host == Crew.me(): b.append(["請他回去", "line", Crew.kick.bind(f.id)])
			elif here: b.append(["在一起", "line", null])
			elif f.sea: b.append(["加入", "red", func() -> void: join.emit(f)])
			else: b.append(["無", "line", null])
			b.append(["確定刪除？" if _sure == f.id else "刪除", "red" if _sure == f.id else "line", _drop.bind(f.id)]); V.add_child(_row(f, ("在你的島上" if here and Crew.host == Crew.me() else "在同一座島上" if here else "在海上" if f.sea else "在標題畫面" if f.on else "沒有上線") + "　現在 %sLV %d" % ["%d轉 " % int(f.turns) if int(f.turns) > 0 else "", int(f.lv)], b, int(f.unread)))
		for a: Dictionary in Net.sent: V.add_child(_row({name = a.name, on = false}, "等他回答", [["收回", "line", _drop.bind(a.id, true)]]))
		if msg != "": V.add_child(Online.para(msg, 32, w * 0.86, Ui.RED))
		if msg == "" and Net.friends.is_empty() and Net.asks.is_empty() and Net.sent.is_empty(): V.add_child(Online.para("讀取中……" if _first else "還沒有朋友。按右上角的「加朋友」，輸入他在遊戲裡的名字。", 34, w * 0.86, Ui.INK2))
	func _row(f: Dictionary, sub: String, btns: Array, unread := 0) -> Control:
		var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Ui.box(Color("#fffaf0", 0.92), Color(Ui.INK, 0.25), 2, 12, 22)); p.custom_minimum_size.y = 124; p.mouse_filter = Control.MOUSE_FILTER_PASS; var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 18); H.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(H); H.add_child(Online.face(f.get("on", false)))
		var C := VBoxContainer.new(); C.add_theme_constant_override("separation", -2); C.size_flags_horizontal = Control.SIZE_EXPAND_FILL; C.size_flags_vertical = Control.SIZE_SHRINK_CENTER; C.mouse_filter = Control.MOUSE_FILTER_IGNORE; H.add_child(C); var N := HBoxContainer.new(); N.add_theme_constant_override("separation", 12); N.mouse_filter = Control.MOUSE_FILTER_IGNORE; C.add_child(N); N.add_child(Ui.lab(f.name, 40, Ui.INK, true)); if int(f.get("badge", 0)) > 0: N.add_child(Online.badge(int(f.badge), 20))
		C.add_child(Ui.lab(sub, 26, Ui.INK2))
		for b: Array in btns:
			var q := Ui.btn(b[0], b[1], b[2] if b[2] is Callable else func() -> void: pass, 32); q.disabled = not (b[2] is Callable); q.custom_minimum_size = Vector2(96 if b[0] == "聊" else 170, 88); q.size_flags_vertical = Control.SIZE_SHRINK_CENTER; q.mouse_filter = Control.MOUSE_FILTER_PASS; H.add_child(q)
			if b[0] == "聊" and unread > 0: var d := Online.dot(unread); q.add_child(d); d.position = Vector2(66, -14)
		return p
	func _answer(id: int, yes: bool) -> void: msg = await Net.answer(id, yes); if yes and msg == "": Sfx.play("join"); Game.toast.emit("你們是朋友了", "good")
	func _drop(id: int, now := false) -> void:
		if _sure != id and not now: _sure = id; refresh(); return
		_sure = -1; msg = await Net.unfriend(id)
	# ---- asking somebody
	func _adding(w: float, y: float) -> void:
		var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 18); var l := Ui.lab("名字", 38, Ui.INK, true); l.custom_minimum_size.x = 110; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; H.add_child(l); var e := Online.field("朋友在遊戲裡的名字", Net.NAME_MAX); e.text = _n; e.text_changed.connect(func(t: String) -> void: _n = t); H.add_child(e); H.add_child(Ui.btn("送出", "red", _ask, 36)); e.text_submitted.connect(func(_x: String) -> void: _ask()); _put(H, Vector2(w * 0.07, y + 10.0)); e.grab_focus.call_deferred()
		_put(Online.para(msg if msg != "" else " ", 32, w * 0.86, Ui.RED), Vector2(w * 0.07, y + 130.0)); _put(Online.para("他答應之後，你們就能聊天，也能到彼此的島上一起玩。", 30, w * 0.86, Ui.INK2), Vector2(w * 0.07, y + 200.0)); _put(Online.para("只加認識的人。不想理的請求按「不要」，對方不會知道。", 30, w * 0.86, Ui.INK2), Vector2(w * 0.07, y + 252.0))
	func _ask() -> void:
		if _busy or _n.strip_edges() == "": return
		_busy = true; DisplayServer.virtual_keyboard_hide(); var d := await Net.ask(_n.strip_edges()); _busy = false; if not is_inside_tree(): return
		if not d.ok: msg = Net.why(d); refresh(); return
		Sfx.play("stamp"); Game.toast.emit("你和%s是朋友了" % d.name if d.state == "friends" else "送出了，等%s回答" % d.name, "good"); _n = ""; _mode("")
	# ---- messages, the newest on top so the keyboard never covers them
	func _chat(f: Dictionary) -> void: who = f; f.unread = 0; _top = 0; _mode("chat"); Net.friends_changed.emit()
	func _chatting(w: float, y: float) -> void:
		var H := HBoxContainer.new(); H.add_theme_constant_override("separation", 18); _field = Online.field("想說什麼？", 120); _field.custom_minimum_size.x = w * 0.70; H.add_child(_field); H.add_child(Ui.btn("送出", "red", _write, 36)); _field.text_submitted.connect(func(_x: String) -> void: _write()); _put(H, Vector2(w * 0.06, y + 4.0))
		var sc := ScrollContainer.new(); sc.size = Vector2(w * 0.88, area.y - y - 150.0); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 14; _put(sc, Vector2(w * 0.06, y + 112.0)); _list = VBoxContainer.new(); _list.add_theme_constant_override("separation", 12); _list.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(_list); _list.add_child(Online.para("訊息只有你們兩個看得到，7 天後會自動刪除。不要說出自己的密碼、地址或電話。", 26, w * 0.84, Ui.INK2))
	func _more() -> void:
		var id: int = who.id; var d := await Net.read(id, _top); if not is_inside_tree() or _closing or mode != "chat" or int(who.id) != id or _list == null: return
		if not d.ok: if d.get("error", "") == "stranger": Game.toast.emit("你們已經不是朋友了", "bad"); _mode(""); return
		if not d.ok: return
		for m: Dictionary in d.list: if int(m.id) > _top: _top = int(m.id); _line(m)
	func _line(m: Dictionary) -> void:
		var H := HBoxContainer.new(); H.alignment = BoxContainer.ALIGNMENT_END if m.me else BoxContainer.ALIGNMENT_BEGIN; H.add_theme_constant_override("separation", 14); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Ui.box(Color("#d6efe6") if m.me else Color("#fffaf0"), Color(Ui.INK, 0.3), 2, 16, 26)); var t := Ui.lab(str(m.text), 34); t.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY; t.custom_minimum_size.x = minf(Ui.font().get_string_size(str(m.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 6.0, area.x * 0.58); p.add_child(t)
		var dt := Online.date(float(m.at)); var c := Ui.lab("%d/%d %02d:%02d" % [dt.month, dt.day, dt.hour, dt.minute], 22, Ui.INK2); c.size_flags_vertical = Control.SIZE_SHRINK_END; for q: Control in ([c, p] if m.me else [p, c]): H.add_child(q)
		_list.add_child(H); _list.move_child(H, 0)
	func _write() -> void:
		var t := _field.text.strip_edges(); if t == "" or _busy: return
		_busy = true; var id: int = who.id; var d := await Net.write(id, t); _busy = false; if not is_inside_tree(): return
		if not d.ok: Game.toast.emit(Net.why(d), "bad"); return
		if is_instance_valid(_field): _field.text = ""; _field.grab_focus()
		Crew.say(id, t, int(d.id)); Sfx.play("tap"); _t = 0.0
static func face(on: bool) -> Control: ## the little figure of the sheet, with a green ring around whoever is online
	var c := Control.new(); c.custom_minimum_size = Vector2(92, 92); c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.draw.connect(func() -> void:
		var o := Vector2(46, 46); c.draw_circle(o, 36.0, Color("#dbe7e6") if on else Color("#d9d3c6"), true, -1, true); var k := Ui.INK if on else Ui.INK2; c.draw_circle(o + Vector2(0, -9), 11.0, k, true, -1, true); var p := PackedVector2Array(); for i in 17: var a := PI + PI * i / 16.0; p.append(o + Vector2(cos(a) * 20.0, 24.0 + sin(a) * 19.0))
		c.draw_colored_polygon(p, k); c.draw_arc(o, 41.0, 0.0, TAU, 48, Color("#17a673") if on else Color(Ui.INK2, 0.5), 8.0 if on else 3.0, true)); return c
static func dot(n: int) -> Control: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Ui.box(Ui.RED, Ui.PAPER, 2, 20, 10)); p.add_child(Ui.lab(str(mini(n, 99)), 22, Ui.PAPER, true)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; return p
