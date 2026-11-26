import Foundation

enum PhoneUseLevel: String, CaseIterable, Codable {
    case low    = "Low"
    case medium = "Medium"
    case high   = "High"
}

struct CheckInEntry: Identifiable, Codable {
    var id                 = UUID()
    var date               = Date()
    var bedtime            : Date
    var stressLevel        : Int            // 1–5
    var phoneUse           : PhoneUseLevel
    var alreadyWindingDown : Bool
    var routineShown       : String = ""
    var rulesFired         : [String] = []
}
