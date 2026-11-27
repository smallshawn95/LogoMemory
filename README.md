# 科技翻翻樂（LogoMemory）

把科技公司的 **logo** 和 **公司名稱** 配成一對的 SwiftUI 記憶翻牌遊戲。

## 執行方式

1. 把整個 `LogoMemory` 資料夾複製到 Mac。
2. 用 **Xcode 16 以上** 打開 `LogoMemory.xcodeproj`。
3. 上方選一台 iPhone 模擬器（例如 iPhone 16），按 ⌘R 執行。

> 跑模擬器不需要 Apple 開發者帳號。如果要裝到實機，到 Target → Signing & Capabilities 選你的 Team，並把 Bundle Identifier 改成你自己的。
> 音效使用 `.ambient` 模式：實機的靜音開關打開時不會出聲。

最低版本 iOS 17（`@Observable` 需要）。

## 外觀

電路板風格：整個畫面是一塊綠色電路板，背景走線上有電流光點流動（`TimelineView` + `Canvas`），卡背是一顆晶片，按鈕是銅色焊盤，數字使用 iOS 內建的等寬字體 SF Mono。顏色都集中在 `Views/Theme.swift`。

## 玩法

- 題庫共 30 家科技公司，每局從題庫隨機抽出公司，每間公司有一張 logo 卡和一張名稱卡。
- 一次翻兩張，logo 和對應的公司名稱就是一對。
- 每組 100 分，連續配對有 Combo 加成（+50 / 每段 Combo）；過關時剩下的每一秒再加 10 分。
- 翻錯會扣 3 秒（可以在設定頁關閉），時間到就失敗，並把答案全部翻開。

| 難度 | 組數 | 時間 |
| --- | --- | --- |
| 簡單 | 6 | 60 秒 |
| 普通 | 8 | 80 秒 |
| 困難 | 10 | 100 秒 |

## 作業需求對照

| 需求 | 實作位置 |
| --- | --- |
| Observation 管理遊戲狀態（`@Observable`） | `Models/GameModel.swift`、`SettingsModel.swift`、`LeaderboardStore.swift` |
| 用 environment 存取 Observable 物件 | `LogoMemoryApp.swift` 注入，各 View 用 `@Environment(GameModel.self)` 讀取 |
| sheet / fullScreenCover 切換頁面 | 遊戲頁用 `fullScreenCover`；教學、設定、排行榜、結算用 `sheet`（`HomeView.swift`、`GameView.swift`） |
| Replay | 結算頁「再玩一次」、暫停選單「重新開始」→ `GameModel.replay()` |
| Timer / TimelineView / Task.sleep | 倒數計時與翻錯延遲用 `Task.sleep`（`GameModel.swift`）；首頁電路板的電流光點用 `TimelineView`（`Views/Theme.swift` 的 `CircuitBackground`） |
| 音樂或音效 | `Audio/ToneSynth.swift` 用程式合成音效和背景音樂，`Audio/SoundManager.swift` 播放 |
| 加分：動畫 | 3D 翻牌、配對成功銅框發光彈跳、翻錯抖動、分數飄字、倒數最後 10 秒放大變紅、標題晶片呼吸燈、電流光點、結算獎盃 |
| 加分：設定頁 | `Views/SettingsView.swift`：難度、翻錯扣秒、音效、音樂、玩家名稱、清除排行榜 |
| 加分：教學頁 | `Views/TutorialView.swift`：第一次開啟自動顯示，含翻牌示範動畫 |
| 加分：排行榜 | `Views/LeaderboardView.swift`：依難度分開排名，存在 UserDefaults |

## 專案結構

```
LogoMemory/
├── LogoMemory.xcodeproj
└── LogoMemory/
    ├── LogoMemoryApp.swift        App 進入點，建立並注入 Observable 物件
    ├── Models/
    │   ├── Company.swift          公司題庫
    │   ├── Card.swift             卡片
    │   ├── Difficulty.swift       難度設定
    │   ├── GameModel.swift        遊戲邏輯（@Observable）
    │   ├── SettingsModel.swift    設定（@Observable，存 UserDefaults）
    │   └── LeaderboardStore.swift 排行榜（@Observable，存 UserDefaults）
    ├── Audio/
    │   ├── ToneSynth.swift        合成音效與音樂（WAV）
    │   └── SoundManager.swift     播放音效與音樂
    ├── Views/
    │   ├── Theme.swift            電路板配色、背景、按鈕樣式
    │   ├── HomeView.swift         首頁
    │   ├── GameView.swift         遊戲畫面、暫停選單
    │   ├── CardView.swift         卡片與翻牌動畫
    │   ├── ResultView.swift       結算畫面
    │   ├── SettingsView.swift     設定
    │   ├── TutorialView.swift     教學
    │   └── LeaderboardView.swift  排行榜
    └── Assets.xcassets/Logos      公司 logo 圖片
```

專案使用 Xcode 16 的資料夾同步格式：在 `LogoMemory/` 資料夾裡新增的檔案會自動加入專案。

## 新增公司

1. 在 `Models/Company.swift` 的 `Company.all` 加一行，例如
   `Company(id: "nintendo", name: "Nintendo", hint: "Switch", brandHex: 0xE60012)`。
2. 把 logo PNG 拖進 `Assets.xcassets/Logos`，名稱要和 `id` 一樣（`nintendo`）。
   沒有放圖也能玩，會顯示品牌色圓形加縮寫。
3. 請挑**沒有公司名稱文字**的純圖形 logo，不然 logo 卡會直接洩漏答案。

## 圖片出處與聲明

所有 logo 都來自 [Wikimedia Commons](https://commons.wikimedia.org/)，轉成 960px PNG 使用；含公司名稱文字的 logo 只裁切保留圖形部分：

| 公司 | Commons 檔案 | 授權 |
| --- | --- | --- |
| Apple | File:Apple_logo_black.svg | Public domain |
| Google | File:Google_"G"_logo.svg | Public domain |
| Microsoft | File:Microsoft_icon.svg | Public domain |
| Meta | File:Meta_Platforms_Inc._logo_(cropped).svg | Public domain |
| Amazon | File:Amazon_icon.svg | Public domain |
| Netflix | File:Netflix_2016_N_logo.svg | Public domain |
| Tesla | File:Tesla_T_symbol.svg | Public domain |
| Spotify | File:Spotify_icon.svg | Public domain |
| OpenAI | File:OpenAI_logo_2025_(symbol).svg | Public domain |
| X | File:X_logo_2023.svg | Public domain |
| Dropbox | File:Dropbox_Icon.svg | Public domain |
| GitHub | File:Octicons-mark-github.svg | MIT |
| Reddit | File:Snoo.svg | Public domain |
| NVIDIA | File:NVIDIA_logo.svg（裁掉文字，只留眼睛圖形） | Apache License 2.0 |
| AMD | File:AMD_Logo.svg（裁掉文字，只留箭頭圖形） | Public domain |
| Adobe | File:Adobe_Corporate_logo.svg（裁掉文字） | Public domain |
| Airbnb | File:Airbnb_Logo_Bélo.svg（裁掉文字） | Public domain |
| Sony | File:PlayStation_logo.svg | Public domain |
| Anthropic | File:Claude_AI_symbol.svg | CC0 |
| Mozilla | File:Firefox_logo,_2019.svg | MPL 2.0 |
| Valve | File:Steam_icon_logo.svg | Public domain |
| Figma | File:Figma-logo.svg | Public domain |
| Notion | File:Notion-logo.svg | Public domain |
| Slack | File:Slack_icon_2019.svg | Public domain |
| Telegram | File:Telegram_logo.svg | Public domain |
| Twitch | File:Twitch_Glitch_Logo_Purple.svg | Public domain |
| TikTok | File:Ionicons_logo-tiktok.svg | Public domain |
| Bluesky | File:Bluesky_Logo.svg | Public domain |
| Opera | File:Opera_2015_icon.svg | Public domain |
| 小米 | File:Xiaomi_logo_(2021-).svg | Public domain |

Logo 與商標的權利屬於各公司所有，本專案僅作為課堂學習用途，不做商業使用。
