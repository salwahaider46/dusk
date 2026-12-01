import AVFoundation
import Foundation

enum SoundType: String, CaseIterable, Identifiable {
    case rain   = "Rain Sounds"
    case ocean  = "Ocean Waves"
    case white  = "White Noise"
    case brown  = "Deep Brown Noise"
    case forest = "Forest Night"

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

    private var engine : AVAudioEngine?
    private var player : AVAudioPlayerNode?

    private(set) var isPlaying    = false
    private(set) var currentSound : SoundType? = nil
    var volume: Float = 0.6

    private init() {}

    // MARK: - Public

    func play(_ type: SoundType) {
        stop()
        currentSound = type
        isPlaying    = true

        Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }
            self.startEngine(type: type)
        }
    }

    func stop() {
        player?.stop()
        engine?.stop()
        player = nil
        engine = nil
        isPlaying    = false
        currentSound = nil
    }

    func toggle(_ type: SoundType) {
        if isPlaying && currentSound == type { stop() } else { play(type) }
    }

    // MARK: - Engine setup (called on background thread)

    private func startEngine(type: SoundType) {
        // Configure audio session
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        let newEngine = AVAudioEngine()
        let newPlayer = AVAudioPlayerNode()

        newEngine.attach(newPlayer)

        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
        newEngine.connect(newPlayer, to: newEngine.mainMixerNode, format: format)
        newEngine.mainMixerNode.outputVolume = volume

        guard let buffer = makeBuffer(type: type, format: format) else { return }

        do {
            try newEngine.start()
        } catch {
            return
        }

        newPlayer.scheduleBuffer(buffer, at: nil, options: .loops)
        newPlayer.play()

        // Store references on main actor
        Task { @MainActor in
            self.engine = newEngine
            self.player = newPlayer
        }
    }

    // MARK: - Buffer generation (20 s, looped)

    private func makeBuffer(type: SoundType, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let rate   = Int(format.sampleRate)
        let frames = AVAudioFrameCount(rate * 20)
        guard let buf = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return nil }
        buf.frameLength = frames

        for ch in 0..<Int(format.channelCount) {
            guard let data = buf.floatChannelData?[ch] else { continue }
            switch type {
            case .white:           fillWhite(data, count: Int(frames))
            case .brown, .forest:  fillBrown(data, count: Int(frames))
            case .rain:            fillRain(data,  count: Int(frames), rate: rate)
            case .ocean:           fillOcean(data, count: Int(frames), rate: rate)
            }
        }
        return buf
    }

    private func fillWhite(_ buf: UnsafeMutablePointer<Float>, count: Int) {
        for i in 0..<count { buf[i] = Float.random(in: -0.08...0.08) }
    }

    private func fillBrown(_ buf: UnsafeMutablePointer<Float>, count: Int) {
        var last: Float = 0
        for i in 0..<count {
            last   = (last + 0.02 * Float.random(in: -1...1)) / 1.02
            buf[i] = max(-0.4, min(0.4, last * 3.5))
        }
    }

    private func fillRain(_ buf: UnsafeMutablePointer<Float>, count: Int, rate: Int) {
        var last: Float    = 0
        var shimmer: Float = 0
        for i in 0..<count {
            last    = (last + 0.02 * Float.random(in: -1...1)) / 1.02
            shimmer = shimmer * 0.88 + Float.random(in: -0.025...0.025)
            buf[i]  = max(-0.4, min(0.4, last * 2.2 + shimmer))
        }
    }

    private func fillOcean(_ buf: UnsafeMutablePointer<Float>, count: Int, rate: Int) {
        var last: Float = 0
        for i in 0..<count {
            let t        = Float(i) / Float(rate)
            let envelope = (sin(2 * .pi * t / 8.0) + 1) / 2 * 0.15 + 0.04
            last         = (last + 0.02 * Float.random(in: -1...1)) / 1.02
            buf[i]       = max(-0.45, min(0.45, last * envelope * 9))
        }
    }
}
