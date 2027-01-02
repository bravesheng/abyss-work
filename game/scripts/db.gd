extends Node
## All game tables. The sheets in 設計稿/ are 深淵作業設計稿.jpeg (ring grades, prices, first layer), 2 and 3 (layer 2, ten boats, ten submarines, stars, levels), 4 (ring levels, 渡劫, 渡劫果) and 5 (layer 3, 黑環 LV 45, 紅環 LV 100, hearts, 垃圾, 寶箱, the house, night mutations). The two photos after that are 1.4.0: layer 4, 獵魚公會, 重生, 水族館, dearer and better tools, houses to choose from, 渡劫 for stars, strays from other layers. 1.6.0 is IMG_7820 and IMG_7821: layer 5, organs, 海上商人, 保險箱, 壽司店 and friends.
const START_MONEY := 50
const RINGS := [
	{name = "白環", a = "#e9f4ff", b = "#b9d8f5", e = "#ffffff", fx = {gain = 0.95}, mult = 1.0, desc = "第一層近海區的生物所凝成的魚環，光色潔白，是所有作業員的起點。"},
	{name = "黃環", a = "#fff04a", b = "#f4d400", e = "#fffbd0", fx = {gain = 0.92}, mult = 1.6, desc = "光色轉暖，環紋開始變得緊密。"},
	{name = "紫環", a = "#9a62ff", b = "#5a3cf5", e = "#ddd0ff", fx = {gain = 1.0}, mult = 2.4, desc = "深色海水養出的紫光，環內隱約有脈動。"},
	{name = "黑環", a = "#4a4660", b = "#1c1a2b", e = "#b9b4d8", fx = {dark = 0.86, gain = 0.8}, mult = 3.5, desc = "環身吸走周圍的光，只留下一圈冷邊。"},
	{name = "紅環", a = "#ff3b34", b = "#c20f2a", e = "#ffc0a8", fx = {gain = 1.05}, mult = 5.0, desc = "灼熱的赤紅，力氣遠超過一般魚類。"},
	{name = "金環", a = "#c97a10", b = "#7a3d06", e = "#ffe08a", fx = {metal = 1.0, sheen = 1.2, dark = 0.94, gain = 1.0}, mult = 7.0, desc = "實心的金屬環，一片片切面輪流反光，邊緣是雙層金線。"},
	{name = "藍金環", a = "#2f7dff", b = "#ffc845", e = "#ffe9a6", fx = {sheen = 0.8, gain = 1.05}, mult = 10.0, desc = "藍與金分據環身，彼此輪轉。"},
	{name = "暗赤橘環", a = "#d6431a", b = "#5e1408", e = "#ff9a4a", fx = {dark = 0.55, gain = 1.0}, mult = 14.0, desc = "像餘燼一樣的暗赤橘色，忽明忽滅。"},
	{name = "綠金環", a = "#2fd07a", b = "#f2c93e", e = "#eaffb8", fx = {sheen = 0.9, gain = 1.0}, mult = 19.0, desc = "翠綠與金光交疊，環紋如鱗。"},
	{name = "幽冥銀環", a = "#b8cbd8", b = "#5f7f95", e = "#f2fbff", fx = {dark = 0.35, sheen = 1.8, gain = 0.85}, mult = 26.0, desc = "光澤轉冷，帶著特殊的氣息。"},
	{name = "蝕紫環", a = "#3a0a4e", b = "#ff35d2", e = "#ff8ae6", fx = {crack = 1.0, broken = 1.0, dark = 0.96, gain = 1.0}, mult = 35.0, desc = "環身已經被蝕成黑色的碎片，裂紋中透出桃紫光，像聲納被扭曲。"},
	{name = "血金環", a = "#c3122b", b = "#ffbf3a", e = "#ffe2a0", fx = {twist = 1.0, sheen = 0.5, dark = 0.3, gain = 1.05}, mult = 47.0, desc = "紅與金交纏，高壓獵場的標誌。"},
	{name = "極光淵藍環", a = "#0b2fae", b = "#2ff0d0", e = "#a8f4ff", fx = {aurora = 1.0, dark = 0.45, gain = 1.1}, mult = 63.0, desc = "深藍加上流動的光帶，已經接近禁忌層。"},
	{name = "裂隙彩環", a = "#ffffff", b = "#ffffff", e = "#ffffff", fx = {glitch = 1.0, gain = 1.0}, mult = 85.0, desc = "多色錯位閃爍，視覺干擾極強。"},
	{name = "歸墟黑金環", a = "#2a2110", b = "#0a0806", e = "#ffcf5a", fx = {void_k = 1.0, dark = 0.97, gain = 1.0}, mult = 120.0, desc = "吞光的黑底加上細金邊，終局的頂點。"} ]
## stat: 魚環裝備後強化的能力
const STATS := {pull = {name = "力氣", unit = "%", desc = "每次點擊拉得更多"}, guard = {name = "堅守", unit = "%", desc = "魚拉走的力道變小"}, agile = {name = "敏捷", unit = "%", desc = "跑步與行船更快"}, sense = {name = "感應", unit = "%", desc = "魚更快上鉤"}, burst = {name = "爆發", unit = "%", desc = "點擊有機會打出三倍力"}}
## going far and diving deep reach the same layer, so both use one name
const LAYERS := [{name = "第一層　近海區", short = "近海區", a = 0.0, b = 200.0, r = 430.0}, {name = "第二層　暮色棚緣", short = "暮色棚緣", a = 200.0, b = 1000.0, r = 1500.0}, {name = "第三層　溺流黑潮", short = "溺流黑潮", a = 1000.0, b = 1800.0, r = 2300.0}, {name = "第四層　死音盲區", short = "死音盲區", a = 1800.0, b = 3200.0, r = 3700.0}, {name = "第五層　沉鐘海溝", short = "沉鐘海溝", a = 3200.0, b = 4200.0, r = 4800.0}]
## d: depth range. swim: mid = open water, floor = stays on the sea bed. show: length in metres on screen
const FISH := {
	shrimp = {name = "白蝦", str = 0.62, price = 9, d = [4, 90], w = 34, len = [12, 23], show = 0.62, stat = "agile", sv = 5.0, ring = 1, layer = 1, dish = "鹽烤白蝦", desc = "群居在淺水沙地，力氣小，適合練習拉竿。", tint = "#cfe6ff", swim = "floor", v = 0.9},
	mackerel = {name = "鯖魚", str = 0.95, price = 15, d = [15, 200], w = 32, len = [24, 48], show = 0.95, stat = "pull", sv = 7.0, ring = 1, layer = 1, dish = "味噌鯖魚", desc = "背上有虎斑，成群快速游動，咬鉤後會左右衝刺。", tint = "#7fd0e8", swim = "mid", v = 2.6, school = 5},
	crab = {name = "岩蟹", str = 1.25, price = 22, d = [6, 70], w = 20, len = [10, 19], show = 0.72, stat = "guard", sv = 8.0, ring = 1, layer = 1, dish = "岩蟹湯", desc = "緊抓礁石不放，拉起來很沉，靠近東側礁岩較多。", tint = "#ffb48a", swim = "floor", v = 0.35},
	flounder = {name = "比目魚", str = 1.5, price = 32, d = [40, 200], w = 17, len = [32, 66], show = 1.0, stat = "sense", sv = 9.0, ring = 1, layer = 1, dish = "香煎比目魚", desc = "兩眼同側，貼著海底埋伏，起竿時會用身體壓水。", tint = "#d8c49a", swim = "floor", v = 0.6},
	bream = {name = "帶刺紅鯛", str = 2.05, price = 55, d = [90, 200], w = 10, len = [38, 82], show = 1.0, stat = "burst", sv = 6.0, ring = 1, layer = 1, dish = "紅鯛鍋", desc = "第一層力氣最大的魚，背鰭硬刺根根豎起。", tint = "#ff9a86", swim = "mid", v = 1.5},
	jack = {name = "外海竹筴魚", str = 2.3, price = 80, d = [200, 480], w = 30, len = [34, 62], show = 1.05, stat = "agile", sv = 7.0, ring = 2, layer = 2, dish = "炸竹筴魚", desc = "側線上一排硬鱗像鋸齒，成群守在大陸棚的邊緣。", tint = "#ffe08a", swim = "mid", v = 3.0, school = 5},
	angler = {name = "黑口鮟鱇幼體", str = 2.5, price = 100, d = [300, 700], w = 22, len = [12, 26], show = 0.95, stat = "sense", sv = 10.0, ring = 2, layer = 2, dish = "鮟鱇肝湯", desc = "還沒長大就有整口長牙。黑暗裡先看到的，永遠是那盞小燈。", tint = "#c79a78", swim = "mid", v = 0.7, glow = 2.6},
	glass = {name = "玻璃魷魚", str = 2.7, price = 125, d = [230, 600], w = 20, len = [28, 64], show = 1.2, stat = "burst", sv = 6.5, ring = 2, layer = 2, dish = "透抽刺身", desc = "身體像吹出來的玻璃，內臟浮在半空中，照到燈才看得見。", tint = "#bdf2ff", swim = "mid", v = 1.6, glow = 2.0, see = 1.0},
	slope = {name = "斜坡帶鯛", str = 3.0, price = 150, d = [240, 560], w = 17, len = [42, 88], show = 1.2, stat = "pull", sv = 9.0, ring = 2, layer = 2, dish = "帶鯛鹽釜燒", desc = "沿著海底斜坡巡游，身上的深色橫帶像一道道刻度。", tint = "#ffcf7a", swim = "mid", v = 1.8},
	grouper = {name = "沉木石斑", str = 3.5, price = 195, d = [380, 850], w = 12, len = [70, 160], show = 1.75, stat = "guard", sv = 11.0, ring = 2, layer = 2, dish = "清蒸石斑", desc = "長年守著沉船，連皮膚都長成木頭的紋路，不動的時候沒人認得出來。", tint = "#d8a46a", swim = "mid", v = 0.9},
	eel = {name = "白化盲鰻", str = 3.9, price = 270, d = [480, 1000], w = 9, len = [80, 190], show = 1.8, stat = "guard", sv = 12.0, ring = 3, layer = 2, dish = "蒲燒白鰻", desc = "沒有眼睛的位置，還留著眼皮的皺褶。牠總是知道你在哪裡。", tint = "#e8c8ff", swim = "mid", v = 1.4},
	lantern = {name = "燈籠帶魚", str = 4.3, price = 340, d = [420, 950], w = 8, len = [90, 210], show = 2.2, stat = "sense", sv = 13.0, ring = 3, layer = 2, dish = "帶魚米粉", desc = "提著一盞燈籠的帶魚。燈一亮一滅，像是有人在前面帶路。", tint = "#c9a8ff", swim = "mid", v = 1.3, glow = 3.4, light = "#ff9a3c"},
	cuttle = {name = "複眼烏賊", str = 4.8, price = 430, d = [560, 1000], w = 6, len = [45, 120], show = 1.55, stat = "burst", sv = 8.5, ring = 3, layer = 2, dish = "墨汁燉飯", desc = "幾百隻眼睛同時看著你。噴出的墨汁不會散開，會慢慢拼成一張人臉。", tint = "#d98aff", swim = "mid", v = 1.7, glow = 1.5},
	mimic = {name = "擬態章魚", str = 5.2, price = 530, d = [620, 1000], w = 5, len = [60, 150], show = 1.5, stat = "agile", sv = 12.0, ring = 3, layer = 2, dish = "章魚燒", desc = "平常是海底的一塊石頭。數一數石頭的數量，每次都不一樣。", tint = "#b48aff", swim = "floor", v = 1.2, glow = 2.0},
	diver = {name = "蒼白潛水員魚", str = 6.2, price = 770, d = [750, 1000], w = 2.4, len = [170, 230], show = 2.4, stat = "pull", sv = 14.0, ring = 3, layer = 2, dish = "無名湯", desc = "作業員之間流傳的怪談：深處有一個還在工作的潛水員，背對牠的時候，牠會靠近。", tint = "#d8ccff", swim = "mid", v = 0.8, glow = 3.0},
	dragon = {name = "黑龍魚", str = 6.4, price = 1200, d = [1000, 1350], w = 26, len = [38, 82], show = 1.9, stat = "agile", sv = 13.0, ring = 4, layer = 3, dish = "黑龍魚乾", desc = "黑得連燈光都會被吸進去。側腹一排藍點，下巴掛著一盞燈，紅色的那顆只有牠自己看得見。", tint = "#8fb8ff", swim = "mid", v = 1.8, glow = 3.0},
	viper = {name = "太平洋蝰魚", str = 6.7, price = 1500, d = [1000, 1450], w = 21, len = [22, 46], show = 1.55, stat = "pull", sv = 14.0, ring = 4, layer = 3, dish = "蝰魚一夜干", desc = "牙齒長到閉不上嘴，只好彎到眼睛前面。咬住的東西，牠自己也放不開。", tint = "#8ff0ff", swim = "mid", v = 2.4, glow = 2.8},
	isopod = {name = "大王具足蟲", str = 7.0, price = 1800, d = [1000, 1500], w = 17, len = [26, 52], show = 1.25, stat = "guard", sv = 15.0, ring = 4, layer = 3, dish = "鹽焗具足蟲", desc = "可以好幾年不吃東西的海底清道夫。一直不動的時候，通常是在等你先動。", tint = "#d8ccf0", swim = "floor", v = 0.5, glow = 1.2},
	seadevil = {name = "黑角鮟鱇", str = 7.4, price = 2300, d = [1100, 1600], w = 11, len = [12, 34], show = 1.7, stat = "sense", sv = 15.0, ring = 4, layer = 3, dish = "黑角鮟鱇鍋", desc = "額頭長出一隻黑角，角尖是整片黑潮裡最亮的東西。先看見光，再看見牙。", tint = "#b8a8ff", swim = "mid", v = 0.7, glow = 3.6, light = "#9fe8ff"},
	mermaid = {name = "美人魚", str = 8.0, price = 3500, d = [1200, 1700], w = 3.6, len = [150, 215], show = 2.6, stat = "burst", sv = 10.0, ring = 4, layer = 3, dish = "不該煮的湯", desc = "遠看像人，近看才發現不是。離開水之後，牠會一直撕扯自己，直到你把牠收起來。", tint = "#a8f0e0", swim = "mid", v = 1.5, glow = 1.6},
	ghost = {name = "鬼鯊", str = 8.4, price = 4400, d = [1250, 1750], w = 8, len = [80, 160], show = 2.2, stat = "sense", sv = 16.0, ring = 5, layer = 3, dish = "鬼鯊魚翅羹", desc = "全身像用線縫起來的面具。背上的毒棘會自己轉向，對著光的方向。", tint = "#ffb8c0", swim = "mid", v = 2.0, glow = 2.4},
	coela = {name = "腔棘魚", str = 8.8, price = 5500, d = [1300, 1800], w = 6.5, len = [110, 200], show = 2.4, stat = "guard", sv = 17.0, ring = 5, layer = 3, dish = "活化石醬燒", desc = "四億年來都長這樣，沒有改過。牠看過比這片海更老的東西。", tint = "#ff9a86", swim = "mid", v = 1.1, glow = 1.0},
	gulper = {name = "深海大吞噬鰻", str = 9.2, price = 6800, d = [1450, 1800], w = 5, len = [90, 190], show = 2.7, stat = "pull", sv = 18.0, ring = 5, layer = 3, dish = "吞噬鰻蒲燒", desc = "身體只是用來掛住那張嘴的。張開的時候，連魚竿的影子都會被吞進去。", tint = "#ff7a86", swim = "mid", v = 1.3, glow = 2.6},
	echo = {name = "複聲腔鰻", str = 10.0, price = 18000, d = [1500, 1800], w = 1.0, len = [420, 640], show = 3.6, stat = "burst", sv = 13.0, ring = 5, layer = 3, dish = "沉默的湯", desc = "第一個魔王。牠用偷來的聲音學人喊救命，把好心的人引到水邊。胸前每一張臉，都是一個回答過牠的人。", tint = "#ff5a5a", swim = "mid", v = 1.6, glow = 2.6, boss = 3},
	bones = {name = "紅潮燈籠骸", str = 9.6, price = 11500, d = [1550, 1800], w = 1.7, len = [200, 330], show = 2.9, stat = "pull", sv = 20.0, ring = 5, layer = 3, dish = "骨頭高湯", desc = "只剩骨頭，還在游。胸腔裡的心臟是一盞燈籠，燈還亮著，牠就不會停。", tint = "#ff6a3a", swim = "mid", v = 1.2, glow = 3.2, light = "#ff4a24"},
	swallower = {name = "黑叉齒魚", str = 10.6, price = 13000, d = [1800, 2500], w = 22, len = [60, 130], show = 2.2, stat = "guard", sv = 19.0, ring = 6, layer = 4, dish = "叉齒魚燉肉", desc = "能吞下比自己還大的東西。肚皮撐得半透明，看得見裡面那條，有時候還會動一下。", tint = "#ffcf7a", swim = "mid", v = 1.4, glow = 1.2},
	eyeel = {name = "深海眼蝰鰻", str = 11.0, price = 16000, d = [1800, 2750], w = 17, len = [120, 240], show = 2.7, stat = "sense", sv = 20.0, ring = 6, layer = 4, dish = "不看牠的湯", desc = "整張臉就是一顆眼睛，沒有嘴巴。沒有人知道牠怎麼吃東西，只知道牠一直在看。", tint = "#ffd98a", swim = "mid", v = 1.5, glow = 1.7},
	urchin = {name = "巨型海膽", str = 11.3, price = 19000, d = [1900, 3200], w = 13, len = [60, 150], show = 1.75, stat = "guard", sv = 21.0, ring = 6, layer = 4, dish = "血紅海膽飯", desc = "血紅色的，比臉盆還大。每一根刺都會慢慢轉過來，指著最近的東西。", tint = "#ff5a5a", swim = "floor", v = 0.22, glow = 0.8},
	barrel = {name = "太平洋桶眼魚", str = 11.8, price = 23000, d = [2000, 3050], w = 10, len = [40, 90], show = 2.0, stat = "burst", sv = 14.0, ring = 6, layer = 4, dish = "桶眼魚茶碗蒸", desc = "頭是透明的，綠色的眼睛裝在裡面，永遠往上看。看起來像眼睛的那兩個洞，其實是鼻子。", tint = "#8affc0", swim = "mid", v = 0.8, glow = 1.3, light = "#7dffb0"},
	sail = {name = "深海旗魚", str = 12.4, price = 31000, d = [2250, 3200], w = 7, len = [220, 380], show = 3.3, stat = "agile", sv = 21.0, ring = 7, layer = 4, dish = "旗魚排", desc = "頭已經是骨頭了，還在游。背鰭像沉船的破帆，上面那些臉，都是以前追過牠的人。", tint = "#7fa8ff", swim = "mid", v = 3.6, glow = 1.4},
	pelican = {name = "寬咽魚", str = 12.9, price = 38000, d = [2350, 3200], w = 5.5, len = [100, 220], show = 3.0, stat = "pull", sv = 23.0, ring = 7, layer = 4, dish = "寬咽魚皮凍", desc = "嘴巴張開像一把傘。裡面看著你的那些眼睛，不是牠的。朝著牠們游過去的，都沒有再出來。", tint = "#8fb8ff", swim = "mid", v = 1.2, glow = 3.2, light = "#ffe0a0"},
	loosejaw = {name = "黑柔骨魚", str = 13.4, price = 46000, d = [2500, 3200], w = 4.5, len = [60, 140], show = 2.5, stat = "burst", sv = 16.0, ring = 7, layer = 4, dish = "柔骨魚酥", desc = "下巴只剩幾條筋掛著，可以整個甩出去再收回來。身體是縫起來的，沒有人知道是誰縫的。", tint = "#8fa8ff", swim = "mid", v = 2.0, glow = 3.0, light = "#ff3a3a"},
	scope = {name = "望遠鏡魚", str = 14.0, price = 56000, d = [2700, 3200], w = 3.4, len = [80, 190], show = 2.7, stat = "sense", sv = 24.0, ring = 7, layer = 4, dish = "望遠鏡魚刺身", desc = "兩隻眼睛伸得長長的，在你看見牠之前，牠已經看了你很久。餓得皮都一片片掉下來，卻一直在笑。", tint = "#cfe2ff", swim = "mid", v = 1.7, glow = 2.4},
	ares = {name = "戰神魚", str = 15.0, price = 72000, d = [3200, 3700], w = 17, len = [180, 340], show = 3.0, stat = "guard", sv = 26.0, ring = 8, layer = 5, dish = "戰神骨湯", desc = "全身披著鐵鏽色的骨甲，每一道刻痕都是一場沒有人看過的仗。牠不逃，也不退。", tint = "#ff9a5a", swim = "mid", v = 1.6, glow = 3.0},
	lizard = {name = "深海狗母魚", str = 15.7, price = 86000, d = [3200, 3850], w = 18, len = [50, 95], show = 2.7, stat = "pull", sv = 26.0, ring = 8, layer = 5, dish = "狗母魚丸", desc = "嘴巴裂到眼睛後面，連舌頭上都長滿倒鉤的牙。牠用鰭撐在海底，一動也不動地等。", tint = "#ffa070", swim = "floor", v = 0.7, glow = 1.6},
	tubeworm = {name = "巨型管蟲共生體", str = 16.4, price = 104000, d = [3250, 4200], w = 13, len = [150, 320], show = 2.7, stat = "sense", sv = 27.0, ring = 8, layer = 5, dish = "涼拌管蟲", desc = "幾十隻管蟲長成同一個身體，共用一個心跳。靠近的時候，所有的管口會一起轉過來。", tint = "#ff8a6a", swim = "floor", v = 0.05, glow = 3.0, light = "#ff7a3a"},
	clapper = {name = "鐘舌鰻", str = 17.2, price = 128000, d = [3250, 4100], w = 14, len = [300, 560], show = 3.5, stat = "burst", sv = 18.0, ring = 8, layer = 5, dish = "鐘舌鰻蒲燒", desc = "頭是一顆鐘舌。牠每敲一次船底，遠處就會有一座鐘跟著回答。", tint = "#ffb07a", swim = "mid", v = 1.7, glow = 3.0},
	voice = {name = "借音鰩", str = 18.2, price = 165000, d = [3380, 4200], w = 7.5, len = [140, 260], show = 3.1, stat = "sense", sv = 29.0, ring = 9, layer = 5, dish = "鰩翅凍", desc = "背上的臉不會說話，聲音都是借來的。有時候是女人的尖笑，有時候是小丑。", tint = "#9affc0", swim = "mid", v = 1.5, flat = true},
	anchor = {name = "綠鏽聽錨", str = 19.0, price = 200000, d = [3550, 4200], w = 6, len = [180, 330], show = 3.3, stat = "guard", sv = 30.0, ring = 9, layer = 5, dish = "鐵鏽魟魚片", desc = "和沉船的錨長在一起的魟魚。背上兩排耳朵，聽得到船上的人在說什麼。", tint = "#8fe8b0", swim = "mid", v = 1.0, glow = 2.4, flat = true},
	warden = {name = "沉鐘守墓魚", str = 21.0, price = 680000, d = [3800, 4200], w = 0.9, len = [900, 1500], show = 4.3, stat = "pull", sv = 34.0, ring = 9, layer = 5, dish = "守墓人的湯", desc = "第五層的大魔王。戴著一口沉到海底的鐘，守著所有沒有回家的船。抓到牠之後，海會把寶箱裝在棺材裡還給你。", tint = "#b8ffd0", swim = "mid", v = 1.1, glow = 3.0, light = "#8affc0", boss = 4},
	tremor = {name = "餘震盲鰻", str = 20.0, price = 245000, d = [3750, 4200], w = 4, len = [200, 420], show = 3.4, stat = "agile", sv = 28.0, ring = 9, layer = 5, dish = "餘震鰻粥", desc = "沒有眼睛，身上一圈一圈都是鐘聲留下來的震紋。鐘已經停了，牠還在抖。", tint = "#a8ffc8", swim = "mid", v = 1.9, glow = 2.6} }
const FISH_ORDER := ["shrimp", "mackerel", "crab", "flounder", "bream", "jack", "angler", "glass", "slope", "grouper", "eel", "lantern", "cuttle", "mimic", "diver", "dragon", "viper", "isopod", "seadevil", "mermaid", "ghost", "coela", "gulper", "echo", "bones", "swallower", "eyeel", "urchin", "barrel", "sail", "pelican", "loosejaw", "scope", "ares", "lizard", "tubeworm", "clapper", "voice", "anchor", "warden", "tremor"]
const RODS := [
	{name = "竹製魚竿", price = 30, power = 1.0, desc = "商人的入門竿，竹節清楚，手感實在。"}, {name = "玻纖魚竿", price = 260, power = 1.35, desc = "竿身有彈性，能吃住魚的衝刺。"},
	{name = "碳纖魚竿", price = 900, power = 1.8, desc = "又輕又硬，每一下都拉得更遠。"}, {name = "深淵重竿", price = 2600, power = 2.5, desc = "為更深的海層準備的重型竿，金環導眼。"},
	{name = "鯨骨重竿", price = 9500, power = 3.3, desc = "竿身磨自沉到海底的鯨骨，冰冷，而且從來不會斷。"}, {name = "黑潮磁力竿", price = 30000, power = 4.3, desc = "線會自己往深處走，青色的光圈一亮，就是有東西靠近了。"},
	{name = "血鋼魚竿", price = 92000, power = 5.6, desc = "暗紅色的鋼，握久了會覺得它也有脈搏。"}, {name = "鎏金王竿", price = 270000, power = 7.3, desc = "整支鍍金，拉得動比船還重的東西。"},
	{name = "藍金雷竿", price = 880000, power = 9.5, desc = "藍色的雷纏在竿身上，魚還沒咬，水就先發抖。"}, {name = "歸墟之竿", price = 3200000, power = 12.5, desc = "黑得看不出形狀，只有金線一圈圈往下繞，像在指路。"} ]
## range: distance from the island this hull handles at full speed; beyond it the boat only gets slower
## stand: working spot while fishing (x is mirrored towards the fish), up: waterline to model origin
const BOATS := [
	{name = "小木船", price = 20, speed = 6.5, range = 260.0, half = 1.75, beam = 0.71, up = 0.17, model = "boat1", seat = Vector3(0, -0.03, 0.9), stand = Vector3(0, -0.24, 0.25), desc = "六片木板拼成的小船，撐得住近海的浪。"},
	{name = "馬達艇", price = 600, speed = 10.5, range = 430.0, half = 2.3, beam = 0.875, up = 0.20, model = "boat2", seat = Vector3(0, 0.12, 0.42), stand = Vector3(0, -0.22, -1.2), desc = "裝上船外機，往返漁場快很多。"},
	{name = "深海作業船", price = 2800, speed = 13.5, range = 620.0, half = 3.3, beam = 1.25, up = 0.30, model = "boat3", seat = Vector3(0, -0.17, 0.35), stand = Vector3(0.55, -0.17, 1.6), desc = "有駕駛艙與絞盤的作業船，能穩穩停在外海。"},
	{name = "巡釣艇", price = 6000, speed = 15.5, range = 760.0, half = 3.8, beam = 1.3, up = 0.34, model = "boat4", seat = Vector3(0, 1.13, -0.80), stand = Vector3(0.80, -0.14, 2.35), desc = "站在飛橋上開船，視野最好，兩側伸出長長的釣竿架。"},
	{name = "雙體探勘船", price = 11000, speed = 17.5, range = 900.0, half = 4.3, beam = 0.30, up = 0.36, model = "boat5", seat = Vector3(0, 1.42, -0.1), stand = Vector3(1.30, 0.10, 0.9), desc = "兩個船身並排，浪再大也不太搖，屋頂鋪滿太陽能板。"},
	{name = "拖網作業船", price = 18000, speed = 19.0, range = 1040.0, half = 4.7, beam = 1.6, up = 0.46, model = "boat6", seat = Vector3(0, 2.28, -2.3), stand = Vector3(1.15, -0.20, 1.75), desc = "綠色船身的老牌漁船，船尾門架可以吊起整張網。"},
	{name = "遠洋延繩船", price = 30000, speed = 21.0, range = 1180.0, half = 5.4, beam = 1.7, up = 0.50, model = "boat7", seat = Vector3(0.5, 2.32, -1.35), stand = Vector3(1.30, -0.22, 3.5), desc = "兩排集魚燈整夜亮著，從很遠的地方就看得到。"},
	{name = "海洋研究船", price = 48000, speed = 23.0, range = 1320.0, half = 6.0, beam = 1.85, up = 0.54, model = "boat8", seat = Vector3(0.5, 3.42, -2.1), stand = Vector3(1.40, -0.22, 2.6), desc = "雷達、吊臂和無人探測器都帶齊了。"},
	{name = "破冰探險船", price = 78000, speed = 25.0, range = 1450.0, half = 6.7, beam = 2.1, up = 0.62, model = "boat9", seat = Vector3(0.9, 3.54, -2.1), stand = Vector3(1.60, -0.26, 2.6), desc = "厚重的紅色船首，能推開擋在前面的任何東西。"},
	{name = "深淵母艦", price = 130000, speed = 28.0, range = 1700.0, half = 7.5, beam = 2.35, up = 0.68, model = "boat10", seat = Vector3(0, 3.52, -2.6), stand = Vector3(1.80, -0.28, 1.2), desc = "黑色船身鑲著金邊，船尾吊著自己的潛水艇。"},
	{name = "破霧靜音艦", price = 420000, speed = 30.0, range = 2500.0, half = 7.7, beam = 2.25, up = 0.66, model = "boat11", seat = Vector3(0, 3.42, -0.7), stand = Vector3(1.75, -0.28, 2.4), desc = "開起來幾乎沒有聲音。船頭兩盞大霧燈，專門用來走進看不見的海。"},
	{name = "鎏金獵鯨艦", price = 1400000, speed = 33.0, range = 3300.0, half = 7.8, beam = 2.3, up = 0.68, model = "boat12", seat = Vector3(0, 3.60, -1.8), stand = Vector3(1.85, -0.28, 2.6), desc = "暗紅船身包著金邊，船頭那門巨大的魚叉砲，連魔王都會繞路。"},
	{name = "歸墟方舟", price = 4600000, speed = 36.0, range = 4900.0, half = 7.9, beam = 2.45, up = 0.72, model = "boat13", seat = Vector3(0, 3.68, -2.4), stand = Vector3(1.95, -0.30, 2.2), desc = "黑金色的方舟，帆會自己發光。整張海圖沒有它到不了的地方。"} ]
## 潛水艇: depth = hull limit in metres, power / reach = 機械魚叉
const SUBS := [
	{name = "圓泡一號", price = 3200, depth = 320.0, speed = 7.0, power = 1.9, reach = 20.0, L = 2.7, R = 0.82, dome = 1.04, model = "sub1", desc = "像金魚缸一樣的單人小艇，第一次離開陽光就靠它。"},
	{name = "黃蜂號", price = 5600, depth = 420.0, speed = 8.0, power = 2.2, reach = 21.0, L = 3.1, R = 0.86, dome = 1.0, model = "sub2", desc = "黃黑條紋的靈活小艇，兩側多了浮力艙。"},
	{name = "潛盾號", price = 9200, depth = 540.0, speed = 8.8, power = 2.6, reach = 22.0, L = 3.4, R = 0.92, dome = 0.98, model = "sub3", desc = "外殼加了三道環形肋骨，專門用來對付水壓。"},
	{name = "灰鯨號", price = 15000, depth = 680.0, speed = 10.0, power = 3.0, reach = 24.0, L = 4.0, R = 0.96, dome = 0.98, model = "sub4", desc = "有側鰭和尾舵，游起來像一頭安靜的鯨。"},
	{name = "赤潮號", price = 24000, depth = 820.0, speed = 11.0, power = 3.5, reach = 25.0, L = 4.2, R = 1.0, dome = 0.98, model = "sub5", desc = "四具推進器，能在急流裡停在原地。"},
	{name = "夜光號", price = 37000, depth = 1000.0, speed = 12.5, power = 4.1, reach = 27.0, L = 4.5, R = 1.0, dome = 1.0, model = "sub6", desc = "艇身的冷光條可以騙過會發光的生物，能到第二層的底部。"},
	{name = "白堊號", price = 58000, depth = 1400.0, speed = 13.5, power = 4.8, reach = 28.0, L = 4.9, R = 1.12, dome = 0.98, model = "sub7", desc = "研究單位退役的深潛艇，船殼厚得敲不出聲音。"},
	{name = "雙核號", price = 88000, depth = 2000.0, speed = 14.5, power = 5.6, reach = 30.0, L = 4.6, R = 0.86, dome = 1.02, twin = 0.98, model = "sub8", desc = "兩個耐壓艙並排，就算一邊停電也回得來。"},
	{name = "鋼鯊號", price = 135000, depth = 3500.0, speed = 17.0, power = 6.6, reach = 32.0, L = 5.9, R = 1.10, dome = 0.98, model = "sub9", desc = "速度最快的潛水艇，背鰭切開水流幾乎沒有聲音。"},
	{name = "深淵號", price = 215000, depth = 6000.0, speed = 18.0, power = 8.0, reach = 35.0, L = 6.4, R = 1.24, dome = 1.0, model = "sub10", desc = "為還沒有人到過的海層打造，紫色的光來自艇殼本身。"},
	{name = "沉默號", price = 450000, depth = 7500.0, speed = 19.5, power = 10.0, reach = 38.0, L = 6.6, R = 1.22, dome = 1.0, model = "sub11", desc = "連自己的馬達聲都會吃掉的灰色潛艇，在死音盲區裡最安全。"},
	{name = "血金號", price = 1600000, depth = 9000.0, speed = 21.0, power = 12.5, reach = 41.0, L = 6.8, R = 1.28, dome = 1.0, model = "sub12", desc = "暗紅艇身、金色環肋，魚叉射出去的時候整艘艇都會往後退。"},
	{name = "歸墟號", price = 5200000, depth = 11000.0, speed = 23.0, power = 16.0, reach = 45.0, L = 7.2, R = 1.32, dome = 1.02, model = "sub13", desc = "能一直潛到海的最底下。至於底下還有沒有底，沒有人回來說過。"} ]
const GEAR := [{id = "mask", name = "潛水鏡", price = 120, desc = "水深 1 公尺起就能下潛。戴著也能看見水面下的魚影，靠近魚影下竿更容易上鉤。"}]
const SPEARS := [
	{name = "手持魚叉", price = 180, power = 1.0, reach = 12.0, desc = "木柄魚叉，下潛時按「叉」射出去，繩子另一頭在你手上。"}, {name = "氣壓魚叉槍", price = 1100, power = 1.6, reach = 16.0, desc = "靠壓縮空氣推動，射得更遠、更穩。"},
	{name = "深水魚叉槍", price = 4200, power = 2.4, reach = 20.0, desc = "金色槍身，深水裡也不會變慢。"},
	{name = "鯨骨魚叉槍", price = 15000, power = 3.3, reach = 22.0, desc = "骨白色的槍身，倒刺咬住了就不會鬆開。"}, {name = "電磁魚叉槍", price = 54000, power = 4.4, reach = 24.0, desc = "沒有火藥也沒有空氣，只有一聲很輕的嗡。"},
	{name = "血鋼魚叉槍", price = 180000, power = 5.8, reach = 26.0, desc = "暗紅色的叉頭，看起來永遠沒擦乾淨。"}, {name = "鎏金鯨叉", price = 600000, power = 7.6, reach = 28.0, desc = "古時候獵鯨用的重叉，重新鍍了金。"},
	{name = "藍金雷叉", price = 2400000, power = 10.0, reach = 31.0, desc = "叉到的瞬間會打一道小小的雷。"} ]
## 渡劫果: eaten right before 渡劫. ward = 抗雷, rare = chance that the merchant has some on a given day (the sheet skips number 10; gold sits between black and blue-gold as it does for the rings)
const FRUITS := [
	{name = "灰色渡劫果", c = "#a7adb2", price = 100, ward = 10, rare = 1.0, desc = "像河邊的石頭，咬下去卻是軟的。最基本的一種，商人每天都有。"}, {name = "白色渡劫果", c = "#f6f3ea", price = 220, ward = 15, rare = 0.85, desc = "梨子的形狀，果肉帶一點靜電，舌頭會麻。"},
	{name = "綠色渡劫果", c = "#7ccc3c", price = 480, ward = 23, rare = 0.72, desc = "五瓣的青果，酸得讓人站得更穩。"}, {name = "藍色渡劫果", c = "#3f8dff", price = 1050, ward = 34, rare = 0.60, desc = "水滴形，切開後裡面真的會流動。"},
	{name = "紫色渡劫果", c = "#9a55ff", price = 2300, ward = 51, rare = 0.50, desc = "一整串才算一顆，每一粒都替你擋一點雷。"}, {name = "橘色渡劫果", c = "#ff8a24", price = 5000, ward = 76, rare = 0.42, desc = "厚厚的瓣狀果皮，像穿上一件外套。"},
	{name = "黃色渡劫果", c = "#ffe03a", price = 11000, ward = 114, rare = 0.35, desc = "橫切面是一顆星，雷會沿著稜角滑開。"}, {name = "紅色渡劫果", c = "#ff3f4c", price = 24000, ward = 171, rare = 0.28, desc = "外皮的鱗片會自己豎起來，朝向雷聲的方向。"},
	{name = "黑色渡劫果", c = "#4a4458", price = 53000, ward = 256, rare = 0.22, desc = "滿身尖刺，縫隙裡還有上一次雷劫留下的餘燼。"}, {name = "金色渡劫果", c = "#ffc02a", price = 115000, ward = 384, rare = 0.17, desc = "硬得像寶石，要含著等它慢慢融化。"},
	{name = "藍金渡劫果", c = "#2f7dff", price = 250000, ward = 577, rare = 0.13, desc = "金色的藤把藍色的果實緊緊捆住，鬆開就會放電。"}, {name = "粉藍渡劫果", c = "#a9dcff", price = 560000, ward = 865, rare = 0.10, desc = "雲做的果實。吃下去之後，雷會以為你是自己人。"},
	{name = "全知之眼渡劫果", c = "#29f0d0", price = 1200000, ward = 1297, rare = 0.07, desc = "它看得見下一道雷落在哪裡，眨眼的時候最好不要對上視線。"}, {name = "DNA 渡劫果", c = "#ff4fc3", price = 2700000, ward = 1946, rare = 0.05, desc = "兩股螺旋線條纏成果實的樣子，吃下去的人會暫時改寫自己。"},
	{name = "故障渡劫果", c = "#05d9e8", price = 6000000, ward = 2919, rare = 0.03, desc = "這顆果實沒有正確載入。雷打在它身上時，常常會忘記要打誰。"} ]
## 穿戴等級: yellow 5, purple 15, black 45 and red 100 are given, the rest grows on from there
const RING_LV := [1, 5, 15, 45, 100, 220, 400, 650, 1000, 1400, 1900, 2500, 3200, 4000, 5000]
static func ring_lv(g: int) -> int: return RING_LV[g - 1]
## 提前渡劫: how hard the lightning hits. Grows with the ring and with how many levels are missing
static func storm(g: int, lv: int, st := 0) -> float: var need := ring_lv(g); return 9.0 * pow(1.5, g - 2) * (1.0 + 0.18 * st) * (1.0 + 1.5 * clampf(float(need - lv) / need, 0.0, 1.0))
static func bolts(g: int, lv: int, st := 0) -> int: return mini(9, g + 3 + (1 if (ring_lv(g) - lv) * 2 > ring_lv(g) else 0) + (1 if st > 1 else 0))
static func trial_gain(g: int, lv: int) -> int: return ring_lv(g) + maxi(0, ring_lv(g) - lv) ## 成功: + the ring's level, + the levels that were missing. LV 40 and LV 45 both become 90 with a 黑環
const STAR_LV := [0, 3, 5, 10] ## 帶星的魚環也要渡劫: one star +3 LV, two +5, three +10, whatever the grade
const VETERAN := {2: 10, 3: 20} ## 老玩家: levels granted once for rings owned before 1.2.0
const EQUIP_MAX := 8
const STAR_MAX := 3
## 人物等級 (設計稿 page 4): new item 50, already owned 25, ring grade n = 50 + 100(n-1), every star +50; level n needs 200n
const XP_NEW := 50
const XP_AGAIN := 25
const LV_PULL := 2.0 ## percent 力氣 per level
const LV_DEPTH := 10.0 ## metres of pressure tolerance per level
static func xp_need(lv: int) -> int: return 200 * lv
static func xp_ring(g: int, st: int) -> int: return 50 + 100 * (g - 1) + 50 * st
static func table(kind: String) -> Array: return {rod = RODS, boat = BOATS, sub = SUBS, gear = GEAR, spear = SPEARS, fruit = FRUITS}[kind]
static func layer_of(depth: float) -> int: return 4 if depth >= LAYERS[3].b else (3 if depth >= LAYERS[2].b else (2 if depth >= LAYERS[1].b else (1 if depth >= LAYERS[0].b else 0)))
static func species(depth: float) -> Array: return FISH_ORDER.filter(func(s: String) -> bool: return depth >= FISH[s].d[0] and depth <= FISH[s].d[1])
## 跨級: now and then something from the next colour up or down is on the hook. Only one colour away and no 魔王, so it is never absurd
const CROSS_UP := 0.035
const CROSS_DOWN := 0.06
static func cross(depth: float, up: bool) -> Array:
	var g := species(depth).map(func(s: String) -> int: return FISH[s].ring); if g.is_empty(): return []
	var want: int = g.max() + 1 if up else g.min() - 1; return FISH_ORDER.filter(func(s: String) -> bool: return FISH[s].ring == want and not FISH[s].has("boss"))
static func pick_cross(depth: float) -> String: ## "" most of the time
	var r := randf(); var up := r < CROSS_UP; if r >= CROSS_UP + CROSS_DOWN: return ""
	var a := cross(depth, up); var tot := 0.0; for s: String in a: tot += FISH[s].w
	var q := randf() * tot; for s: String in a: q -= FISH[s].w; if q <= 0.0: return s
	return ""
static func stars(n: int) -> String: return "★".repeat(n)
static func ring_name(g: int, st: int) -> String: return RINGS[g - 1].name + (" " + stars(st) if st > 0 else "")
static func ring_label(r: Dictionary) -> String: return "%s%s" % [Db.FISH[r.sp].name, ring_name(r.g, r.get("st", 0))]
## strength of each grade; stars climb smoothly towards the next one. Price keeps using RINGS.mult
const POWER := [1.0, 2.4, 5.0, 9.0, 15.0, 24.0, 37.0, 55.0, 80.0, 115.0, 160.0, 220.0, 300.0, 400.0, 550.0]
const CAPS := {agile = 100.0, burst = 40.0}
static func grade_mult(g: int, st: int) -> float: var a: float = POWER[g - 1]; var b: float = POWER[g] if g < 15 else a * 1.5; return a * pow(b / a, st / 3.4)
static func ring_value(r: Dictionary) -> float: var n: int = FISH[r.sp].ring - 1; return FISH[r.sp].sv * r.q * grade_mult(r.g, r.get("st", 0)) / POWER[n] * pow(RINGS[n].mult, 0.8)
static func ring_price(r: Dictionary) -> int: return int(round(maxf(Db.FISH[r.sp].price * 1.3 * r.q * Db.RINGS[r.g - 1].mult / RINGS[FISH[r.sp].ring - 1].mult * pow(RINGS[FISH[r.sp].ring - 1].mult, 0.5), r.get("w", 0.0)))) ## w: what went into a merged ring
static func fish_price(f: Dictionary) -> int: return int(round(Db.FISH[f.sp].price * f.q * MUTS[int(f.get("mut", 0))].mult * float(f.get("k", 1.0)))) ## k: what is left of a 美人魚 that tore at herself
## 夜晚變異: every creature taken at night has changed, a few of them a lot
const MUTS := [{name = "", mult = 1.0, w = 0.0, c = "#ffffff"}, {name = "夜光變異", mult = 2.0, w = 0.70, c = "#5dffc8"}, {name = "血眼變異", mult = 3.0, w = 0.23, c = "#ff3a3a"}, {name = "深淵變異", mult = 5.0, w = 0.07, c = "#c44dff"}]
static func roll_mut() -> int: var r := randf(); return 3 if r < MUTS[3].w else (2 if r < MUTS[3].w + MUTS[2].w else 1)
static func mut_tag(m: int) -> String: return "%s ×%d" % [MUTS[m].name, int(MUTS[m].mult)] if m > 0 else ""
## 愛心: 紅級以上的魚有殺傷力
const HP := 5
const DANGER_RING := 5
static func dangerous(sp: String) -> bool: return info(sp).get("ring", 0) >= DANGER_RING
## 材料, 垃圾 and 寶箱
const MATS := {wood = {name = "木材", desc = "漂流木拆出來的木板，曬乾就能用。"}, iron = {name = "鐵片", desc = "壓平的鐵皮，屋頂和鉸鏈都靠它。"}, cloth = {name = "繩布", desc = "洗乾淨的繩子和布料，綁得住整面牆。"}, glass = {name = "玻璃", desc = "磨圓的玻璃，裝上窗戶就看得到海。"}}
const JUNK := {
	drift = {name = "漂流木", w = 24, show = 1.15, mats = {wood = 4}, desc = "泡了很久的木頭，裡面還是硬的。"}, can = {name = "生鏽鐵罐", w = 22, show = 0.6, mats = {iron = 3}, desc = "標籤上的字已經看不出來，罐底還有一點聲音。"},
	bottle = {name = "空瓶子", w = 18, show = 0.7, mats = {glass = 4}, desc = "裡面沒有信。可惜。"}, net = {name = "破漁網", w = 16, show = 1.2, mats = {cloth = 3, wood = 1}, desc = "纏成一團的舊網，拆開來都是好繩子。"},
	boot = {name = "舊雨鞋", w = 14, show = 0.75, mats = {cloth = 3, iron = 1}, desc = "只有左腳。右腳還在更深的地方。"}, tire = {name = "破輪胎", w = 14, show = 1.0, mats = {cloth = 2, iron = 2}, desc = "鉤到的時候，還以為是什麼大魚。"},
	eye = {name = "人眼球", w = 46, layer = 4, show = 0.62, keep = true, mats = {}, desc = "一顆布滿血絲的眼珠子，像玻璃一樣涼。放在哪裡，它最後都會朝著你。"},
	cochlea = {name = "耳蝸", w = 42, layer = 5, show = 0.72, keep = true, organ = true, mats = {}, desc = "捲成螺旋的一小段。貼近耳朵的時候，裡面還聽得到鐘聲。"}, ossicle = {name = "聽小骨", w = 38, layer = 5, show = 0.66, keep = true, organ = true, mats = {}, desc = "三塊連在一起的小骨頭，會自己輕輕地敲。敲的是同一句話。"} }
static func pick_junk(layer: int) -> String: ## layer counts from 1
	var a := JUNK.keys().filter(func(k: String) -> bool: return JUNK[k].get("layer", 1) <= layer); var t := 0.0; for k: String in a: t += JUNK[k].w
	var r := randf() * t; for k: String in a: r -= JUNK[k].w; if r <= 0.0: return k
	return a[0]
const JUNK_RATE := 0.16
const CHEST_RATE := 0.04
const CHESTS := [{name = "木寶箱", money = [80, 220], mats = 5, fruit = 0.10, top = 3, desc = "普通的木箱，扣環已經鬆了。"}, {name = "鑲金寶箱", money = [800, 2200], mats = 9, fruit = 0.22, top = 6, desc = "鑲著金邊，不知道是誰的行李。"}, {name = "黑潮寶箱", money = [5000, 14000], mats = 14, fruit = 0.40, top = 9, desc = "縫隙透著紅光，打開之前最好先想一下。"}, {name = "鉛封寶箱", money = [26000, 70000], mats = 22, fruit = 0.55, top = 12, desc = "用鉛封死的箱子。搖一搖，裡面一點聲音都沒有。"}, {name = "銅鏽寶箱", money = [90000, 240000], mats = 30, fruit = 0.65, top = 14, desc = "長滿綠鏽的箱子，鎖孔裡塞著一小截鐘繩。"}]
const COFFIN := {name = "棺材", desc = "守墓魚走了，輪到你來收。裡面沒有人，只有他們帶不走的東西。"} ## what every 寶箱 looks like for a while after 沉鐘守墓魚 was caught
const COFFIN_SEC := 600.0
## 房子: the first one costs 200 元. Every step after that takes money and what the sea throws back, and adds a heart. Finished houses can be moved into again at any time
const HOUSES := [
	{name = "海邊小屋", price = 200, mats = {}, desc = "用漂流木拼成的小屋，風會從縫裡鑽進來，但是有床。"}, {name = "木造小屋", price = 2500, mats = {wood = 14, cloth = 7, iron = 5}, desc = "藍色木牆、紅色屋頂，門廊剛好放得下一雙濕鞋子。"},
	{name = "石砌兩層屋", price = 15000, mats = {wood = 20, iron = 16, cloth = 11, glass = 11}, desc = "石頭砌的一樓擋得住大浪，二樓的陽臺看得到碼頭。"}, {name = "海景大宅", price = 65000, mats = {wood = 32, iron = 28, cloth = 20, glass = 22}, desc = "多了一座圓塔，晚上每一扇窗都亮著。"},
	{name = "深淵觀測所", price = 240000, mats = {wood = 44, iron = 48, cloth = 30, glass = 38}, desc = "塔頂的望遠鏡不是看星星用的，它一直對著海。"}, {name = "星空玻璃館", price = 900000, mats = {wood = 54, iron = 62, cloth = 40, glass = 80}, desc = "屋頂是一整顆玻璃圓頂，裡面種滿了樹。下雨的時候最好睡。"},
	{name = "深海王宮", price = 3500000, mats = {wood = 80, iron = 95, cloth = 60, glass = 105}, desc = "照著海底某個東西的樣子蓋的。設計圖是誰畫的，沒有人記得。"} ]
## 獵魚公會: jobs from F to SSS. ring = hand over rings, fish = catch that many of one kind, junk = pick up, mut = catch at night
const RANKS := ["F", "E", "D", "C", "B", "A", "S", "SS", "SSS"]
const RANK_C := ["#7d8a92", "#6f8f52", "#3f8494", "#3565ab", "#7148ab", "#c8432f", "#c88a12", "#b36a00", "#1d1a2a"]
const RANK_PAY := [500, 1800, 5500, 16000, 45000, 120000, 320000, 850000, 2400000]
const RANK_UP := 3 ## finished jobs of the highest open rank before the next one opens
const JOBS_MAX := 3
const JOBS := [
	[{kind = "ring", g = 1, n = 2}, {kind = "fish", ring = 1, n = 4}, {kind = "junk", n = 3}, {kind = "fish", ring = 1, n = 5}],
	[{kind = "ring", g = 2, n = 2}, {kind = "fish", ring = 2, n = 4}, {kind = "ring", g = 1, st = 1, n = 1}, {kind = "junk", n = 5}],
	[{kind = "ring", g = 3, n = 2}, {kind = "fish", ring = 3, n = 4}, {kind = "ring", g = 2, st = 1, n = 1}, {kind = "mut", n = 5}],
	[{kind = "ring", g = 4, n = 2}, {kind = "fish", ring = 4, n = 4}, {kind = "ring", g = 3, st = 1, n = 1}, {kind = "mut", n = 8}],
	[{kind = "ring", g = 5, n = 2}, {kind = "fish", ring = 5, n = 4}, {kind = "ring", g = 4, st = 1, n = 1}, {kind = "junk", n = 14}],
	[{kind = "fish", ring = 5, n = 5}, {kind = "ring", g = 6, n = 2}, {kind = "ring", g = 5, st = 1, n = 1}, {kind = "junk", k = "eye", n = 5}],
	[{kind = "fish", ring = 6, n = 5}, {kind = "ring", g = 7, n = 2}, {kind = "ring", g = 6, st = 1, n = 1}, {kind = "junk", k = "eye", n = 9}],
	[{kind = "fish", ring = 7, n = 5}, {kind = "ring", g = 7, st = 1, n = 1}, {kind = "fish", sp = "echo", n = 1}, {kind = "mut", ring = 6, n = 6}, {kind = "fish", ring = 8, n = 4}],
	[{kind = "ring", g = 8, n = 1}, {kind = "fish", sp = "echo", n = 3}, {kind = "fish", ring = 7, n = 9}, {kind = "ring", g = 7, st = 2, n = 1}, {kind = "fish", ring = 9, n = 4}, {kind = "fish", sp = "warden", n = 1}] ]
static func job_text(q: Dictionary) -> String:
	match String(q.kind):
		"ring": return "交出 %d 個%s" % [q.n, ring_name(q.g, q.get("st", 0))]
		"fish": return "抓取%s %d 隻" % [FISH[q.sp].name, q.n]
		"mut": return "晚上抓 %d 隻變異%s" % [q.n, "的魚" if not q.has("ring") else "的%s級魚" % RINGS[q.ring - 1].name.trim_suffix("環")]
	return "撿 %d 個%s" % [q.n, JUNK[q.k].name if q.has("k") else "垃圾"]
## 重生
const REBIRTH_LV := 200 ## the first time. The second takes 250, the third 300 and so on
static func rebirth_lv(turns: int) -> int: return REBIRTH_LV + 50 * turns
## 徽章 for the first three who were ever reborn, given out by the server
const BADGES := ["", "首航清算", "副航清算", "末航清算"]
const BADGE_C := ["#ffffff", "#ffd24a", "#cfe0ea", "#e8a06a"]
## 排行榜: one 轉 counts as 1000 LV
const TURN_LV := 1000
const BOARDS := [["money", "錢"], ["ring", "魚環"], ["lv", "等級"], ["fish", "魚"]]
const PRIZES := [[10000, 50000], [9000, 40000], [8000, 30000]] ## 經驗 and 元 for No.1 to No.3, same as in server/worker.js
## 錢 in English units: 950, 1.25K, 46.5K, 4.6M, 1B, 1T, 1Qa, 1Qi. Cut off, never rounded up, unless it is what somebody still has to earn
const UNITS := ["", "K", "M", "B", "T", "Qa", "Qi"]
static func cash(n: int, up := false) -> String:
	if n < 1000: return str(n)
	var i := 0; var d := 1; while i < 6 and n / d >= 1000: d *= 1000; i += 1
	var w := n / d; var k := d / (100 if w < 10 else (10 if w < 100 else 1)); var q := (n + k - 1) / k if up else n / k; var z := 100 if w < 10 else (10 if w < 100 else 1)
	var t := str(q / z); var r := q % z; if r > 0: t += "." + str(r).pad_zeros(2 if z == 100 else 1).rstrip("0")
	return t + UNITS[i]
## 器官: everything but the eyeballs goes bad in the bag unless it lies in 福馬林
const ROT_SEC := 300.0
const JAR_ROOM := 3
## 海上商人: paid in eyeballs, two of a kind and then a wait of ten minutes or the next merchant. more: how the price grows with every one bought
const EYE_MONEY := 10000 ## what one eyeball counts for when the merchant takes it instead of money
const BUY_MAX := 2
const BUY_WAIT := 600.0
const GOODS := [
	{id = "jar", name = "福馬林封存罐", eyes = 2, desc = "一個罐子放得下 3 個器官，泡在裡面就不會腐爛。撿到器官時會自動放進去。"}, {id = "charm", name = "瞬移符籙", eyes = 3, desc = "在船上嫌太慢的時候用，眨眼就往船頭的方向移動 500～1000 公尺。"},
	{id = "tonic", name = "雙倍經驗", eyes = 4, desc = "喝下後 5 分鐘內，做什麼事得到的經驗都變成兩倍。"}, {id = "belt", name = "魚環容量 +1", eyes = 5, more = 5, desc = "多一個掛魚環的位置，身上可以再裝備一個。每買一次，下一次就要 5 倍的眼珠。"},
	{id = "safe", name = "保險箱", eyes = 3, desc = "重生也帶得走的鐵箱。裡面的錢和魚環不會消失，隨時可以從背包拿出來用。"} ]
const TONIC_SEC := 300.0
const BELT_MAX := 8
const WARP := [500.0, 1000.0]
## 保險箱 level n holds 1000, 5000, 10000, 50000 … 元 and three rings below 紫, 黑, 紅 …
const SAFE_MAX := 14
const SAFE_RINGS := 3
static func safe_money(lv: int) -> int: return (1000 if lv % 2 == 1 else 5000) * int(pow(10.0, (lv - 1) / 2))
static func safe_grade(lv: int) -> int: return lv + 1 ## the best colour that fits
static func safe_cost(lv: int) -> int: return 10000 if lv == 1 else 5000 + 10000 * lv ## 10000, 25000, 35000, 45000 …
static func eye_rate(day: int) -> int: return 6000 + 500 * (hash(day * 7919) % 7) ## 獵魚公會 takes them too, but the price changes every day
## 壽司店, open to whoever was reborn three times. One fish above 紅 and one organ make PLATES plates
const SUSHI_TURNS := 3
const SUSHI := [{name = "巷口小店", price = 100000, desc = "三張椅子、一塊舊砧板。招牌是自己寫的。"}, {name = "一星壽司店", price = 1500000, desc = "換了新的木頭和藍色門簾，中午會有人排隊。"}, {name = "二星壽司店", price = 5000000, desc = "紅色的柱子，檐下掛滿紙燈籠。"}, {name = "三星壽司店", price = 45000000, desc = "深色的老木頭配上金邊，屋頂多了一層。客人講話都會變小聲。"}, {name = "四星壽司店", price = 90000000, desc = "整面牆都是水，魚一邊游一邊看著你切魚。"}, {name = "五星壽司店", price = 150000000, desc = "屋脊上有兩條金色的魚。從很遠的海上就看得到它的光。"}]
const PLATES := 6
const PLATES_MAX := 120
const ORGAN_K := {eye = 1.0, cochlea = 1.2, ossicle = 1.4}
static func seats(lv: int) -> int: return 3 + lv
static func staff_max(lv: int) -> int: return 1 + lv
static func staff_price(n: int) -> int: return (100000 if n % 2 == 0 else 500000) * int(pow(10.0, n / 2)) ## 100K, 500K, 1M, 5M, 10M, 50M
static func plate_pay(f: Dictionary, organ: String, lv: int) -> int: return int(round(fish_price(f) * (0.5 + 0.15 * lv) * float(ORGAN_K[organ]) / 10.0)) * 10
## 水族館
const AQUA_PRICE := 50000
const TANK_MAX := 8
static func info(sp: String) -> Dictionary: ## whatever hangs on the line: a creature, "junk:tire", "chest:2" or "coffin:2"
	if FISH.has(sp): return FISH[sp]
	var a := sp.split(":"); if a[0] == "junk": return {name = JUNK[a[1]].name, str = 0.55, show = JUNK[a[1]].show, model = "junk_" + a[1]}
	return {name = COFFIN.name, str = 0.9, show = 1.5, model = "coffin"} if a[0] == "coffin" else {name = CHESTS[int(a[1]) - 1].name, str = 0.9, show = 1.05, model = "chest" + a[1]}
static func mats_text(m: Dictionary) -> String: return "　".join(m.keys().map(func(k: String) -> String: return "%s\u00a0×%d" % [MATS[k].name, m[k]]))
