# 深淵作業

Android 平板用的 3D 釣魚遊戲。目前開放第一層「近海區」（0～200 公尺）和第二層「外海區」（200～1000 公尺），可以開船、潛水，也可以開潛水艇。遊戲裡有白天和夜晚；LV 還不夠的高級魚環，可以帶渡劫果到島頂的渡劫臺提前渡劫。

## [下載 APK（約 147 MB）](https://github.com/bravesheng/abyss-work/releases/latest/download/abyss-work.apk)

## 安裝

1. 在平板的瀏覽器打開這一頁，點上面的下載連結。
2. 下載完成後點開檔案。
3. 平板第一次會詢問是否允許瀏覽器「安裝不明應用程式」，允許後回來按「安裝」。

這個 APK 不是從 Google Play 安裝的，所以平板可能會多顯示一次安全提醒。

- 需要 64 位元（arm64）的 Android 平板，橫向遊玩
- 不用連網；唯一的權限是震動
- 第一次啟動要準備畫面，會比之後久一些

版本 1.2.0 的 SHA-256：`aa895ef6f87834eafa6b543f45aad8c28294c46fd54ccb174e06e1123bfb1110`

引擎與字型的授權條款在 [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt)。

---

## 專案內容

- `設計稿/`：手繪設計稿，遊戲依這五頁製作
- `game/`：Godot 4.8 專案；數值在 `scripts/db.gd`（魚、竿、船、潛水艇、魚叉、魚環、渡劫果、等級）與 `scripts/tug.gd` 開頭的常數（拔河）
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
