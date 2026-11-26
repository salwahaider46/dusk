import Foundation

/// Smart-light stub for local-network bulb control.
/// Your teammate fills in `bulbHost` and the two HTTP calls below.
/// The app calls `dimAndWarm()` when wind-down starts and `restore()` when it ends.
final class SmartLightService {
    static let shared = SmartLightService()

    /// Local-network IP of the smart bulb (e.g. "192.168.1.42").
    /// Set this in Settings → Smart Light or hardcode for the demo.
    var bulbHost: String = UserDefaults.standard.string(forKey: "dusk_bulb_host") ?? "" {
        didSet { UserDefaults.standard.set(bulbHost, forKey: "dusk_bulb_host") }
    }

    var isConnected: Bool { !bulbHost.trimmingCharacters(in: .whitespaces).isEmpty }

    private init() {}

    // MARK: - Public API (called by WindDownView)

    func dimAndWarm() async {
        guard isConnected else { return }
        // TODO (teammate): replace with your bulb's dim+warm command.
        // Example for a Govee/LIFX/Hue-compatible device on the LAN:
        await send(payload: ["brightness": 20, "colorTemp": 2700, "power": true])
    }

    func restore() async {
        guard isConnected else { return }
        // TODO (teammate): restore previous brightness/colour temperature.
        await send(payload: ["brightness": 100, "colorTemp": 4000, "power": true])
    }

    // MARK: - Private

    private func send(payload: [String: Any]) async {
        guard let url = URL(string: "http://\(bulbHost)/api/state"),
              let body = try? JSONSerialization.data(withJSONObject: payload) else { return }

        var req = URLRequest(url: url)
        req.httpMethod = "PUT"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = body
        req.timeoutInterval = 5

        _ = try? await URLSession.shared.data(for: req)
    }
}
