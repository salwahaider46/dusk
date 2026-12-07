import Foundation

/// Rule-based light plan built from the same context the decision engine uses.
/// Higher stress -> dimmer light. The light is set to turn off around bedtime.
struct LightPlan: Equatable {
    var brightness     : Int   // 1-100
    var offAfterMinutes: Int   // minutes after dimming until the light turns off

    static func make(stress: Int, minutesToBed: Int) -> LightPlan {
        let brightness: Int
        switch stress {
        case 4...: brightness = 10
        case 3:    brightness = 15
        default:   brightness = 20
        }
        return LightPlan(brightness: brightness,
                         offAfterMinutes: min(max(minutesToBed, 5), 60))
    }
}

extension UserProfile {
    /// Records that the participant tapped "Dim my lights" for this decision.
    func recordLightChoice(for entryId: UUID, accepted: Bool) {
        guard let i = decisionLog.firstIndex(where: { $0.id == entryId }) else { return }
        decisionLog[i].lightAccepted = accepted
    }
}
