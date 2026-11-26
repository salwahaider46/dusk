import SwiftUI

@Observable
class UserProfile {
    var name: String {
        didSet { UserDefaults.standard.set(name, forKey: "dusk_name") }
    }
    var bedtime: Date {
        didSet { UserDefaults.standard.set(bedtime, forKey: "dusk_bedtime") }
    }
    var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: "dusk_notif") }
    }
    var dimScreenOnWindDown: Bool {
        didSet { UserDefaults.standard.set(dimScreenOnWindDown, forKey: "dusk_dim") }
    }
    var sleepLogs: [SleepLog] = []
    var routineItems: [RoutineItem]

    init() {
        name = UserDefaults.standard.string(forKey: "dusk_name") ?? "Sam"
        let storedBedtime = UserDefaults.standard.object(forKey: "dusk_bedtime") as? Date
        bedtime = storedBedtime ?? (Calendar.current.date(from: DateComponents(hour: 23, minute: 0)) ?? Date())
        notificationsEnabled = UserDefaults.standard.object(forKey: "dusk_notif") as? Bool ?? true
        dimScreenOnWindDown = UserDefaults.standard.object(forKey: "dusk_dim") as? Bool ?? true
        routineItems = RoutineItem.defaults
    }
}
