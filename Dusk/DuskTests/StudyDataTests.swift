//
//  StudyDataTests.swift
//  DuskTests
//
//  Covers the Foundation-only study-data layer (StudyStore, StudyExporter,
//  DecisionLogEntry's timing rating) so these can run off-device.

import Testing
import Foundation
@testable import Dusk

// MARK: - Test helpers

/// A fresh scratch directory per test, so StudyStore's `in:` parameter keeps
/// tests isolated from the real Documents directory and from each other.
private func makeTempDirectory() -> URL {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent("StudyDataTests-\(UUID().uuidString)", isDirectory: true)
    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

private func makeCheckIn() -> CheckInEntry {
    CheckInEntry(
        bedtime           : Date(timeIntervalSince1970: 1_700_000_000),
        stressLevel       : 3,
        phoneUse          : .medium,
        alreadyWindingDown: false,
        routineShown      : "box breathing",
        rulesFired        : ["within_60_min"]
    )
}

private func makeDecisionLogEntry() -> DecisionLogEntry {
    DecisionLogEntry(
        ruleFired   : "within_60_min",
        stressLevel : 4,
        phoneUse    : "High",
        minutesToBed: 42,
        routineText : "Try a 4-7-8 breathing exercise.",
        suppressed  : false
    )
}

private func makeSleepLog() -> SleepLog {
    SleepLog(date: Date(timeIntervalSince1970: 1_700_100_000), hoursSlept: 7.5, quality: 4, notes: "slept fine")
}

private func makeRoutineItem() -> RoutineItem {
    RoutineItem(time: Date(timeIntervalSince1970: 1_700_200_000), label: "10:00 - Dim Light", isEnabled: true, type: .dimLight)
}

// MARK: - StudyStore round-trip

struct StudyStoreRoundTripTests {

    @Test func checkInRoundTrips() {
        let dir = makeTempDirectory()
        let original = [makeCheckIn()]
        StudyStore.save(original, collection: .checkIns, in: dir)
        let loaded = StudyStore.load(CheckInEntry.self, collection: .checkIns, in: dir)
        #expect(loaded != nil)
        #expect(loaded?.count == 1)
        #expect(loaded?.first?.id == original.first?.id)
        #expect(loaded?.first?.stressLevel == 3)
        #expect(loaded?.first?.routineShown == "box breathing")
    }

    @Test func decisionLogEntryRoundTrips() {
        let dir = makeTempDirectory()
        let original = [makeDecisionLogEntry()]
        StudyStore.save(original, collection: .decisionLog, in: dir)
        let loaded = StudyStore.load(DecisionLogEntry.self, collection: .decisionLog, in: dir)
        #expect(loaded?.count == 1)
        #expect(loaded?.first?.ruleFired == "within_60_min")
        #expect(loaded?.first?.minutesToBed == 42)
        #expect(loaded?.first?.timingRatingPositive == nil)
        #expect(loaded?.first?.timingRatingAnsweredAt == nil)
    }

    @Test func sleepLogRoundTrips() {
        let dir = makeTempDirectory()
        let original = [makeSleepLog()]
        StudyStore.save(original, collection: .sleepLogs, in: dir)
        let loaded = StudyStore.load(SleepLog.self, collection: .sleepLogs, in: dir)
        #expect(loaded?.count == 1)
        #expect(loaded?.first?.hoursSlept == 7.5)
        #expect(loaded?.first?.quality == 4)
    }

    @Test func routineItemRoundTrips() {
        let dir = makeTempDirectory()
        let original = [makeRoutineItem()]
        StudyStore.save(original, collection: .routineItems, in: dir)
        let loaded = StudyStore.load(RoutineItem.self, collection: .routineItems, in: dir)
        #expect(loaded?.count == 1)
        #expect(loaded?.first?.label == "10:00 - Dim Light")
        #expect(loaded?.first?.type == .dimLight)
    }
}

// MARK: - Missing / corrupt file handling

struct StudyStoreDegradationTests {

    @Test func missingFileReturnsNil() {
        let dir = makeTempDirectory()
        let loaded = StudyStore.load(CheckInEntry.self, collection: .checkIns, in: dir)
        #expect(loaded == nil)
    }

    @Test func corruptFileReturnsNilNotCrash() throws {
        let dir = makeTempDirectory()
        let url = dir.appendingPathComponent("dusk_decisionlog.json")
        try "this is not json {{{".data(using: .utf8)!.write(to: url)
        let loaded = StudyStore.load(DecisionLogEntry.self, collection: .decisionLog, in: dir)
        #expect(loaded == nil)
    }

    @Test func wrongShapeFileReturnsNilNotCrash() throws {
        let dir = makeTempDirectory()
        let url = dir.appendingPathComponent("dusk_sleeplogs.json")
        try #"{"unexpected": "shape"}"#.data(using: .utf8)!.write(to: url)
        let loaded = StudyStore.load(SleepLog.self, collection: .sleepLogs, in: dir)
        #expect(loaded == nil)
    }

    @Test func emptySavedCollectionIsNotNil() {
        // Distinguishes "never saved" (nil) from "saved, but user emptied it" ([]),
        // which is what lets UserProfile fall back to RoutineItem.defaults only
        // when nothing was ever saved.
        let dir = makeTempDirectory()
        StudyStore.save([RoutineItem](), collection: .routineItems, in: dir)
        let loaded = StudyStore.load(RoutineItem.self, collection: .routineItems, in: dir)
        #expect(loaded != nil)
        #expect(loaded?.isEmpty == true)
    }
}

// MARK: - Timing rating stays nil until answered

struct TimingRatingTests {

    @Test func unansweredTimingRatingStaysNil() {
        let entry = makeDecisionLogEntry()
        #expect(entry.timingRatingPositive == nil)
        #expect(entry.timingRatingAnsweredAt == nil)
    }

    @Test func legacyEntryWithoutRatingKeysDecodesToNil() throws {
        // Simulates a decision-log entry written before timing ratings existed.
        let legacyJSON = """
        {
            "id": "\(UUID().uuidString)",
            "timestamp": "2026-01-01T00:00:00Z",
            "ruleFired": "within_60_min",
            "stressLevel": 2,
            "phoneUse": "Low",
            "minutesToBed": 30,
            "routineText": "Try journaling.",
            "suppressed": false
        }
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let entry = try decoder.decode(DecisionLogEntry.self, from: legacyJSON.data(using: .utf8)!)
        #expect(entry.timingRatingPositive == nil)
        #expect(entry.timingRatingAnsweredAt == nil)
    }

    @Test func answeredRatingRoundTrips() throws {
        var entry = makeDecisionLogEntry()
        entry.timingRatingPositive = true
        entry.timingRatingAnsweredAt = Date(timeIntervalSince1970: 1_700_300_000)

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let data = try encoder.encode(entry)
        let decoded = try decoder.decode(DecisionLogEntry.self, from: data)
        #expect(decoded.timingRatingPositive == true)
        #expect(decoded.timingRatingAnsweredAt == entry.timingRatingAnsweredAt)
    }
}

// MARK: - CSV escaping

struct StudyExporterCSVTests {

    @Test func plainFieldIsUnchanged() {
        #expect(StudyExporter.csvEscape("Try a breathing exercise") == "Try a breathing exercise")
    }

    @Test func fieldWithCommaIsQuoted() {
        #expect(StudyExporter.csvEscape("stretch, then breathe") == "\"stretch, then breathe\"")
    }

    @Test func fieldWithQuoteIsEscapedAndQuoted() {
        let input    = "say \"relax\" aloud"
        let expected = "\"say \"\"relax\"\" aloud\""
        #expect(StudyExporter.csvEscape(input) == expected)
    }

    @Test func fieldWithNewlineIsQuoted() {
        let field = "line one\nline two"
        let escaped = StudyExporter.csvEscape(field)
        #expect(escaped == "\"line one\nline two\"")
    }

    @Test func fullRowEscapesRoutineTextCorrectly() {
        var entry = makeDecisionLogEntry()
        entry.routineText = "Dim the lights, then say \"good night\"\nand breathe."
        let bundle = StudyExporter.makeBundle(
            participantID: "p1",
            checkIns: [],
            decisionLog: [entry],
            sleepLogs: [],
            routineItems: []
        )
        let csv = StudyExporter.csvString(for: bundle)
        // The row's own newline (inside the quoted field) means it won't split
        // cleanly on "\r\n" — check the escaped substring is present instead.
        let expectedField = "\"Dim the lights, then say \"\"good night\"\"\nand breathe.\""
        #expect(csv.contains(expectedField))
        #expect(csv.hasPrefix("participant_id,entry_id,"))
    }

    @Test func exportBundleExcludesSecrets() {
        // jsonData only ever sees the fields passed into makeBundle — groqAPIKey,
        // bulbHost, Govee credentials and the user's name are never part of it.
        let bundle = StudyExporter.makeBundle(
            participantID: "p1", checkIns: [], decisionLog: [], sleepLogs: [], routineItems: []
        )
        let data = StudyExporter.jsonData(for: bundle)
        #expect(data != nil)
        let text = String(data: data!, encoding: .utf8) ?? ""
        #expect(!text.contains("groqAPIKey"))
        #expect(!text.contains("bulbHost"))
    }
}
