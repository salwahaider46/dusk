import Foundation

struct SleepLog: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var hoursSlept: Double
    var quality: Int  // 1–5
    var notes: String = ""
}
