# 嗷嗚小怪獸 Hungry Monsters 🍓🍩🍙

一款簡單可愛的 SwiftUI 反應小遊戲：圓滾滾的小怪獸肚子餓了，頭上的想法泡泡會告訴你牠想吃什麼，在時間內點下正確的食物餵飽越多隻越好！

<p align="center">
  <img src="screenshots/demo.gif" width="300" alt="操作示範">
</p>

## 截圖

| 首頁 | 教學 | 遊戲中 |
| --- | --- | --- |
| <img src="screenshots/home.png" width="240"> | <img src="screenshots/tutorial.png" width="240"> | <img src="screenshots/game.png" width="240"> |

| 遊戲結束 | 排行榜 | 設定 |
| --- | --- | --- |
| <img src="screenshots/gameover.png" width="240"> | <img src="screenshots/leaderboard.png" width="240"> | <img src="screenshots/settings.png" width="240"> |

## 玩法

1. 按「開始」後倒數 3、2、1。
2. 小怪獸頭上的泡泡會顯示牠想吃的食物，點下方對應的食物餵牠。
3. 餵對了小怪獸會開心地吃掉，換下一隻；連續答對 5 次以上每次 +2 分、10 次以上每次 +3 分。
4. 餵錯了小怪獸會生氣搖頭，並扣 2 秒。
5. 時間到後結算分數，可以「再玩一次」或回首頁。

## 功能對照

| 需求 | 實作 |
| --- | --- |
| Observation 管理遊戲狀態 | `GameModel`、`GameSettings`、`ScoreBoard` 皆為 `@Observable` 類別 |
| 使用 environment 存取 | 在 `MyApp` 以 `.environment(_:)` 注入，各畫面用 `@Environment(GameModel.self)` 取得 |
| sheet / fullScreenCover | 遊戲畫面用 `fullScreenCover`；教學、排行榜、設定用 `sheet(item:)` |
| Replay | 遊戲結束卡片的「再玩一次」會呼叫 `GameModel.start` 重新開始 |
| Timer / TimelineView / Task.sleep | 倒數與遊戲計時用 `Task.sleep` 迴圈；小怪獸的呼吸彈跳用 `TimelineView(.animation)` |
| 音樂與音效 | `SoundManager` 在程式內即時合成 WAV（不需音檔）：背景音樂、吃東西、餵錯、倒數滴答、結束音效 |
| 動畫（加分） | 小怪獸呼吸、表情切換、換怪獸的縮放轉場、餵錯搖晃（`keyframeAnimator`）、+N 飄字、分數數字滾動、食物洗牌、按鈕回彈 |
| 設定頁（加分） | 遊戲時間 30/45/60 秒、難度（簡單 4 種食物／普通 6 種會打亂／困難 9 種會打亂）、背景音樂與音效開關、清除排行榜；全部存在 `UserDefaults` |
| 教學頁（加分） | 翻頁式三步教學，第一次開啟 App 會自動顯示 |
| 成績記錄（加分） | 排行榜保留前 10 名（分數、難度、時間），破紀錄時顯示「新紀錄」皇冠 |

## 專案結構

```
ioshw6/
├── MyApp.swift            // App 進入點，注入 Observable 物件
├── GameModel.swift        // 遊戲狀態與邏輯（@Observable）
├── GameSettings.swift     // 設定（@Observable，存 UserDefaults）
├── ScoreBoard.swift       // 排行榜（@Observable，存 UserDefaults）
├── SoundManager.swift     // 合成音效與背景音樂
├── ContentView.swift      // 首頁
├── GameView.swift         // 遊戲畫面與結束卡片
├── MonsterView.swift      // 用 Shape 畫出的小怪獸與想法泡泡
├── TutorialView.swift     // 教學頁
├── LeaderboardView.swift  // 排行榜頁
├── SettingsView.swift     // 設定頁
└── Theme.swift            // 顏色與按鈕樣式
```

## 執行環境

- Xcode 27、iOS 27
- 純 SwiftUI，不需任何第三方套件或素材檔
