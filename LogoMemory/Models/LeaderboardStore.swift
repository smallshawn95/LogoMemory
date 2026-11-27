import Foundation
import Observation

struct ScoreEntry: Identifiable, Codable, Equatable {
    var id = UUID()
    let name: String
    let score: Int
    let timeUsed: Int
    let moves: Int
    let difficulty: Difficulty
    let date: Date
}

/// 排行榜，以 JSON 存在 UserDefaults
@MainActor
@Observable
final class LeaderboardStore {
    private(set) var entries: [ScoreEntry] = []

    private let defaults: UserDefaults
    private let key = "leaderboard.entries"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let saved = try? JSONDecoder().decode([ScoreEntry].self, from: data) {
            entries = saved
        }
    }

    /// 某難度的排名：分數高的在前，同分時用時短的在前
    func ranking(for difficulty: Difficulty) -> [ScoreEntry] {
        entries
            .filter { $0.difficulty == difficulty }
            .sorted { lhs, rhs in
                if lhs.score != rhs.score { return lhs.score > rhs.score }
                return lhs.timeUsed < rhs.timeUsed
            }
    }

    func top(for difficulty: Difficulty, limit: Int = 10) -> [ScoreEntry] {
        Array(ranking(for: difficulty).prefix(limit))
    }

    func best(for difficulty: Difficulty) -> ScoreEntry? {
        ranking(for: difficulty).first
    }

    /// 新增紀錄並回傳名次（從 1 開始）
    @discardableResult
    func add(_ entry: ScoreEntry) -> Int {
        entries.append(entry)
        save()
        let index = ranking(for: entry.difficulty).firstIndex { $0.id == entry.id } ?? 0
        return index + 1
    }

    func reset() {
        entries = []
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            defaults.set(data, forKey: key)
        }
    }
}
