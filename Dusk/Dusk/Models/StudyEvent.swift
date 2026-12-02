import Foundation

enum StudyEventKind: String, Codable {
    case checkInPromptShown  = "checkin_prompt_shown"
    case routineStarted      = "routine_started"
    case routineCompletedYes = "routine_completed_yes"
    case routineCompletedNo  = "routine_completed_no"
}

struct StudyEvent: Identifiable, Codable {
    var id        = UUID()
    var timestamp = Date()
    var kind      : StudyEventKind
}
