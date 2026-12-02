import Foundation

/// Builds the participant-facing study export (CSV + JSON).
///
/// Deliberately only touches non-identifying study data: check-ins, the decision
/// log, sleep logs and routine items, plus the participant ID. It must never see
/// `groqAPIKey`, `bulbHost`, Govee credentials or the user's name — those live on
/// `UserProfile` but are never passed into `ExportBundle`.
struct StudyExporter {

    struct ExportBundle: Codable {
        var participantID : String
        var exportedAt     : Date
        var schemaVersion  : Int
        var checkIns       : [CheckInEntry]
        var decisionLog    : [DecisionLogEntry]
        var sleepLogs      : [SleepLog]
        var routineItems   : [RoutineItem]
        var events         : [StudyEvent] = []
    }

    static func makeBundle(
        participantID: String,
        checkIns: [CheckInEntry],
        decisionLog: [DecisionLogEntry],
        sleepLogs: [SleepLog],
        routineItems: [RoutineItem],
        events: [StudyEvent] = []
    ) -> ExportBundle {
        ExportBundle(
            participantID: participantID,
            exportedAt    : Date(),
            schemaVersion : StudyStore.currentSchemaVersion,
            checkIns      : checkIns,
            decisionLog   : decisionLog,
            sleepLogs     : sleepLogs,
            routineItems  : routineItems,
            events        : events
        )
    }

    static func jsonData(for bundle: ExportBundle) -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(bundle)
    }

    // MARK: - CSV (one row per decision-log entry)

    private static let csvHeader = [
        "participant_id", "entry_id", "timestamp", "rule_fired", "stress_level",
        "phone_use", "minutes_to_bed", "routine_text", "suppressed",
        "timing_rating", "timing_rating_answered_at"
    ].joined(separator: ",")

    static func csvString(for bundle: ExportBundle) -> String {
        let formatter = ISO8601DateFormatter()
        var rows = [csvHeader]
        for entry in bundle.decisionLog {
            let timingRating: String
            switch entry.timingRatingPositive {
            case .some(true):  timingRating = "positive"
            case .some(false): timingRating = "negative"
            case .none:        timingRating = ""
            }
            let fields = [
                bundle.participantID,
                entry.id.uuidString,
                formatter.string(from: entry.timestamp),
                entry.ruleFired,
                String(entry.stressLevel),
                entry.phoneUse,
                String(entry.minutesToBed),
                entry.routineText,
                String(entry.suppressed),
                timingRating,
                entry.timingRatingAnsweredAt.map { formatter.string(from: $0) } ?? ""
            ]
            rows.append(fields.map(csvEscape).joined(separator: ","))
        }
        return rows.joined(separator: "\r\n")
    }

    static func csvData(for bundle: ExportBundle) -> Data? {
        csvString(for: bundle).data(using: .utf8)
    }

    /// Quotes a CSV field and escapes embedded quotes if it contains a comma,
    /// quote, or newline; otherwise returns it unchanged.
    static func csvEscape(_ field: String) -> String {
        guard field.contains(",") || field.contains("\"") || field.contains("\n") || field.contains("\r") else {
            return field
        }
        let escaped = field.replacingOccurrences(of: "\"", with: "\"\"")
        return "\"\(escaped)\""
    }
}
