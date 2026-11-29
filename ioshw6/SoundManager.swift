import AVFoundation

/// 音效與背景音樂。所有聲音都是在程式裡即時合成的 WAV，不需要額外的音檔。
final class SoundManager {
    static let shared = SoundManager()

    enum Effect: CaseIterable {
        case tap, eat, wrong, tick, start, over
    }

    var musicEnabled = true {
        didSet { if !musicEnabled { stopMusic() } }
    }
    var effectsEnabled = true

    private var effectPlayers: [Effect: AVAudioPlayer] = [:]
    private var musicPlayer: AVAudioPlayer?

    private init() {
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif

        for effect in Effect.allCases {
            let player = try? AVAudioPlayer(data: Self.data(for: effect), fileTypeHint: AVFileType.wav.rawValue)
            player?.prepareToPlay()
            effectPlayers[effect] = player
        }

        musicPlayer = try? AVAudioPlayer(data: Self.musicData(), fileTypeHint: AVFileType.wav.rawValue)
        musicPlayer?.numberOfLoops = -1
        musicPlayer?.volume = 0.35
        musicPlayer?.prepareToPlay()
    }

    func play(_ effect: Effect) {
        guard effectsEnabled, let player = effectPlayers[effect] else { return }
        player.currentTime = 0
        player.play()
    }

    func startMusic() {
        guard musicEnabled, let musicPlayer else { return }
        musicPlayer.currentTime = 0
        musicPlayer.play()
    }

    func stopMusic() {
        musicPlayer?.stop()
    }

    // MARK: - 合成聲音

    private static func data(for effect: Effect) -> Data {
        switch effect {
        case .tap:
            Synth.wav([.init(88, 0.06)])
        case .eat:
            Synth.wav([.init(76, 0.07), .init(84, 0.14)])
        case .wrong:
            Synth.wav([.init(50, 0.12), .init(46, 0.2)], wave: .buzz, volume: 0.3)
        case .tick:
            Synth.wav([.init(96, 0.05)], volume: 0.35)
        case .start:
            Synth.wav([.init(84, 0.3)])
        case .over:
            Synth.wav([.init(79, 0.15), .init(76, 0.15), .init(72, 0.15), .init(67, 0.4)])
        }
    }

    /// 輕快的五聲音階小旋律，會循環播放
    private static func musicData() -> Data {
        let melody: [Int] = [
            72, 76, 79, 76, 81, 79, 76, 74,
            72, 74, 76, 79, 76, 74, 72, 0,
            69, 72, 76, 72, 74, 76, 79, 0,
            81, 79, 76, 74, 72, 74, 72, 0,
        ]
        return Synth.wav(melody.map { .init($0, 0.22) }, volume: 0.4)
    }
}

/// 極簡合成器：把一串音符轉成 16-bit 單聲道 WAV
private enum Synth {
    struct Note {
        /// MIDI 音高，0 代表休止符
        var midi: Int
        var duration: Double

        init(_ midi: Int, _ duration: Double) {
            self.midi = midi
            self.duration = duration
        }

        var frequency: Double { 440 * pow(2, Double(midi - 69) / 12) }
    }

    enum Wave {
        case soft, buzz
    }

    static let sampleRate = 44_100

    static func wav(_ notes: [Note], wave: Wave = .soft, volume: Double = 0.5) -> Data {
        var samples: [Int16] = []
        for note in notes {
            let count = Int(note.duration * Double(sampleRate))
            for i in 0..<count {
                let t = Double(i) / Double(sampleRate)
                // 快速起音 + 指數衰減，聽起來像木琴
                let envelope = min(1, t / 0.005) * exp(-t * 4 / note.duration)
                var value = 0.0
                if note.midi > 0 {
                    let phase = 2 * Double.pi * note.frequency * t
                    switch wave {
                    case .soft: value = sin(phase) + 0.3 * sin(2 * phase)
                    case .buzz: value = sin(phase) > 0 ? 0.6 : -0.6
                    }
                }
                let clamped = max(-1, min(1, value * envelope * volume))
                samples.append(Int16(clamped * Double(Int16.max)))
            }
        }

        var data = Data()
        func append<T>(_ value: T) {
            withUnsafeBytes(of: value) { data.append(contentsOf: $0) }
        }
        let byteCount = UInt32(samples.count * 2)
        data.append(contentsOf: Array("RIFF".utf8))
        append(UInt32(36 + byteCount).littleEndian)
        data.append(contentsOf: Array("WAVEfmt ".utf8))
        append(UInt32(16).littleEndian)                    // fmt chunk 大小
        append(UInt16(1).littleEndian)                     // PCM
        append(UInt16(1).littleEndian)                     // 單聲道
        append(UInt32(sampleRate).littleEndian)
        append(UInt32(sampleRate * 2).littleEndian)        // byte rate
        append(UInt16(2).littleEndian)                     // block align
        append(UInt16(16).littleEndian)                    // bits per sample
        data.append(contentsOf: Array("data".utf8))
        append(byteCount.littleEndian)
        samples.withUnsafeBytes { data.append(contentsOf: $0) }
        return data
    }
}
