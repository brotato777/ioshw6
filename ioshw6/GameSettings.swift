import SwiftUI
import Observation

/// 遊戲設定，會自動存進 UserDefaults
@Observable
final class GameSettings {
    enum Difficulty: String, CaseIterable, Identifiable, Codable {
        case easy, normal, hard

        var id: String { rawValue }

        var title: String {
            switch self {
            case .easy: "簡單"
            case .normal: "普通"
            case .hard: "困難"
            }
        }

        /// 畫面上可選的食物數量
        var foodCount: Int {
            switch self {
            case .easy: 4
            case .normal: 6
            case .hard: 9
            }
        }

        /// 每換一隻小怪獸時是否打亂食物位置
        var shuffles: Bool { self != .easy }
    }

    static let durations = [30, 45, 60]

    private let defaults = UserDefaults.standard

    var duration: Int {
        didSet { defaults.set(duration, forKey: "duration") }
    }

    var difficulty: Difficulty {
        didSet { defaults.set(difficulty.rawValue, forKey: "difficulty") }
    }

    var musicEnabled: Bool {
        didSet {
            defaults.set(musicEnabled, forKey: "musicEnabled")
            SoundManager.shared.musicEnabled = musicEnabled
        }
    }

    var effectsEnabled: Bool {
        didSet {
            defaults.set(effectsEnabled, forKey: "effectsEnabled")
            SoundManager.shared.effectsEnabled = effectsEnabled
        }
    }

    init() {
        let savedDuration = defaults.integer(forKey: "duration")
        duration = Self.durations.contains(savedDuration) ? savedDuration : 30
        difficulty = Difficulty(rawValue: defaults.string(forKey: "difficulty") ?? "") ?? .normal
        musicEnabled = defaults.object(forKey: "musicEnabled") as? Bool ?? true
        effectsEnabled = defaults.object(forKey: "effectsEnabled") as? Bool ?? true
        SoundManager.shared.musicEnabled = musicEnabled
        SoundManager.shared.effectsEnabled = effectsEnabled
    }
}
