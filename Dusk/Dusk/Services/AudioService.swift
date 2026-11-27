import AVFoundation
import Foundation

enum SoundType: String, CaseIterable, Identifiable {
    case rain    = "Rain Sounds"
    case ocean   = "Ocean Waves"
    case white   = "White Noise"
    case brown   = "Deep Brown Noise"
    case forest  = "Forest Night"

    var id: String { rawValue }
    var subtitle: String {
        switch self {
        case .rain:   return "Calming sounds from the rainforest"
        case .ocean:  return "Gentle waves on a quiet shore"
        case .white:  return "Steady background hum for deep sleep"
        case .brown:  return "Low, rumbling tones for deep relaxation"
        case .forest: return "Crickets and rustling leaves"
        }
    }
    var icon: String {
        switch self {
        case .rain:   return "cloud.rain"
        case .ocean:  return "water.waves"
        case .white:  return "waveform"
        case .brown:  return "waveform.path"
        case .forest: return "leaf"
        }
    }
}

@Observable
final class AudioService {
    static let shared = AudioService()

    private let engine     = AVAudioEngine()
    private let player     = AVAudioPlayerNode()
    private let mixer      = AVAudioMixerNode()

    private(set) var isPlaying    = false
    private(set) var currentSound : SoundType? = nil
    var volume: Float = 0.6 {
        didSet { mixer.outputVolume = volume }
    }

    private init() {
        setupSession()
        engine.attach(player)
        engine.attach(mixer)
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
        engine.connect(player, to: mixer, format: format)
        engine.connect(mixer, to: engine.mainMixerNode, format: format)
        mixer.outputVolume = volume
        try? engine.start()
    }

    private func setupSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    // MARK: - Public

    func play(_ type: SoundType) {
        stop()
        currentSound = type
        isPlaying    = true

        Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }
            let format     = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
            guard let buf  = self.makeBuffer(type: type, format: format) else { return }
            self.player.scheduleBuffer(buf, at: nil, options: .loops)
            if !self.player.isPlaying { self.player.play() }
        }
    }

    func stop() {
        player.stop()
        isPlaying    = false
        currentSound = nil
    }

    func toggle(_ type: SoundType) {
        if isPlaying && currentSound == type { stop() } else { play(type) }
    }

    // MARK: - Buffer generation (30 s, looped)

    private func makeBuffer(type: SoundType, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let rate       = Int(format.sampleRate)        // 44100
        let frames     = AVAudioFrameCount(rate * 30)  // 30 s
        guard let buf  = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return nil }
        buf.frameLength = frames

        for ch in 0..<Int(format.channelCount) {
            guard let data = buf.floatChannelData?[ch] else { continue }
            switch type {
            case .white:            fillWhite(data, count: Int(frames))
            case .brown, .forest:   fillBrown(data, count: Int(frames))
            case .rain:             fillRain(data,  count: Int(frames), rate: rate)
            case .ocean:            fillOcean(data, count: Int(frames), rate: rate)
            }
        }
        return buf
    }

    // Plain white noise
    private func fillWhite(_ buf: UnsafeMutablePointer<Float>, count: Int) {
        for i in 0..<count { buf[i] = Float.random(in: -0.09...0.09) }
    }

    // Brown noise — integrated white noise, sounds deep and rumbling
    private func fillBrown(_ buf: UnsafeMutablePointer<Float>, count: Int) {
        var last: Float = 0
        for i in 0..<count {
            last = (last + 0.02 * Float.random(in: -1...1)) / 1.02
            buf[i] = max(-0.45, min(0.45, last * 3.8))
        }
    }

    // Rain — brown noise shaped with a gentle high-freq shimmer
    private func fillRain(_ buf: UnsafeMutablePointer<Float>, count: Int, rate: Int) {
        var last: Float = 0
        var shimmer: Float = 0
        for i in 0..<count {
            last    = (last + 0.02 * Float.random(in: -1...1)) / 1.02
            shimmer = shimmer * 0.9 + Float.random(in: -0.03...0.03)
            buf[i]  = max(-0.45, min(0.45, last * 2.5 + shimmer))
        }
    }

    // Ocean waves — brown noise with slow sinusoidal amplitude envelope
    private func fillOcean(_ buf: UnsafeMutablePointer<Float>, count: Int, rate: Int) {
        var last: Float = 0
        for i in 0..<count {
            let t        = Float(i) / Float(rate)
            let envelope = (sin(2 * .pi * t / 8.0) + 1) / 2 * 0.18 + 0.04 // 8 s wave
            last         = (last + 0.02 * Float.random(in: -1...1)) / 1.02
            buf[i]       = max(-0.5, min(0.5, last * envelope * 10))
        }
    }
}
