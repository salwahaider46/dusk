import Foundation

final class SmartLightService {
    static let shared = SmartLightService()

    var bulbHost: String = UserDefaults.standard.string(forKey: "dusk_bulb_host") ?? "" {
        didSet { UserDefaults.standard.set(bulbHost, forKey: "dusk_bulb_host") }
    }

    private var goveeKey: String    { clean("dusk_govee_key") }
    private var goveeSKU: String    { clean("dusk_govee_sku") }
    private var goveeDevice: String { clean("dusk_govee_device") }

    var usesGoveeCloud: Bool { !goveeKey.isEmpty && !goveeSKU.isEmpty && !goveeDevice.isEmpty }
    var isConnected: Bool { usesGoveeCloud || !bulbHost.trimmingCharacters(in: .whitespaces).isEmpty }

    private init() {}

    private func clean(_ key: String) -> String {
        (UserDefaults.standard.string(forKey: key) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func dimAndWarm() async {
        if usesGoveeCloud {
            await govee("devices.capabilities.on_off", "powerSwitch", 1)
            await govee("devices.capabilities.range", "brightness", 20)
            await govee("devices.capabilities.color_setting", "colorRgb", 16747560)
        } else if isConnected {
            await sendLAN(payload: ["brightness": 20, "colorTemp": 2700, "power": true])
        }
    }

    func restore() async {
        if usesGoveeCloud {
            await govee("devices.capabilities.range", "brightness", 100)
            await govee("devices.capabilities.color_setting", "colorRgb", 16774373)
        } else if isConnected {
            await sendLAN(payload: ["brightness": 100, "colorTemp": 4000, "power": true])
        }
    }
    
    func turnOff() async {
        if usesGoveeCloud {
            await govee("devices.capabilities.on_off", "powerSwitch", 0)
        } else if isConnected {
            await sendLAN(payload: ["power": false])
        }
    }

    @discardableResult
    private func govee(_ type: String, _ instance: String, _ value: Any) async -> Bool {
        guard let url = URL(string: "https://openapi.api.govee.com/router/api/v1/device/control") else { return false }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue(goveeKey, forHTTPHeaderField: "Govee-API-Key")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.timeoutInterval = 8
        let body: [String: Any] = [
            "requestId": UUID().uuidString,
            "payload": [
                "sku": goveeSKU,
                "device": goveeDevice,
                "capability": ["type": type, "instance": instance, "value": value]
            ]
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: body) else { return false }
        req.httpBody = data
        do {
            let (_, resp) = try await URLSession.shared.data(for: req)
            return (resp as? HTTPURLResponse)?.statusCode == 200
        } catch {
            print("Govee error:", error.localizedDescription)
            return false
        }
    }

    private func sendLAN(payload: [String: Any]) async {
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
