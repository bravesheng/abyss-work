# 深淵作業

Android 平板用的 3D 釣魚遊戲。目前開放第一層「近海區」（0～200 公尺）、第二層「暮色棚緣」（200～1000 公尺）和第三層「溺流黑潮」（1000～1800 公尺），可以開船、潛水，也可以開潛水艇。晚上抓到的魚會變異，賣得更貴；紅環以上的魚會咬人，要看準時機閃開。除了魚，也會釣到垃圾和寶箱，垃圾可以分解成材料，在島上蓋房子。LV 還不夠的高級魚環，可以帶渡劫果到島頂的渡劫臺提前渡劫。

## [下載 APK（約 181 MB）](https://github.com/bravesheng/abyss-work/releases/latest/download/abyss-work.apk)

## 安裝

1. 在平板的瀏覽器打開這一頁，點上面的下載連結。
2. 下載完成後點開檔案。
3. 平板第一次會詢問是否允許瀏覽器「安裝不明應用程式」，允許後回來按「安裝」。

這個 APK 不是從 Google Play 安裝的，所以平板可能會多顯示一次安全提醒。

- 需要 64 位元（arm64）的 Android 平板，橫向遊玩
- 不用連網；唯一的權限是震動
- 第一次啟動要準備畫面，會比之後久一些

版本 1.3.0 的 SHA-256：`b7e6977e600a400abecefd554a8d2859d51bb02ebc553f9d7f521892f68c81a5`

引擎與字型的授權條款在 [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt)。

---

## 專案內容

- `設計稿/`：手繪設計稿，遊戲依這六頁製作
- `game/`：Godot 4.8 專案；數值在 `scripts/db.gd`（魚、竿、船、潛水艇、魚叉、魚環、渡劫果、等級、變異、垃圾、寶箱、房子）與 `scripts/tug.gd` 開頭的常數（拔河、咬人與閃避）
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
