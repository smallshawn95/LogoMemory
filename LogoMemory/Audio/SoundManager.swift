import AVFoundation

enum SoundEffect: CaseIterable {
    case flip
    case match
    case mismatch
    case win
    case lose
    case tick

    typealias Note = ToneSynth.Note

    /// 每個音效的合成方式
    fileprivate var wavData: Data {
        let samples: [Float]
        switch self {
        case .flip:
            samples = ToneSynth.render([Note(pitch: 88, duration: 0.05)], waveform: .triangle, gain: 0.35)
        case .match:
            samples = ToneSynth.render(
                [Note(pitch: 76, duration: 0.08), Note(pitch: 83, duration: 0.18)],
                waveform: .square, gain: 0.18)
        case .mismatch:
            samples = ToneSynth.render(
                [Note(pitch: 45, duration: 0.12), Note(pitch: 41, duration: 0.22)],
                waveform: .square, gain: 0.2)
        case .win:
            samples = ToneSynth.render(
                [72, 76, 79].map { Note(pitch: $0, duration: 0.12) } + [Note(pitch: 84, duration: 0.5)],
                waveform: .square, gain: 0.18)
        case .lose:
            samples = ToneSynth.render(
                [Note(pitch: 67, duration: 0.22), Note(pitch: 63, duration: 0.22), Note(pitch: 60, duration: 0.6)],
                waveform: .triangle, gain: 0.4)
        case .tick:
            samples = ToneSynth.render([Note(pitch: 96, duration: 0.04)], waveform: .sine, gain: 0.3)
        }
        return ToneSynth.wavData(from: samples)
    }
}

/// 負責播放音效與背景音樂
@MainActor
final class SoundManager {
    static let shared = SoundManager()

    var isSoundEnabled = true

    private var effectPlayers: [SoundEffect: AVAudioPlayer] = [:]
    private var musicPlayer: AVAudioPlayer?

    private init() {
        // .ambient：不會打斷使用者正在聽的音樂，靜音鍵開啟時也不出聲
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)

        for effect in SoundEffect.allCases {
            if let player = try? AVAudioPlayer(data: effect.wavData) {
                player.prepareToPlay()
                effectPlayers[effect] = player
            }
        }
    }

    func play(_ effect: SoundEffect) {
        guard isSoundEnabled, let player = effectPlayers[effect] else { return }
        player.currentTime = 0
        player.play()
    }

    func setMusic(enabled: Bool) {
        if enabled {
            if musicPlayer == nil {
                musicPlayer = try? AVAudioPlayer(data: ToneSynth.backgroundMusic())
                musicPlayer?.numberOfLoops = -1
                musicPlayer?.volume = 0.5
                musicPlayer?.prepareToPlay()
            }
            if musicPlayer?.isPlaying == false {
                musicPlayer?.play()
            }
        } else {
            musicPlayer?.pause()
        }
    }
}
