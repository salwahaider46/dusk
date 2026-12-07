import Foundation

struct DecisionLogEntry: Identifiable, Codable {
    var id           = UUID()
    var timestamp    = Date()
    var ruleFired    : String  // "already_winding_down" | "within_60_min" | "early_evening"
    var stressLevel  : Int
    var phoneUse     : String
    var minutesToBed : Int
    var routineText  : String
    var suppressed   : Bool    // true = nudge was suppressed

    // Optional so existing/unanswered entries stay valid — unanswered is a
    // valid, expected state, not a blocker.
    var timingRatingPositive   : Bool? = nil  // true = "good time", false = "bad time"
    var timingRatingAnsweredAt : Date? = nil
    // Rule-based light plan for this decision. nil = no plan made.
    var lightBrightness      : Int?  = nil
    var lightOffAfterMinutes : Int?  = nil
    var lightAccepted        : Bool? = nil   // true = tapped "Dim my lights"
}
