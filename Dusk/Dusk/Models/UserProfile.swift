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
    var groqAPIKey: String {
        didSet { UserDefaults.standard.set(groqAPIKey, forKey: "dusk_groq_key") }
    }
    var bulbHost: String {
        didSet {
            UserDefaults.standard.set(bulbHost, forKey: "dusk_bulb_host")
            SmartLightService.shared.bulbHost = bulbHost
        }
    }
    var hasOnboarded: Bool {
        didSet { UserDefaults.standard.set(hasOnboarded, forKey: "dusk_onboarded") }
    }

    var sleepLogs   : [SleepLog]         = []
    var routineItems: [RoutineItem]
    var checkIns    : [CheckInEntry]     = []
    var decisionLog : [DecisionLogEntry] = []

    init() {
        name                 = UserDefaults.standard.string(forKey: "dusk_name") ?? ""
        let storedBedtime    = UserDefaults.standard.object(forKey: "dusk_bedtime") as? Date
        bedtime              = storedBedtime ?? (Calendar.current.date(from: DateComponents(hour: 23, minute: 0)) ?? Date())
        notificationsEnabled = UserDefaults.standard.object(forKey: "dusk_notif") as? Bool ?? true
        dimScreenOnWindDown  = UserDefaults.standard.object(forKey: "dusk_dim") as? Bool ?? true
        groqAPIKey           = UserDefaults.standard.string(forKey: "dusk_groq_key") ?? ""
        bulbHost             = UserDefaults.standard.string(forKey: "dusk_bulb_host") ?? ""
        hasOnboarded         = UserDefaults.standard.bool(forKey: "dusk_onboarded")
        routineItems         = RoutineItem.defaults
    }
}
