//
//  LightService.swift
//  
//
//  Created by Thanh Tran on 11/22/26.
//

import Foundation

struct LightService {
    private let base = "https://openapi.api.govee.com/router/api/v1"

    private func send(_ type: String, _ instance: String, _ value: Any) async throws {
        var req = URLRequest(url: URL(string: base + "/device/control")!)
        req.httpMethod = "POST"
        req.setValue(Secrets.goveeKey, forHTTPHeaderField: "Govee-API-Key")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "requestId": UUID().uuidString,
            "payload": [
                "sku": Secrets.sku,
                "device": Secrets.device,
                "capability": ["type": type, "instance": instance, "value": value]
            ]
        ]
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (_, resp) = try await URLSession.shared.data(for: req)
        guard (resp as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }

    func turnOn()  async throws { try await send("devices.capabilities.on_off", "powerSwitch", 1) }
    func turnOff() async throws { try await send("devices.capabilities.on_off", "powerSwitch", 0) }
    func warm() async throws {
        try await turnOn()
        try await send("devices.capabilities.range", "brightness", 30)
        try await send("devices.capabilities.color_setting", "colorRgb", 16747560)
    }
}
