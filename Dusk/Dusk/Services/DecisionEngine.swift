import Foundation

// MARK: - JITAI outcome

enum JITAIDecision {
    case suppress                     // user already winding down — no nudge
    case presentNow(routine: String, entryId: UUID)  // ≤60 min to bed — show routine immediately
    case scheduleReminder(at: Date)   // early evening — set a later notification
}

// MARK: - Engine

final class DecisionEngine {
    static let shared = DecisionEngine()
    private init() {}

    // MARK: Core JITAI evaluation (called after check-in submission)

    func evaluate(checkIn: CheckInEntry, profile: UserProfile) async -> JITAIDecision {
        let now          = Date()
        let minutesToBed = Int(checkIn.bedtime.timeIntervalSince(now) / 60)

        // Rule 1: Already winding down → suppress nudge
        if checkIn.alreadyWindingDown {
            profile.decisionLog.append(DecisionLogEntry(
                ruleFired   : "already_winding_down",
                stressLevel : checkIn.stressLevel,
                phoneUse    : checkIn.phoneUse.rawValue,
                minutesToBed: minutesToBed,
                routineText : "",
                suppressed  : true
            ))
            return .suppress
        }

        // Rule 2: Within 60 minutes of bedtime → present routine now
        if minutesToBed <= 60 && minutesToBed >= 0 {
            let routine = await RoutineGeneratorService.shared.generate(
                stress      : checkIn.stressLevel,
                phoneUse    : checkIn.phoneUse,
                minutesToBed: minutesToBed,
                apiKey      : profile.groqAPIKey
            )
            var entry = DecisionLogEntry(
                ruleFired   : "within_60_min",
                stressLevel : checkIn.stressLevel,
                phoneUse    : checkIn.phoneUse.rawValue,
                minutesToBed: minutesToBed,
                routineText : routine,
                suppressed  : false
            )
            let plan = LightPlan.make(stress: checkIn.stressLevel, minutesToBed: minutesToBed)
            entry.lightBrightness      = plan.brightness
            entry.lightOffAfterMinutes = plan.offAfterMinutes
            profile.decisionLog.append(entry)
            return .presentNow(routine: routine, entryId: entry.id)
        }

        // Rule 3: Early evening → schedule a reminder 45 min before confirmed bedtime
        let reminderAt = checkIn.bedtime.addingTimeInterval(-45 * 60)
        profile.decisionLog.append(DecisionLogEntry(
            ruleFired   : "early_evening",
            stressLevel : checkIn.stressLevel,
            phoneUse    : checkIn.phoneUse.rawValue,
            minutesToBed: minutesToBed,
            routineText : "",
            suppressed  : false
        ))
        NotificationService.shared.schedule(
            title: "Time to wind down 🌙",
            body : "Your bedtime is in 45 minutes. Open Dusk to start your routine.",
            at   : reminderAt,
            id   : "dusk_jitai_reminder"
        )
        return .scheduleReminder(at: reminderAt)
    }

    // MARK: Schedule all routine + check-in notifications

    func scheduleAll(for profile: UserProfile) {
        guard profile.notificationsEnabled else {
            NotificationService.shared.cancelAll()
            return
        }
        NotificationService.shared.cancelAll()

        // 90-min check-in notification
        let checkInTime = profile.bedtime.addingTimeInterval(-90 * 60)
        NotificationService.shared.schedule(
            title: "Evening check-in 🌙",
            body : "Quick check-in before bed — open Dusk.",
            at   : checkInTime,
            id   : "dusk_checkin"
        )

        // Per-item routine reminders
        for item in profile.routineItems where item.isEnabled {
            let (title, body) = notifContent(for: item.type)
            NotificationService.shared.schedule(
                title: title, body: body,
                at: item.time, id: "dusk_routine_\(item.id.uuidString)"
            )
        }
    }

    private func notifContent(for type: RoutineType) -> (String, String) {
        switch type {
        case .reminder:    return ("Time to wind down 🌙", "Your bedtime routine starts now.")
        case .dimLight:    return ("Dim your lights", "Reducing light helps your body prepare for sleep.")
        case .windDown:    return ("Wind-down time", "Open Dusk for calming sounds and sleep stories.")
        case .targetSleep: return ("Bedtime 💤", "Time to sleep. Good night!")
        }
    }
}
