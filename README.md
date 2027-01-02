# 深淵作業

Android 平板用的 3D 釣魚遊戲。目前開放五層海域：「近海區」（0～200 公尺）、「暮色棚緣」（200～1000 公尺）、「溺流黑潮」（1000～1800 公尺）、「死音盲區」（1800～3200 公尺）和「沉鐘海溝」（3200～4200 公尺），可以開船、潛水，也可以開潛水艇。晚上抓到的魚會變異，賣得更貴；紅環以上的魚會咬人，要看準時機閃開。釣到或潛水撿到的垃圾可以分解成材料，在島上蓋房子。獵魚公會每天貼出 F 到 SSS 級的任務；LV 200 之後可以在公會大廳重生，重生過就能蓋水族館。第五層的海上商人只收眼珠，賣福馬林罐、瞬移符籙和保險箱；重生三次可以開壽司店，用器官和金環以上的魚做壽司賣給客人。LV 還不夠的高級魚環，可以帶渡劫果到島頂的渡劫臺提前渡劫，帶星的魚環也能渡劫升級。取了名字和密碼就能上排行榜，存檔也會放到雲端，換一台手機或平板登入就能接著玩；也能加朋友、聊天，到朋友的島上一起出海。沒有網路時照樣能玩。

## [下載 APK（約 262 MB）](https://github.com/bravesheng/abyss-work/releases/latest/download/abyss-work.apk)

## 安裝

1. 在平板的瀏覽器打開這一頁，點上面的下載連結。
2. 下載完成後點開檔案。
3. 平板第一次會詢問是否允許瀏覽器「安裝不明應用程式」，允許後回來按「安裝」。

這個 APK 不是從 Google Play 安裝的，所以平板可能會多顯示一次安全提醒。

- 需要 64 位元（arm64）的 Android 平板，橫向遊玩
- 沒有網路也能玩；排行榜、雲端存檔、最新公告和朋友功能要連網
- 只用到兩個權限：網路和震動
- 第一次啟動要準備畫面，會比之後久一些

版本 1.6.0 的 SHA-256：`12436cc325bf58c764461ea6818fe7b827f730e30c250f24247a88ef3784cd4d`

引擎與字型的授權條款在 [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt)。

---

## 專案內容

- `設計稿/`：手繪設計稿，遊戲依這些手稿製作
- `game/`：Godot 4.8 專案；數值在 `scripts/db.gd`（魚、竿、船、潛水艇、魚叉、魚環、渡劫果、等級、變異、垃圾、寶箱、房子、公會任務、器官、商人的商品、保險箱、壽司店）與 `scripts/tug.gd` 開頭的常數（拔河、咬人與閃避）
- `server/`：排行榜、名字密碼、雲端存檔、公告、朋友、聊天和一起玩的伺服器，跑在 Cloudflare Workers、D1 和 Durable Objects 上（`worker.js` 是程式，`schema.sql` 是資料表，`migrate_160.sql` 把 1.5.0 的資料表升到 1.6.0，`wrangler.jsonc` 是設定）。密碼不會離開平板，伺服器只存加密過的結果
- `art_src/`：AI 生成的原圖（`raw/`），以及產生模型、貼圖、聲音的程式（`scripts/`，使用 Blender 和 Python）

APK 不放在版本庫裡，請從上面的連結或 [Releases](https://github.com/bravesheng/abyss-work/releases) 下載。

## 重新匯出

需要 Godot 4.8（含 Android 匯出範本）、JDK 17 和 Android SDK。先把 `GODOT` 設成 Godot 執行檔的路徑；第一次取得專案要先匯入素材：

    mkdir -p build
    "$GODOT" --headless --path game --import
    "$GODOT" --headless --path game --export-debug Android ../build/深淵作業.apk

這樣匯出的是用測試金鑰簽章的版本，自己安裝沒問題；要上架 Google Play 必須換成自己的正式金鑰。

## 自動測試（在電腦上執行，會清除電腦版的存檔）

    "$GODOT" --path game -- --shot=flow --out=/tmp    # 完整流程
    "$GODOT" --path game -- --shot=extra --out=/tmp   # 失敗與邊界情況
    "$GODOT" --path game -- --shot=rules --out=/tmp   # 合成、等級、舊存檔升級
    "$GODOT" --path game -- --shot=dplay --out=/tmp   # 潛水與潛水艇
    "$GODOT" --path game -- --shot=touch --out=/tmp   # 觸控事件遺失
    "$GODOT" --path game -- --shot=trial --part=win --out=/tmp    # 渡劫成功（--part=lose 是失敗）
    "$GODOT" --path game -- --shot=home --out=/tmp    # 回島按鈕
    "$GODOT" --path game -- --shot=nfish --out=/tmp   # 夜間釣魚、天亮、夜潛
    "$GODOT" --path game -- --shot=tide --out=/tmp    # 第三層海面與求救的人影
    "$GODOT" --path game -- --shot=boss --out=/tmp    # 魔王戰
    "$GODOT" --path game -- --shot=faint --out=/tmp   # 愛心用完、昏倒後醒來
    "$GODOT" --path game -- --shot=junk --out=/tmp    # 垃圾、寶箱、分解
    "$GODOT" --path game -- --shot=house --out=/tmp   # 蓋房子、升級、睡覺
    "$GODOT" --path game -- --shot=l3dive --part=fight --out=/tmp # 第三層潛水與紅級魚
    "$GODOT" --path game -- --shot=mut --out=/tmp     # 夜晚變異與美人魚
    "$GODOT" --path game -- --shot=hall --out=/tmp    # 獵魚公會：接任務到領獎
    "$GODOT" --path game -- --shot=walk --out=/tmp    # 從海灘走到公會和水族館
    "$GODOT" --path game -- --shot=star --out=/tmp    # 帶星魚環渡劫
    "$GODOT" --path game -- --shot=reborn --out=/tmp  # 重生
    "$GODOT" --path game -- --shot=aqua --out=/tmp    # 蓋水族館、放魚
    "$GODOT" --path game -- --shot=home2 --out=/tmp   # 新房子、換回舊房子
    "$GODOT" --path game -- --shot=dead --out=/tmp    # 第四層海面
    node server/test.mjs                              # 伺服器的規則（不用連網）
    node server/local.mjs 8787                        # 在電腦上開一個測試伺服器，再另外執行下一行
    "$GODOT" --path game -- --shot=net --api=http://127.0.0.1:8787 --out=/tmp # 公告、取名字、雲端存檔、排行榜
    "$GODOT" --path game -- --shot=l4dive --part=items --out=/tmp # 第四層潛水、撿東西（--part=a、b 是新魚）
    "$GODOT" --path game -- --shot=toll --part=play --out=/tmp    # 第五層海面：鐘聲、魔王、棺材、瞬移（--part=look 是景色）
    "$GODOT" --path game -- --shot=l5dive --part=a --out=/tmp     # 第五層潛水（--part=b 是其他魚，items 是海底和器官）
    "$GODOT" --path game -- --shot=trader --out=/tmp  # 海上商人、保險箱、器官腐爛、雙倍經驗
    "$GODOT" --path game -- --shot=sushi --out=/tmp   # 壽司店：開店、做壽司、上菜、升星
    "$GODOT" --path game -- --shot=pals --role=a --api=http://127.0.0.1:8787 --out=/tmp/a # 一起玩：同時再開一個 --role=b，兩個要用不同的存檔資料夾（HOME）
