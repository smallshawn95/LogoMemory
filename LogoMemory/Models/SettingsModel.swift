import Foundation
import Observation

/// 遊戲設定，改動時自動存到 UserDefaults
@MainActor
@Observable
final class SettingsModel {
    var difficulty: Difficulty {
        didSet { defaults.set(difficulty.rawValue, forKey: Keys.difficulty) }
    }
    var mismatchPenalty: Bool {
        didSet { defaults.set(mismatchPenalty, forKey: Keys.mismatchPenalty) }
    }
    var soundEnabled: Bool {
        didSet {
            defaults.set(soundEnabled, forKey: Keys.soundEnabled)
            applyAudio()
        }
    }
    var musicEnabled: Bool {
        didSet {
            defaults.set(musicEnabled, forKey: Keys.musicEnabled)
            applyAudio()
        }
    }
    var playerName: String {
        didSet { defaults.set(playerName, forKey: Keys.playerName) }
    }
    var hasSeenTutorial: Bool {
        didSet { defaults.set(hasSeenTutorial, forKey: Keys.hasSeenTutorial) }
    }

    private let defaults: UserDefaults

    private enum Keys {
        static let difficulty = "settings.difficulty"
        static let mismatchPenalty = "settings.mismatchPenalty"
        static let soundEnabled = "settings.soundEnabled"
        static let musicEnabled = "settings.musicEnabled"
        static let playerName = "settings.playerName"
        static let hasSeenTutorial = "settings.hasSeenTutorial"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        difficulty = Difficulty(rawValue: defaults.string(forKey: Keys.difficulty) ?? "") ?? .normal
        mismatchPenalty = defaults.object(forKey: Keys.mismatchPenalty) as? Bool ?? true
        soundEnabled = defaults.object(forKey: Keys.soundEnabled) as? Bool ?? true
        musicEnabled = defaults.object(forKey: Keys.musicEnabled) as? Bool ?? true
        playerName = defaults.string(forKey: Keys.playerName) ?? ""
        hasSeenTutorial = defaults.bool(forKey: Keys.hasSeenTutorial)
    }

    /// 把音效 / 音樂設定套用到 SoundManager
    func applyAudio() {
        SoundManager.shared.isSoundEnabled = soundEnabled
        SoundManager.shared.setMusic(enabled: musicEnabled)
    }
}
