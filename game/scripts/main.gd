extends Node
## Scene flow: title <-> island, one modal page at a time, autosave, Android back button.
var title: Title
var world: World
var player: Player
var hud: Hud
var book: Book
var catching: CatchView
var top: CanvasLayer
var toasts: VBoxContainer
var fade: ColorRect
var load_l: Label
var thumb: Image
var busy := false
var trial: Trial

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; top = CanvasLayer.new(); top.layer = 10; add_child(top)
	fade = ColorRect.new(); fade.color = Color(0.012, 0.04, 0.07); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; Ui.full(fade); top.add_child(fade); load_l = Ui.lab("", 40, Ui.FOAM, true); Ui.full(load_l); load_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; load_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; fade.add_child(load_l)
	var tl := CanvasLayer.new(); tl.layer = 9; add_child(tl); toasts = VBoxContainer.new(); toasts.alignment = BoxContainer.ALIGNMENT_BEGIN; toasts.add_theme_constant_override("separation", 10); toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE; toasts.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); toasts.offset_top = 132; tl.add_child(toasts)
	Game.dawn.connect(func() -> void: if Game.active and trial == null: _toast("天亮了，商人換了一批新的渡劫果", "info"))
	Game.leveled.connect(func(n: int) -> void: if Game.active: Sfx.play("levelup"); _toast("升到 LV %d：力氣 +%d%%，耐壓 +%d 公尺" % [n, int(Db.LV_PULL), int(Db.LV_DEPTH)], "good"))
	Game.job_moved.connect(func(q: Dictionary) -> void: if q.got >= q.n: Sfx.play("quest"); _toast("任務完成：%s。回公會領獎" % Db.job_text(q), "good") else: _toast("任務：%s（%d／%d）" % [Db.job_text(q), q.got, q.n], "info"))
	Game.use_charm.connect(func() -> void: _want.call_deferred("charm")); Game.fainted.connect(_faint); Game.toast.connect(_toast); get_tree().paused = false
	Net.won.connect(_won); Crew.spoke.connect(_spoke); Crew.kicked.connect(func(why: String) -> void: Game.toast.emit(why, "bad"); Sfx.play("lost", 0.6))
	if not Dev.args.has("shot"): show_title()
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_GO_BACK_REQUEST: back()
	elif w == NOTIFICATION_APPLICATION_PAUSED or w == NOTIFICATION_WM_CLOSE_REQUEST:
		if Game.active: Game.save_game(); if w == NOTIFICATION_APPLICATION_PAUSED: Net.farewell()
		if w == NOTIFICATION_APPLICATION_PAUSED and hud and not book and not catching and not busy: _pause()
func _unhandled_key_input(e: InputEvent) -> void: if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE: back()
func back() -> void:
	if busy: return
	if book: book.close()
	elif catching: catching._leave()
	elif hud: _pause()
	elif title: get_tree().quit()

func _toast(text: String, kind: String) -> void:
	while toasts.get_child_count() > 2: var o := toasts.get_child(0); toasts.remove_child(o); o.queue_free()
	var p := PanelContainer.new(); var c: Color = {good = Color("#2f9e8f"), bad = Ui.RED, info = Ui.INK2}.get(kind, Ui.INK2); var sb := Ui.box(Color(0.015, 0.09, 0.13, 0.92), c, 0, 10, 32); sb.border_width_left = 10; sb.content_margin_top = 14; sb.content_margin_bottom = 14; p.add_theme_stylebox_override("panel", sb); p.add_child(Ui.lab(text, 30, Ui.FOAM, true)); p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; toasts.add_child(p)
	p.modulate.a = 0.0; var tw := p.create_tween(); tw.tween_property(p, "modulate:a", 1.0, 0.12); tw.tween_interval(2.3); tw.tween_property(p, "modulate:a", 0.0, 0.4); tw.tween_callback(p.queue_free)
func _fade(to: float, d := 0.35) -> void: var tw := create_tween(); tw.tween_property(fade, "modulate:a", to, d); await tw.finished

func show_title() -> void:
	busy = true; fade.mouse_filter = Control.MOUSE_FILTER_STOP; load_l.text = "準備中……"; await _fade(1.0, 0.3 if world else 0.0); for i in 2: await get_tree().process_frame
	if world: Crew.stop(); Game.save_game(); Net.push(); Game.active = false; hud.queue_free(); player.queue_free(); world.queue_free(); hud = null; player = null; world = null; await get_tree().process_frame
	else: Net.load_slot(maxi(1, Game.latest()))
	title = Title.new(); add_child(title); title.chosen.connect(_title_pick); for i in 6: await get_tree().process_frame
	load_l.text = ""; await _fade(0.0, 0.8); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; busy = false
	if not Net.online: Net.fetch_news()
	if not Net.told and book == null: open(Online.News.new()) ## 每次進入遊戲都會跳出來
func _title_pick(id: String) -> void:
	if busy or book: return
	_next = {}
	match id:
		"start": _go(Net.slot)
		"save": var b := Books.Saves.new(); b.chosen.connect(func(i: int) -> void: b.close(); await b.closed; _go(i)); open(b)
		"codex": open(Books.Codex.new())
		"board": open(Online.Board.new())
		"friends": _friends()
		"settings": var b := Books.Pause.new(); b.in_game = false; b.title = "設定"; b.act.connect(_account); open(b)
func _account(id: String) -> void: ## 設定: 取名字, 改名字, 改密碼
	var p := book; book = null; p.close(); await p.closed; var b := Online.Name.new(); b.mode = id; open(b); await b.closed; if title and book == null: _title_pick("settings")
func _go(i: int) -> void: ## a name first, then the island
	if busy or book: return
	Net.load_slot(i)
	if not Net.named() and not Net.online and not Net.tried: Net.tried = true; busy = true; await Net.fetch_news(3.0); busy = false
	if not Net.named() and Net.online and not Net.asked:
		Net.asked = true; var b := Online.Name.new(); b.first = true; if Net.me.has("name"): b.mode = "login"; b._n = str(Net.me.name)
		open(b); await b.closed; if not b.go_on: Net.asked = false; return
	enter(Net.slot)

func enter(slot: int) -> void:
	if busy: return
	busy = true; fade.mouse_filter = Control.MOUSE_FILTER_STOP; load_l.text = "出海準備中……"; await _fade(1.0); Game.start(slot)
	if Net.slot != slot: Net.load_slot(slot)
	if Net.named() and not await _meet(): return
	if title: title.queue_free(); title = null
	for i in 3: await get_tree().process_frame
	var t0 := Time.get_ticks_msec(); world = World.new(); add_child(world); await get_tree().process_frame; player = Player.new(); hud = Hud.new(); world.add_child(player); player.setup(world, hud); var L := CanvasLayer.new(); L.layer = 2; world.add_child(L); L.add_child(hud); hud.setup(player, world); hud.want.connect(_want); player.fishing.landed.connect(_landed); Sfx.music("calm")
	for i in 24: await get_tree().process_frame
	load_l.text = ""; await _fade(0.0, 0.7); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; busy = false; Quality.settle();
	if OS.is_debug_build(): print("ENTER %d ms" % (Time.get_ticks_msec() - t0))
	if Game.gift != "": hud.banner("老玩家禮物", Game.gift); Game.gift = ""; Sfx.play("ascend"); Game.save_game()
	elif _next.is_empty(): hud.banner("第一層　近海區", "水深 0～200 公尺")
	if not _next.is_empty(): var f := _next; _next = {}; _visit(f)
func _meet() -> bool: ## the save in the cloud and the one here. false: back to the title
	load_l.text = "連線中……"; var r := await Net.check(); load_l.text = "出海準備中……"
	match r:
		"net": Game.toast.emit("連不上網路，先離線玩，之後會自動補上", "info")
		"newer": Game.toast.emit("雲端的存檔是比較新的版本做的，更新遊戲後才會接上", "bad")
		"token": Game.toast.emit("密碼改過了，到標題的設定重新登入", "bad")
		"ask":
			Game.active = false; load_l.text = ""; await _fade(0.0, 0.3); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; busy = false; var b := Online.Choose.new(); open(b); await b.closed; var k := b.pick_; if k == "": Net.load_slot(Net.slot); return false
			busy = true; fade.mouse_filter = Control.MOUSE_FILTER_STOP; load_l.text = "出海準備中……"; await _fade(1.0, 0.3); Game.active = true; if k == "cloud": Net.take_cloud()
			else: Net.take_mine()
	return true
func _won(a: Array) -> void: ## prizes of the week, told once the island can be seen
	while busy or hud == null or book or catching: await get_tree().create_timer(0.3).timeout; if not Game.active: return
	var xp := 0; var mo := 0; var l: Array[String] = []; for p: Dictionary in a: xp += int(p.xp); mo += int(p.money); for b: Array in Db.BOARDS: if b[0] == p.board: l.append("%s No.%d" % [b[1], int(p.place)])
	await get_tree().create_timer(3.0).timeout; if hud: hud.banner("排行榜結算", "%s　+%s 經驗　+%s 元" % ["、".join(l), Db.cash(xp), Db.cash(mo)]); Sfx.play("ascend")
func _want(id: String) -> void:
	if book or catching or busy: return
	match id:
		"pause": _pause()
		"bag": open(Books.Bag.new())
		"shop": open(Books.Shop.new())
		"cook": open(Books.Cook.new())
		"altar": var b := Books.Altar.new(); b.begin.connect(_trial); open(b)
		"house": var b := Books.House.new(); b.built.connect(_built); b.rest.connect(_rest); open(b)
		"guild": open(Books.Guild.new())
		"reborn": var b := Books.Reborn.new(); b.go_on.connect(_rebirth); open(b)
		"aqua": var b := Books.Aqua.new(); b.built.connect(_aqua_built); open(b)
		"friends": _friends()
		"home": _home()
		"charm": _warp()
		"trade": var i := world.trench.near_seller(player.global_position, 30.0); if i >= 0: var b := Books.Trader.new(); b.at = i; Sfx.play("trader"); open(b)
		"sushi": var b := Books.Sushi.new(); b.built.connect(_sushi_built); open(b)
		"dive": _dive(-1)
		"sub": _dive(Game.s.sub)
var _next := {} ## the friend whose island comes after the loading screen
func _friends() -> void:
	var b := Online.Friends.new(); b.join.connect(_join); b.go_home.connect(_go_home); b.need_name.connect(func() -> void: if title: b.close(); await b.closed; _account("new") else: Game.toast.emit("回到標題，按左上角的舵柄取名字", "info")); open(b)
func _spoke(id: int, nm: String, text: String) -> void:
	if book is Online.Friends and book.mode == "chat" and int(book.who.id) == id: return
	for f: Dictionary in Net.friends: if f.id == id: f.unread = int(f.unread) + 1
	Net.friends_changed.emit(); Game.toast.emit("%s：%s" % [nm, text if text.length() < 34 else text.left(32) + "…"], "info"); Sfx.play("message")
func _join(f: Dictionary) -> void: ## 加入: to the island of a friend, from the title or from the own one
	if busy: return
	var b := book; b.close(); await b.closed; if title: _next = f; _go(Net.slot); return
	_visit(f)
func _visit(f: Dictionary) -> void:
	if busy or hud == null: return
	busy = true; hud.locked = true; load_l.text = "前往%s的島……" % f.name; await _fade(1.0, 0.4); if player.dive: player.home()
	Crew.leave(); var e := await Crew.visit(f); if hud == null: return
	if e == "": player.home()
	load_l.text = ""; hud.locked = false; for i in 6: await get_tree().process_frame
	busy = false; Quality.settle(); await _fade(0.0, 0.6)
	if e != "": Game.toast.emit(e, "bad"); Sfx.play("deny"); return
	Sfx.play("join"); hud.banner("%s的島" % f.name, "一起出海吧")
func _go_home() -> void:
	if busy: return
	busy = true; var b := book; b.close(); await b.closed; hud.locked = true; await _fade(1.0, 0.3); Crew.leave(); player.home(); for i in 6: await get_tree().process_frame
	hud.locked = false; busy = false; Quality.settle(); Game.toast.emit("回到自己的島了", "good"); await _fade(0.0, 0.5)
func _home() -> void:
	if not player.away(): return
	busy = true; hud.locked = true; await _fade(1.0, 0.3); player.home(); for i in 4: await get_tree().process_frame
	hud.locked = false; busy = false; Quality.settle(); Sfx.play("wood"); Game.toast.emit("回到小島了", "good"); await _fade(0.0, 0.45)
func _built() -> void: ## the page closes first, so the house can be seen going up
	busy = true; var b := book; b.close(); await b.closed; var d := World.HOUSE - player.global_position; player.yaw = atan2(-d.x, -d.z); player.pitch = -0.05; await get_tree().create_timer(0.35).timeout; busy = false; if world == null: return
	Sfx.play("build"); Game.build(); hud.banner("%s蓋好了" % Db.HOUSES[Game.s.house - 1].name, "愛心上限 %d 個" % Game.max_hp() if Game.s.house > 1 else "在這裡睡覺可以補滿愛心"); if Game.settings.vibrate: Input.vibrate_handheld(150)
func _aqua_built() -> void:
	busy = true; var b := book; b.close(); await b.closed; var d := World.AQUA - player.global_position; player.yaw = atan2(-d.x, -d.z); player.pitch = 0.05; await get_tree().create_timer(0.35).timeout; busy = false; if world == null: return
	if not Game.build_aqua(): return
	Sfx.play("build"); hud.banner("水族館開張了", "把背包裡的魚放進去，大家都看得到"); if Game.settings.vibrate: Input.vibrate_handheld(150)
func _sushi_built() -> void:
	busy = true; var b := book; b.close(); await b.closed; var p := player.global_position; var inside := p.distance_to(World.SUSHI) < 6.5
	if inside: hud.locked = true; await _fade(1.0, 0.25); player.global_position = World.at_sushi(Vector3(1.5, 0.3, -9.0)); player.global_position.y = Sea.ground(player.global_position.x, player.global_position.z) + 0.2; player._snap = true
	var d := World.SUSHI - player.global_position; player.yaw = atan2(-d.x, -d.z); player.pitch = 0.02; for i in 4: await get_tree().process_frame
	if inside: hud.locked = false; await _fade(0.0, 0.3)
	busy = false; if world == null or not Game.build_shop(): return
	Sfx.play("build"); hud.banner("%s開張了" % Db.SUSHI[Game.s.shop.lv].name, "座位 %d 個，師傅最多 %d 位" % [Db.seats(Game.s.shop.lv), Db.staff_max(Game.s.shop.lv)]); if Game.settings.vibrate: Input.vibrate_handheld(150)
func _warp() -> void: ## 瞬移符籙: 500 to 1000 metres towards the bow
	if not player.aboard or player.dive or player.fishing.state != "idle": Game.toast.emit("要在船上、沒有在釣魚的時候才能用", "bad"); Sfx.play("deny"); return
	if Game.s.charms < 1: Game.toast.emit("沒有瞬移符籙了", "bad"); Sfx.play("deny"); return
	var b := player.boat; var f := b.fwd(); var want := randf_range(Db.WARP[0], Db.WARP[1]); var got := 0.0; var n := want
	while n > 60.0: # the farthest place on that line where a hull can float
		var q := b.position + f * n; if Vector2(q.x, q.z).length() < Sea.EDGE - 12.0 and Sea.depth(q.x, q.z) > 8.0: got = n; break
		n -= 20.0
	if got < 60.0: Game.toast.emit("這個方向沒有海可以去，先把船頭轉過來", "bad"); Sfx.play("deny"); return
	Game.s.charms -= 1; busy = true; hud.locked = true; Sfx.play("warp"); fade.color = Color(0.75, 1.0, 0.86); await get_tree().create_timer(1.35).timeout; await _fade(1.0, 0.12); b.position += f * got; b.vel = f * 6.0; player._snap = true; world._tick_now(); for i in 6: await get_tree().process_frame
	hud.locked = false; busy = false; Quality.settle(); Game.changed.emit(); Game.save_game(); Game.toast.emit("瞬移了 %d 公尺" % int(got), "good"); await _fade(0.0, 0.5); fade.color = Color(0.012, 0.04, 0.07)
func _rebirth() -> void: ## 重生: step onto the altar, light, and start again one 轉 higher
	busy = true; var b := book; b.close(); await b.closed; hud.locked = true; var at := World.reborn_at(); player.velocity = Vector3.ZERO; player.global_position = at + Vector3(0, 0.55, 0); player.face = World.GUILD_ROT; player.yaw = World.GUILD_ROT + PI + 0.25; player.pitch = -0.12; player._snap = true; Sfx.play("reborn"); await get_tree().create_timer(2.35).timeout; if world == null: return
	world.rebirth_fx(); Game.rebirth(); fade.color = Color(0.90, 0.97, 1.0); fade.modulate.a = 0.9; if Game.settings.vibrate: Input.vibrate_handheld(500)
	await get_tree().create_timer(0.15).timeout; await _fade(0.0, 1.1); fade.color = Color(0.012, 0.04, 0.07); hud.locked = false; busy = false; Net.push(); hud.banner("第 %d 次重生" % Game.s.turns, "%d轉 %d LV" % [Game.s.turns, Game.s.lv])
func _rest() -> void:
	busy = true; var b := book; b.close(); await b.closed; hud.locked = true; Sfx.play("sleep"); load_l.text = "睡覺中……"; await _fade(1.0, 0.6); Game.rest(); for i in 30: await get_tree().process_frame
	load_l.text = ""; hud.locked = false; busy = false; Quality.settle(); Game.toast.emit("睡飽了，愛心補滿了。現在是%s" % Game.clock_text(), "good"); await _fade(0.0, 0.7)
func _faint() -> void: ## the last heart is gone
	busy = true; hud.locked = true; Sfx.play("lost"); load_l.text = "你昏過去了……"; await _fade(1.0, 0.5); await get_tree().create_timer(1.1).timeout; Game.faint(); player.wake(); for i in 6: await get_tree().process_frame
	load_l.text = ""; hud.locked = false; busy = false; Quality.settle(); Sfx.music("calm"); Game.toast.emit("醒來時已經躺在%s，那條魚跑掉了" % ("家門口" if Game.s.house > 0 else "營火旁邊"), "bad"); await _fade(0.0, 0.8)
func _trial(id: int, k: int) -> void:
	var r := Game.ring(id); if busy or not Game.trial_ok(r) or not Game.trial_eat(k): return
	busy = true; if book: var b := book; b.close(); await b.closed
	hud.locked = true; Game.hold = true; await _fade(1.0, 0.3); hud.visible = false; Quality.busy = true; trial = Trial.new(); world.add_child(trial); trial.setup(player, r, k); trial.over.connect(_trial_end); for i in 6: await get_tree().process_frame
	await _fade(0.0, 0.5)
func _trial_end(_win: bool) -> void:
	await _fade(1.0, 0.35); trial.close(); trial = null; for i in 4: await get_tree().process_frame
	hud.visible = true; hud.locked = false; Game.hold = false; Quality.busy = false; busy = false; Quality.settle(); await _fade(0.0, 0.4)
func _dive(k: int) -> void:
	var no := player.dive_ok(k); if no != "": Game.toast.emit(no, "bad"); Sfx.play("deny"); return
	busy = true; hud.locked = true; await _fade(1.0, 0.2); player.begin_dive(k); player.dive.landed.connect(_landed); player.dive.over.connect(_surface)
	for i in 5: await get_tree().process_frame
	hud.locked = false; busy = false; Quality.settle(); await _fade(0.0, 0.4)
func _surface(why: String) -> void:
	busy = true; hud.locked = true; if why != "": Game.toast.emit(why, "bad")
	await _fade(1.0, 0.3); player.end_dive(); for i in 3: await get_tree().process_frame
	hud.locked = false; busy = false; Quality.settle(); await _fade(0.0, 0.4)
func _landed(f: Dictionary) -> void:
	Crew.caught(f)
	catching = CatchView.new(); hud.locked = true; hud.visible = false; Game.hold = true; get_viewport().disable_3d = true; Quality.busy = true; var L := CanvasLayer.new(); L.layer = 5; add_child(L); L.add_child(catching); catching.setup(f)
	catching.done.connect(func() -> void:
		await _fade(1.0, 0.18); get_viewport().disable_3d = false; L.queue_free(); catching = null; hud.locked = false; hud.visible = true; Game.hold = false; Quality.busy = false; Quality.settle(); await _fade(0.0, 0.25))
func open(b: Book) -> void:
	toasts.offset_top = 34.0; book = b; var L := CanvasLayer.new(); L.layer = 6; add_child(L); L.add_child(b); if hud: hud.locked = true; hud.visible = false
	Game.hold = true; Quality.dim(true); b.closed.connect(func() -> void:
		L.queue_free()
		if book == b: toasts.offset_top = 132.0; book = null; get_tree().paused = false; Game.hold = false; Quality.dim(false); if hud: hud.locked = false; hud.visible = true)
func _pause() -> void:
	if world: hud.visible = false; toasts.visible = false; await RenderingServer.frame_post_draw; thumb = get_viewport().get_texture().get_image(); thumb.resize(480, int(480.0 * thumb.get_height() / thumb.get_width()), Image.INTERPOLATE_LANCZOS); toasts.visible = true
	var b := Books.Pause.new(); b.act.connect(_pause_act); open(b); get_tree().paused = true; if Net._t > 10.0: Net.push()
func _save_thumb() -> void: if thumb: thumb.save_png("user://save_%d.png" % Game.slot)
func _pause_act(id: String) -> void:
	match id:
		"save": Game.save_game(false); _save_thumb(); Sfx.play("ding", 0.5)
		"codex":
			var p := book; book = null; p.close(); await p.closed; var c := Books.Codex.new(); open(c); get_tree().paused = true; c.closed.connect(func() -> void: _pause.call_deferred())
		"title": _save_thumb(); book.close(); show_title()
