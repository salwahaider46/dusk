import Foundation

/// Which on-disk collection a `StudyStore` call reads or writes.
enum StudyCollection: String {
    case checkIns     = "checkins"
    case decisionLog  = "decisionlog"
    case sleepLogs    = "sleeplogs"
    case routineItems = "routineitems"
    case events       = "events"
}

/// JSON persistence for study data (check-ins, decision log, sleep logs, routine items).
///
/// Kept on disk in the app's Documents directory rather than UserDefaults, since
/// `decisionLog` grows unbounded over the course of the pilot. Foundation-only
/// (no SwiftUI/UIKit) so it can be unit tested off-device.
struct StudyStore {

    /// Bump this if the on-disk shape of a collection ever changes incompatibly.
    static let currentSchemaVersion = 1

    private struct Envelope<T: Codable>: Codable {
        var schemaVersion: Int
        var items: [T]
    }

    /// The app's real Documents directory. Tests pass their own `directory` instead.
    static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
    }

    private static func fileURL(for collection: StudyCollection, in directory: URL) -> URL {
        directory.appendingPathComponent("dusk_\(collection.rawValue).json")
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    private static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    /// Loads a collection from disk.
    ///
    /// Returns `nil` when there is no saved file yet, or when the file can't be
    /// read or decoded (missing, corrupt, wrong shape) — it never throws into the
    /// UI. This lets callers that have a non-empty default (e.g. `RoutineItem.defaults`)
    /// tell "never saved" apart from "saved, but the user emptied it" by writing
    /// `StudyStore.load(...) ?? someDefault` vs. `?? []`.
    static func load<T: Codable>(
        _ type: T.Type,
        collection: StudyCollection,
        in directory: URL = StudyStore.documentsDirectory
    ) -> [T]? {
        let url = fileURL(for: collection, in: directory)
        guard let data = try? Data(contentsOf: url) else { return nil }
        guard let envelope = try? makeDecoder().decode(Envelope<T>.self, from: data) else { return nil }
        return envelope.items
    }

    /// Saves a collection to disk atomically, as its own file.
    ///
    /// A failed write is swallowed, never thrown into the UI — the caller's
    /// in-memory array stays the source of truth either way, so nothing is lost.
    static func save<T: Codable>(
        _ items: [T],
        collection: StudyCollection,
        in directory: URL = StudyStore.documentsDirectory
    ) {
        let envelope = Envelope(schemaVersion: currentSchemaVersion, items: items)
        guard let data = try? makeEncoder().encode(envelope) else { return }
        let url = fileURL(for: collection, in: directory)
        try? data.write(to: url, options: .atomic)
    }
}
