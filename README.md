# 深淵作業

Android 平板用的 3D 釣魚遊戲。目前開放第一層「近海區」（0～200 公尺）。

## [下載 APK（約 103 MB）](https://github.com/bravesheng/abyss-work/releases/latest/download/abyss-work.apk)

## 安裝

1. 在平板的瀏覽器打開這一頁，點上面的下載連結。
2. 下載完成後點開檔案。
3. 平板第一次會詢問是否允許瀏覽器「安裝不明應用程式」，允許後回來按「安裝」。

這個 APK 不是從 Google Play 安裝的，所以平板可能會多顯示一次安全提醒。

- 需要 64 位元（arm64）的 Android 平板，橫向遊玩
- 不用連網；唯一的權限是震動
- 第一次啟動要準備畫面，會比之後久一些

版本 1.0.0 的 SHA-256：`5ba4fe07cfc8e2848d71698270d8fa9c30cf84eb02ab2fb0e3a09e5fff390c24`

引擎與字型的授權條款在 [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt)。

---

## 專案內容

- `設計稿/`：手繪設計稿，遊戲依這兩頁製作
- `game/`：Godot 4.8 專案；數值在 `scripts/db.gd`（魚、竿、船、魚環）與 `scripts/fishing.gd` 開頭的常數（拔河）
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
