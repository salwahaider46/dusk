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
            case .white:   fillWhite(data, count: Int(frames))
            case .brown:   fillBrown(data, count: Int(frames))
            case .rain:    fillRain(data,  count: Int(frames), rate: rate)
            case .ocean:   fillOcean(data, count: Int(frames), rate: rate)
            case .forest:  fillForest(data, count: Int(frames), rate: rate)
            }
        }
        return buf
    }

    // White noise — pure, airy, all frequencies equally present
    private func fillWhite(_ buf: UnsafeMutablePointer<Float>, count: Int) {
        for i in 0..<count {
            buf[i] = Float.random(in: -0.10...0.10)
        }
    }

    // Brown (Deep) noise — very heavy low-pass filter, deep bass rumble
    private func fillBrown(_ buf: UnsafeMutablePointer<Float>, count: Int) {
        var last: Float = 0
        for i in 0..<count {
            // Small coefficient = very slow change = deep bass only
            last   = (last + 0.003 * Float.random(in: -1...1)) / 1.003
            buf[i] = max(-0.45, min(0.45, last * 12.0))
        }
    }

    // Rain — medium filter for mid-frequency body, plus random high-freq droplet spikes
    private func fillRain(_ buf: UnsafeMutablePointer<Float>, count: Int, rate: Int) {
        var last: Float = 0
        for i in 0..<count {
            // Medium filter coefficient = mid-range hiss
            last = (last + 0.08 * Float.random(in: -1...1)) / 1.08
            // Occasional random droplet impulse
            let droplet: Float = Float.random(in: 0...1) > 0.997 ? Float.random(in: -0.15...0.15) : 0
            buf[i] = max(-0.45, min(0.45, last * 0.4 + droplet))
        }
    }

    // Ocean — slow sinusoidal wave envelope with strong swells and near-silence between
    private func fillOcean(_ buf: UnsafeMutablePointer<Float>, count: Int, rate: Int) {
        var last: Float = 0
        for i in 0..<count {
            let t = Float(i) / Float(rate)
            // 10-second wave cycle, envelope goes from near-zero to full
            let wave     = (sin(2 * .pi * t / 10.0 - .pi / 2) + 1) / 2  // 0…1
            let envelope = wave * wave * 0.45 + 0.01                      // squared = sharper swell
            last   = (last + 0.04 * Float.random(in: -1...1)) / 1.04
            buf[i] = max(-0.45, min(0.45, last * envelope * 8))
        }
    }

    // Forest — lighter filter for insect-like texture, with slow amplitude shimmer
    private func fillForest(_ buf: UnsafeMutablePointer<Float>, count: Int, rate: Int) {
        var last: Float = 0
        for i in 0..<count {
            let t = Float(i) / Float(rate)
            // Fast filter = high-frequency cricket-like texture
            last = (last + 0.35 * Float.random(in: -1...1)) / 1.35
            // Slow shimmer at ~0.3 Hz simulates insect pulse
            let shimmer = (sin(2 * .pi * 0.3 * t) + 1.4) / 2.4
            buf[i] = max(-0.35, min(0.35, last * shimmer * 0.28))
        }
    }
}
