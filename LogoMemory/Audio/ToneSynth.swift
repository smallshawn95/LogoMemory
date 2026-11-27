import Foundation

/// 用程式合成簡單的音效與背景音樂，產生 WAV 資料，不需要另外準備音檔。
enum ToneSynth {
    static let sampleRate = 44_100.0

    enum Waveform {
        case sine
        case square
        case triangle
    }

    struct Note {
        /// MIDI 音高（60 = 中央 C），nil 表示休止符
        var pitch: Int?
        var duration: Double
        var volume: Double = 1
    }

    static func frequency(ofMIDI pitch: Int) -> Double {
        440 * pow(2, Double(pitch - 69) / 12)
    }

    /// 把一串音符算成 [-1, 1] 之間的樣本
    static func render(_ notes: [Note], waveform: Waveform, gain: Double) -> [Float] {
        var samples: [Float] = []
        for note in notes {
            let count = Int(note.duration * sampleRate)
            guard let pitch = note.pitch else {
                samples.append(contentsOf: repeatElement(0, count: count))
                continue
            }
            let freq = frequency(ofMIDI: pitch)
            let attack = max(1, min(Int(0.005 * sampleRate), count / 4))
            let release = max(1, min(Int(0.05 * sampleRate), count / 2))

            samples.reserveCapacity(samples.count + count)
            for i in 0..<count {
                let phase = (Double(i) * freq / sampleRate).truncatingRemainder(dividingBy: 1)
                let value: Double
                switch waveform {
                case .sine: value = sin(2 * .pi * phase)
                case .square: value = phase < 0.5 ? 1 : -1
                case .triangle: value = 4 * abs(phase - 0.5) - 1
                }

                // 簡單的音量包絡，避免開頭結尾出現爆音
                var envelope = 1.0
                if i < attack {
                    envelope = Double(i) / Double(attack)
                } else if i > count - release {
                    envelope = Double(count - i) / Double(release)
                }
                samples.append(Float(value * envelope * gain * note.volume))
            }
        }
        return samples
    }

    static func mix(_ tracks: [Float]...) -> [Float] {
        let length = tracks.map(\.count).max() ?? 0
        var output = [Float](repeating: 0, count: length)
        for track in tracks {
            for (i, sample) in track.enumerated() {
                output[i] += sample
            }
        }
        return output
    }

    /// 16-bit 單聲道 PCM WAV
    static func wavData(from samples: [Float]) -> Data {
        let pcm: [Int16] = samples.map { sample in
            let clamped = max(-1, min(1, sample))
            return Int16(clamped * Float(Int16.max))
        }
        let dataSize = UInt32(pcm.count * MemoryLayout<Int16>.size)
        let rate = UInt32(sampleRate)

        var data = Data()
        func appendInteger<T: FixedWidthInteger>(_ value: T) {
            var littleEndian = value.littleEndian
            withUnsafeBytes(of: &littleEndian) { data.append(contentsOf: $0) }
        }

        data.append(contentsOf: Array("RIFF".utf8))
        appendInteger(UInt32(36) + dataSize)
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8))
        appendInteger(UInt32(16))        // fmt chunk 大小
        appendInteger(UInt16(1))         // PCM
        appendInteger(UInt16(1))         // 單聲道
        appendInteger(rate)              // 取樣率
        appendInteger(rate * 2)          // byte rate
        appendInteger(UInt16(2))         // block align
        appendInteger(UInt16(16))        // bits per sample
        data.append(contentsOf: Array("data".utf8))
        appendInteger(dataSize)
        pcm.withUnsafeBytes { data.append(contentsOf: $0) }
        return data
    }

    // MARK: - 背景音樂

    /// 一段 8 秒、可無縫循環的輕快旋律（C - Am - F - G）
    static func backgroundMusic() -> Data {
        let beat = 0.25
        let melodyPitches: [Int?] = [
            72, 76, 79, 76, 74, 76, 72, nil,   // C
            69, 72, 76, 72, 74, 72, 69, nil,   // Am
            65, 69, 72, 74, 72, 69, 65, 67,    // F
            67, 71, 74, 71, 72, 74, 76, 79,    // G
        ]
        let melody = melodyPitches.map { Note(pitch: $0, duration: beat) }

        let bassRoots = [48, 45, 41, 43]   // C2 A1 F1 G1（往上一個八度聽起來比較清楚）
        let bass = bassRoots.flatMap { root in
            [Note(pitch: root, duration: beat * 2),
             Note(pitch: root + 7, duration: beat * 2, volume: 0.7),
             Note(pitch: root + 12, duration: beat * 2, volume: 0.8),
             Note(pitch: root + 7, duration: beat * 2, volume: 0.7)]
        }

        let samples = mix(
            render(melody, waveform: .triangle, gain: 0.22),
            render(bass, waveform: .sine, gain: 0.28)
        )
        return wavData(from: samples)
    }
}
