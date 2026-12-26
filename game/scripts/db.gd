extends Node
## All game tables. Ring grades, prices and first-layer species follow 設計稿/20261213-1.jpeg.
const START_MONEY := 50
const RINGS := [
	{name = "白環", a = "#e9f4ff", b = "#b9d8f5", e = "#ffffff", fx = {gain = 0.95}, mult = 1.0, desc = "第一層近海區的生物所凝成的魚環，光色潔白，是所有作業員的起點。"},
	{name = "黃環", a = "#ffd84a", b = "#ffb01f", e = "#fff3b8", fx = {gain = 0.95}, mult = 1.6, desc = "光色轉暖，環紋開始變得緊密。"},
	{name = "紫環", a = "#a45cff", b = "#6a2df0", e = "#e3c8ff", fx = {gain = 1.05}, mult = 2.4, desc = "深色海水養出的紫光，環內隱約有脈動。"},
	{name = "黑環", a = "#4a4660", b = "#1c1a2b", e = "#b9b4d8", fx = {dark = 0.86, gain = 0.8}, mult = 3.5, desc = "環身吸走周圍的光，只留下一圈冷邊。"},
	{name = "紅環", a = "#ff3b34", b = "#c20f2a", e = "#ffc0a8", fx = {gain = 1.05}, mult = 5.0, desc = "灼熱的赤紅，力氣遠超過一般魚類。"},
	{name = "金環", a = "#ffc637", b = "#ff9a1a", e = "#fff6cf", fx = {sheen = 1.0, gain = 1.05}, mult = 7.0, desc = "金屬光澤沿著環紋緩緩掃過。"},
	{name = "藍金環", a = "#2f7dff", b = "#ffc845", e = "#ffe9a6", fx = {sheen = 0.8, gain = 1.05}, mult = 10.0, desc = "藍與金分據環身，彼此輪轉。"},
	{name = "暗赤橘環", a = "#d6431a", b = "#5e1408", e = "#ff9a4a", fx = {dark = 0.55, gain = 1.0}, mult = 14.0, desc = "像餘燼一樣的暗赤橘色，忽明忽滅。"},
	{name = "綠金環", a = "#2fd07a", b = "#f2c93e", e = "#eaffb8", fx = {sheen = 0.9, gain = 1.0}, mult = 19.0, desc = "翠綠與金光交疊，環紋如鱗。"},
	{name = "幽冥銀環", a = "#b8cbd8", b = "#5f7f95", e = "#f2fbff", fx = {dark = 0.35, sheen = 1.8, gain = 0.85}, mult = 26.0, desc = "光澤轉冷，帶著特殊的氣息。"},
	{name = "蝕紫環", a = "#7a2be0", b = "#d45cff", e = "#f0c4ff", fx = {crack = 1.0, dark = 0.5, gain = 0.95}, mult = 35.0, desc = "裂紋中透出紫光，像聲納被扭曲。"},
	{name = "血金環", a = "#c3122b", b = "#ffbf3a", e = "#ffe2a0", fx = {twist = 1.0, sheen = 0.5, dark = 0.3, gain = 1.05}, mult = 47.0, desc = "紅與金交纏，高壓獵場的標誌。"},
	{name = "極光淵藍環", a = "#0b2fae", b = "#2ff0d0", e = "#a8f4ff", fx = {aurora = 1.0, dark = 0.45, gain = 1.1}, mult = 63.0, desc = "深藍加上流動的光帶，已經接近禁忌層。"},
	{name = "裂隙彩環", a = "#ffffff", b = "#ffffff", e = "#ffffff", fx = {glitch = 1.0, gain = 1.0}, mult = 85.0, desc = "多色錯位閃爍，視覺干擾極強。"},
	{name = "歸墟黑金環", a = "#2a2110", b = "#0a0806", e = "#ffcf5a", fx = {void_k = 1.0, dark = 0.97, gain = 1.0}, mult = 120.0, desc = "吞光的黑底加上細金邊，終局的頂點。"} ]
## stat: 魚環裝備後強化的能力
const STATS := {pull = {name = "力氣", unit = "%", desc = "每次點擊拉得更多"}, guard = {name = "堅守", unit = "%", desc = "魚拉走的力道變小"}, agile = {name = "敏捷", unit = "%", desc = "跑步與行船更快"}, sense = {name = "感應", unit = "%", desc = "魚更快上鉤"}, burst = {name = "爆發", unit = "%", desc = "點擊有機會打出三倍力"}}
const FISH := {
	shrimp = {name = "白蝦", str = 0.62, price = 7, d = [4, 90], w = 34, len = [12, 23], show = 0.62, stat = "agile", sv = 5.0, ring = 1, layer = 1, dish = "鹽烤白蝦", desc = "群居在淺水沙地，力氣小，適合練習拉竿。", tint = "#cfe6ff"},
	mackerel = {name = "鯖魚", str = 0.95, price = 11, d = [15, 200], w = 32, len = [24, 48], show = 0.95, stat = "pull", sv = 7.0, ring = 1, layer = 1, dish = "味噌鯖魚", desc = "背上有虎斑，成群快速游動，咬鉤後會左右衝刺。", tint = "#7fd0e8"},
	crab = {name = "岩蟹", str = 1.25, price = 17, d = [6, 70], w = 20, len = [10, 19], show = 0.72, stat = "guard", sv = 8.0, ring = 1, layer = 1, dish = "岩蟹湯", desc = "緊抓礁石不放，拉起來很沉，靠近東側礁岩較多。", tint = "#ffb48a"},
	flounder = {name = "比目魚", str = 1.5, price = 24, d = [40, 200], w = 17, len = [32, 66], show = 1.0, stat = "sense", sv = 9.0, ring = 1, layer = 1, dish = "香煎比目魚", desc = "兩眼同側，貼著海底埋伏，起竿時會用身體壓水。", tint = "#d8c49a"},
	bream = {name = "帶刺紅鯛", str = 2.05, price = 42, d = [90, 200], w = 10, len = [38, 82], show = 1.0, stat = "burst", sv = 6.0, ring = 1, layer = 1, dish = "紅鯛鍋", desc = "第一層力氣最大的魚，背鰭硬刺根根豎起。", tint = "#ff9a86"} }
const FISH_ORDER := ["shrimp", "mackerel", "crab", "flounder", "bream"]
const RODS := [
	{name = "竹製魚竿", price = 30, power = 1.0, desc = "商人的入門竿，竹節清楚，手感實在。"}, {name = "玻纖魚竿", price = 180, power = 1.35, desc = "竿身有彈性，能吃住魚的衝刺。"},
	{name = "碳纖魚竿", price = 520, power = 1.8, desc = "又輕又硬，每一下都拉得更遠。"}, {name = "深淵重竿", price = 1400, power = 2.5, desc = "為更深的海層準備的重型竿，金環導眼。"} ]
const BOATS := [
	{name = "小木船", price = 20, speed = 6.5, half = 1.75, model = "boat1", seat = Vector3(0, -0.03, 0.9), stand = Vector3(0, -0.24, 0.25), desc = "六片木板拼成的小船，撐得住近海的浪。"},
	{name = "馬達艇", price = 380, speed = 10.5, half = 2.3, model = "boat2", seat = Vector3(0, 0.12, 0.42), stand = Vector3(0, -0.22, -1.2), desc = "裝上船外機，往返漁場快很多。"},
	{name = "深海作業船", price = 1600, speed = 13.5, half = 3.3, model = "boat3", seat = Vector3(0, -0.17, 0.35), stand = Vector3(0, -0.17, 1.5), desc = "有駕駛艙與絞盤的作業船，能穩穩停在外海。"} ]
const GEAR := [{id = "mask", name = "潛水鏡", price = 90, desc = "戴上後能看見水面下的魚影，靠近魚影下竿更容易上鉤。"}]
const EQUIP_MAX := 5
static func ring_label(r: Dictionary) -> String: return "%s%s" % [Db.FISH[r.sp].name, Db.RINGS[r.g - 1].name]
static func ring_value(r: Dictionary) -> float: return Db.FISH[r.sp].sv * r.q * Db.RINGS[r.g - 1].mult
static func ring_price(r: Dictionary) -> int: return int(round(Db.FISH[r.sp].price * 1.3 * r.q * Db.RINGS[r.g - 1].mult))
static func fish_price(f: Dictionary) -> int: return int(round(Db.FISH[f.sp].price * f.q))
