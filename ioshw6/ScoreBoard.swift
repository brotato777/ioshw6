import Foundation
import Observation

struct ScoreRecord: Codable, Identifiable {
    var id = UUID()
    var score: Int
    var difficulty: GameSettings.Difficulty
    var date: Date
}

/// 排行榜，保留前 10 名
@Observable
final class ScoreBoard {
    private static let key = "scoreRecords"

    private(set) var records: [ScoreRecord] = []

    var best: Int { records.first?.score ?? 0 }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let saved = try? JSONDecoder().decode([ScoreRecord].self, from: data) {
            records = saved
        }
    }

    /// 加入一筆成績，回傳是否刷新最高分
    @discardableResult
    func add(score: Int, difficulty: GameSettings.Difficulty) -> Bool {
        let isNewBest = score > best
        guard score > 0 else { return false }
        records.append(ScoreRecord(score: score, difficulty: difficulty, date: .now))
        records.sort { $0.score > $1.score }
        records = Array(records.prefix(10))
        save()
        return isNewBest
    }

    func clear() {
        records = []
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }
}
