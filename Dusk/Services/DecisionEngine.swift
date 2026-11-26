import Foundation

final class DecisionEngine {
    static let shared = DecisionEngine()
    private init() {}

    // JITAI: reschedules all routine notifications from the user's current routine
    func scheduleAll(for profile: UserProfile) {
        guard profile.notificationsEnabled else {
            NotificationService.shared.cancelAll()
            return
        }
        NotificationService.shared.cancelAll()
        for item in profile.routineItems where item.isEnabled {
            let (title, body) = notificationContent(for: item.type)
            NotificationService.shared.schedule(
                title: title,
                body:  body,
                at:    item.time,
                id:    "dusk_routine_\(item.id.uuidString)"
            )
        }
    }

    private func notificationContent(for type: RoutineType) -> (String, String) {
        switch type {
        case .reminder:
            return ("Time to wind down 🌙", "Your bedtime routine starts now.")
        case .dimLight:
            return ("Dim your lights", "Reducing light helps your body prepare for sleep.")
        case .windDown:
            return ("Wind-down time", "Open Dusk for calming sounds and sleep stories.")
        case .targetSleep:
            return ("Bedtime", "Time to sleep. Good night! 💤")
        }
    }

    // Rule: suggest starting wind-down within 90 minutes of bedtime
    func shouldSuggestWindDown(bedtime: Date) -> Bool {
        let now      = Date()
        let interval = bedtime.timeIntervalSince(now)
        return interval > 0 && interval <= 90 * 60
    }
}
