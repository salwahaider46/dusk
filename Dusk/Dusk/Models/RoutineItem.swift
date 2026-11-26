import Foundation

enum RoutineType: String, CaseIterable, Codable {
    case reminder  = "Get sleep reminder"
    case dimLight  = "Dim Light"
    case windDown  = "Wind down activity"
    case targetSleep = "Target sleep"
}

struct RoutineItem: Identifiable, Codable {
    var id = UUID()
    var time: Date
    var label: String
    var isEnabled: Bool = true
    var type: RoutineType

    static var defaults: [RoutineItem] {
        let cal = Calendar.current
        func t(_ h: Int, _ m: Int) -> Date {
            cal.date(from: DateComponents(hour: h, minute: m)) ?? Date()
        }
        return [
            RoutineItem(time: t(21, 30), label: "9:30 - Get sleep reminder",   type: .reminder),
            RoutineItem(time: t(22,  0), label: "10:00 - Dim Light",            type: .dimLight),
            RoutineItem(time: t(22, 30), label: "10:30 - Wind down activity",   type: .windDown),
            RoutineItem(time: t(23,  0), label: "11:00 - Target sleep",         type: .targetSleep),
        ]
    }
}
