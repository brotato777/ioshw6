import SwiftUI
import Observation

/// 小怪獸可能想吃的食物
enum Food: String, CaseIterable, Identifiable {
    case strawberry = "🍓"
    case donut = "🍩"
    case riceball = "🍙"
    case cupcake = "🧁"
    case shrimp = "🍤"
    case watermelon = "🍉"
    case carrot = "🥕"
    case cookie = "🍪"
    case dango = "🍡"

    var id: String { rawValue }
    var emoji: String { rawValue }
}

/// 一局遊戲的狀態
@Observable
final class GameModel {
    enum Phase: Equatable {
        case countdown(Int)
        case playing
        case over
    }

    enum Mood {
        case hungry, happy, upset
    }

    static let monsterColors: [Color] = [
        Color(red: 1.00, green: 0.68, blue: 0.76),  // 草莓粉
        Color(red: 0.60, green: 0.88, blue: 0.76),  // 薄荷綠
        Color(red: 0.62, green: 0.80, blue: 1.00),  // 天空藍
        Color(red: 0.78, green: 0.70, blue: 1.00),  // 薰衣草紫
        Color(red: 1.00, green: 0.78, blue: 0.55),  // 蜜桃橘
        Color(red: 1.00, green: 0.88, blue: 0.50),  // 檸檬黃
    ]

    var phase: Phase = .countdown(3)
    var score = 0
    var combo = 0
    var bestCombo = 0
    var timeLeft: Double = 30
    var totalTime: Double = 30
    var wanted: Food = .strawberry
    var choices: [Food] = []
    var mood: Mood = .hungry
    var monsterColor: Color = monsterColors[0]
    /// 每換一隻小怪獸就 +1，用來觸發進場動畫
    var monsterID = 0
    /// 每餵錯一次就 +1，用來觸發搖晃動畫
    var mistakes = 0
    /// 最近一次得分，用來顯示 +N 飄字
    var lastGain = 0
    var gainID = 0
    var isNewRecord = false

    @ObservationIgnored private var difficulty: GameSettings.Difficulty = .normal
    @ObservationIgnored private var loopTask: Task<Void, Never>?
    @ObservationIgnored private var isEating = false
    @ObservationIgnored private let sound = SoundManager.shared

    /// 開始（或重新開始）一局
    func start(settings: GameSettings, board: ScoreBoard) {
        loopTask?.cancel()
        difficulty = settings.difficulty
        totalTime = Double(settings.duration)
        timeLeft = totalTime
        score = 0
        combo = 0
        bestCombo = 0
        mistakes = 0
        lastGain = 0
        isNewRecord = false
        isEating = false
        mood = .hungry
        choices = Array(Food.allCases.prefix(difficulty.foodCount))
        nextMonster()
        loopTask = Task { await run(board: board) }
    }

    /// 離開遊戲時停止計時與音樂
    func stop() {
        loopTask?.cancel()
        loopTask = nil
        sound.stopMusic()
    }

    /// 倒數 3、2、1 之後開始計時，時間到就結算
    private func run(board: ScoreBoard) async {
        for n in stride(from: 3, through: 1, by: -1) {
            phase = .countdown(n)
            sound.play(.tick)
            try? await Task.sleep(for: .milliseconds(700))
            if Task.isCancelled { return }
        }

        phase = .playing
        sound.play(.start)
        sound.startMusic()

        var last = Date.now
        while timeLeft > 0 {
            try? await Task.sleep(for: .milliseconds(50))
            if Task.isCancelled { return }
            let now = Date.now
            let before = Int(timeLeft.rounded(.up))
            timeLeft = max(0, timeLeft - now.timeIntervalSince(last))
            last = now
            // 最後 5 秒每秒滴答一聲
            let after = Int(timeLeft.rounded(.up))
            if after < before, (1...5).contains(after) {
                sound.play(.tick)
            }
        }

        phase = .over
        sound.stopMusic()
        sound.play(.over)
        isNewRecord = board.add(score: score, difficulty: difficulty)
    }

    /// 玩家點了某個食物
    func feed(_ food: Food) {
        guard phase == .playing, !isEating else { return }

        if food == wanted {
            combo += 1
            bestCombo = max(bestCombo, combo)
            // 連擊越多，每次得分越高
            let gain = combo >= 10 ? 3 : (combo >= 5 ? 2 : 1)
            score += gain
            lastGain = gain
            gainID += 1
            mood = .happy
            isEating = true
            sound.play(.eat)
            Task {
                try? await Task.sleep(for: .milliseconds(250))
                if phase == .playing { nextMonster() }
                isEating = false
            }
        } else {
            combo = 0
            mistakes += 1
            timeLeft = max(0, timeLeft - 2)
            mood = .upset
            sound.play(.wrong)
            let current = mistakes
            Task {
                try? await Task.sleep(for: .milliseconds(450))
                if mistakes == current, mood == .upset { mood = .hungry }
            }
        }
    }

    /// 換下一隻小怪獸，並隨機決定牠想吃什麼
    private func nextMonster() {
        let previousWanted = wanted
        wanted = choices.filter { $0 != previousWanted }.randomElement() ?? choices.first ?? .strawberry
        let previousColor = monsterColor
        monsterColor = Self.monsterColors.filter { $0 != previousColor }.randomElement() ?? previousColor
        if difficulty.shuffles { choices.shuffle() }
        mood = .hungry
        monsterID += 1
    }
}
