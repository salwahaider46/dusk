//
//  DataStore.swift
//  Dusk
//
//  Created by Thanh Tran on 11/29/26.
//

import Foundation

struct PilotData: Codable {
    var checkIns: [CheckInEntry] = []
    var decisionLog: [DecisionLogEntry] = []
}

enum DataStore {
    private static var url: URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("dusk_pilot_data.json")
    }

    static func load() -> PilotData {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let data = try? Data(contentsOf: url),
              let decoded = try? decoder.decode(PilotData.self, from: data) else {
            return PilotData()
        }
        return decoded
    }

    static func save(_ pilot: PilotData) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(pilot) else { return }
        try? data.write(to: url, options: .atomic)
    }
}

extension UserProfile {
    func saveData() {
        DataStore.save(PilotData(checkIns: checkIns, decisionLog: decisionLog))
    }
}
