import SwiftUI

@Observable
class UserProfile {
    // @Observable rewrites each tracked property into its own get/set pair,
    // which can't coexist with Swift's didSet sugar on the same property.
    // So persistence side effects live on a private @ObservationIgnored
    // backing field, and the public property forwards through access/
    // withMutation so SwiftUI still sees it as observed.
    @ObservationIgnored private var _name: String = "" {
        didSet { UserDefaults.standard.set(_name, forKey: "dusk_name") }
    }
    var name: String {
        get { access(keyPath: \.name); return _name }
        set { withMutation(keyPath: \.name) { _name = newValue } }
    }

    @ObservationIgnored private var _bedtime: Date = Date() {
        didSet { UserDefaults.standard.set(_bedtime, forKey: "dusk_bedtime") }
    }
    var bedtime: Date {
        get { access(keyPath: \.bedtime); return _bedtime }
        set { withMutation(keyPath: \.bedtime) { _bedtime = newValue } }
    }

    @ObservationIgnored private var _notificationsEnabled: Bool = true {
        didSet { UserDefaults.standard.set(_notificationsEnabled, forKey: "dusk_notif") }
    }
    var notificationsEnabled: Bool {
        get { access(keyPath: \.notificationsEnabled); return _notificationsEnabled }
        set { withMutation(keyPath: \.notificationsEnabled) { _notificationsEnabled = newValue } }
    }

    @ObservationIgnored private var _dimScreenOnWindDown: Bool = true {
        didSet { UserDefaults.standard.set(_dimScreenOnWindDown, forKey: "dusk_dim") }
    }
    var dimScreenOnWindDown: Bool {
        get { access(keyPath: \.dimScreenOnWindDown); return _dimScreenOnWindDown }
        set { withMutation(keyPath: \.dimScreenOnWindDown) { _dimScreenOnWindDown = newValue } }
    }

    @ObservationIgnored private var _groqAPIKey: String = "" {
        didSet { UserDefaults.standard.set(_groqAPIKey, forKey: "dusk_groq_key") }
    }
    var groqAPIKey: String {
        get { access(keyPath: \.groqAPIKey); return _groqAPIKey }
        set { withMutation(keyPath: \.groqAPIKey) { _groqAPIKey = newValue } }
    }

    @ObservationIgnored private var _bulbHost: String = "" {
        didSet {
            UserDefaults.standard.set(_bulbHost, forKey: "dusk_bulb_host")
            SmartLightService.shared.bulbHost = _bulbHost
        }
    }
    var bulbHost: String {
        get { access(keyPath: \.bulbHost); return _bulbHost }
        set { withMutation(keyPath: \.bulbHost) { _bulbHost = newValue } }
    }

    @ObservationIgnored private var _hasOnboarded: Bool = false {
        didSet { UserDefaults.standard.set(_hasOnboarded, forKey: "dusk_onboarded") }
    }
    var hasOnboarded: Bool {
        get { access(keyPath: \.hasOnboarded); return _hasOnboarded }
        set { withMutation(keyPath: \.hasOnboarded) { _hasOnboarded = newValue } }
    }

    /// Short anonymous ID written into study exports so files can be told apart
    /// without collecting names. Generated once, editable in Settings.
    @ObservationIgnored private var _participantID: String = "" {
        didSet { UserDefaults.standard.set(_participantID, forKey: "dusk_participant_id") }
    }
    var participantID: String {
        get { access(keyPath: \.participantID); return _participantID }
        set { withMutation(keyPath: \.participantID) { _participantID = newValue } }
    }

    @ObservationIgnored private var _sleepLogs: [SleepLog] = [] {
        didSet { StudyStore.save(_sleepLogs, collection: .sleepLogs) }
    }
    var sleepLogs: [SleepLog] {
        get { access(keyPath: \.sleepLogs); return _sleepLogs }
        set { withMutation(keyPath: \.sleepLogs) { _sleepLogs = newValue } }
    }

    @ObservationIgnored private var _routineItems: [RoutineItem] = [] {
        didSet { StudyStore.save(_routineItems, collection: .routineItems) }
    }
    var routineItems: [RoutineItem] {
        get { access(keyPath: \.routineItems); return _routineItems }
        set { withMutation(keyPath: \.routineItems) { _routineItems = newValue } }
    }

    @ObservationIgnored private var _checkIns: [CheckInEntry] = [] {
        didSet { StudyStore.save(_checkIns, collection: .checkIns) }
    }
    var checkIns: [CheckInEntry] {
        get { access(keyPath: \.checkIns); return _checkIns }
        set { withMutation(keyPath: \.checkIns) { _checkIns = newValue } }
    }

    @ObservationIgnored private var _decisionLog: [DecisionLogEntry] = [] {
        didSet { StudyStore.save(_decisionLog, collection: .decisionLog) }
    }
    var decisionLog: [DecisionLogEntry] {
        get { access(keyPath: \.decisionLog); return _decisionLog }
        set { withMutation(keyPath: \.decisionLog) { _decisionLog = newValue } }
    }
    
    @ObservationIgnored private var _events: [StudyEvent] = [] {
        didSet { StudyStore.save(_events, collection: .events) }
    }
    var events: [StudyEvent] {
        get { access(keyPath: \.events); return _events }
        set { withMutation(keyPath: \.events) { _events = newValue } }
    }
    
    init() {
        name                 = UserDefaults.standard.string(forKey: "dusk_name") ?? ""
        let storedBedtime    = UserDefaults.standard.object(forKey: "dusk_bedtime") as? Date
        bedtime              = storedBedtime ?? (Calendar.current.date(from: DateComponents(hour: 23, minute: 0)) ?? Date())
        notificationsEnabled = UserDefaults.standard.object(forKey: "dusk_notif") as? Bool ?? true
        dimScreenOnWindDown  = UserDefaults.standard.object(forKey: "dusk_dim") as? Bool ?? true
        groqAPIKey           = UserDefaults.standard.string(forKey: "dusk_groq_key") ?? ""
        bulbHost             = UserDefaults.standard.string(forKey: "dusk_bulb_host") ?? ""
        hasOnboarded         = UserDefaults.standard.bool(forKey: "dusk_onboarded")
        participantID        = UserDefaults.standard.string(forKey: "dusk_participant_id") ?? String(UUID().uuidString.prefix(8))

        // Load persisted study data. A missing/unreadable file comes back as
        // nil from StudyStore; routineItems alone falls back to .defaults —
        // the others fall back to empty, since there's no meaningful default.
        sleepLogs    = StudyStore.load(SleepLog.self, collection: .sleepLogs) ?? []
        checkIns     = StudyStore.load(CheckInEntry.self, collection: .checkIns) ?? []
        decisionLog  = StudyStore.load(DecisionLogEntry.self, collection: .decisionLog) ?? []
        events       = StudyStore.load(StudyEvent.self, collection: .events) ?? []
        routineItems = StudyStore.load(RoutineItem.self, collection: .routineItems) ?? RoutineItem.defaults
    }
}

extension UserProfile {
    /// Writes a participant's answer to "did this arrive at a good time?" back
    /// onto the matching decision-log entry. A no-op if the id isn't found.
    func recordTimingRating(for entryId: UUID, positive: Bool) {
        guard let index = decisionLog.firstIndex(where: { $0.id == entryId }) else { return }
        decisionLog[index].timingRatingPositive = positive
        decisionLog[index].timingRatingAnsweredAt = Date()
    }
}
extension UserProfile {
    /// The saved bedtime's hour and minute placed on today's date.
    var bedtimeToday: Date {
        let c = Calendar.current.dateComponents([.hour, .minute], from: bedtime)
        var d = Calendar.current.date(bySettingHour: c.hour ?? 23, minute: c.minute ?? 0, second: 0, of: Date()) ?? bedtime
        if d.timeIntervalSinceNow < -4 * 3600 { d = d.addingTimeInterval(86_400) }
        return d
    }
}

extension UserProfile {
    func logEvent(_ kind: StudyEventKind) {
        events.append(StudyEvent(kind: kind))
    }

    /// For the check-in prompt: logs at most once per calendar day, so
    /// reopening Home doesn't inflate the "prompts shown" count.
    func logEventOncePerDay(_ kind: StudyEventKind) {
        let cal = Calendar.current
        guard !events.contains(where: { $0.kind == kind && cal.isDateInToday($0.timestamp) }) else { return }
        logEvent(kind)
    }
}
