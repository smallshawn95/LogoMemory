import Foundation

enum Difficulty: String, CaseIterable, Identifiable, Codable {
    case easy
    case normal
    case hard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "簡單"
        case .normal: "普通"
        case .hard: "困難"
        }
    }

    /// 要配對幾組（每組 = 1 張 logo 卡 + 1 張名稱卡）
    var pairCount: Int {
        switch self {
        case .easy: 6
        case .normal: 8
        case .hard: 10
        }
    }

    var columns: Int {
        switch self {
        case .easy: 3
        case .normal, .hard: 4
        }
    }

    /// 限制時間（秒）
    var timeLimit: Int {
        switch self {
        case .easy: 60
        case .normal: 80
        case .hard: 100
        }
    }

    var summary: String { "\(pairCount) 組・\(timeLimit) 秒" }
}
