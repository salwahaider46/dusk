import Foundation
import HealthKit

@Observable
final class HealthKitService {
    static let shared = HealthKitService()

    private let store = HKHealthStore()

    // Published state
    var isAuthorized     = false
    var lastNightSleep   : Double? = nil   // hours
    var latestHeartRate  : Double? = nil   // bpm
    var todaySteps       : Double? = nil   // step count
    var recentSleepLogs  : [SleepLog]      = []

    private init() {}

    // MARK: - Authorization

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func requestAuthorization() async {
        guard isAvailable else { return }

        let readTypes: Set<HKObjectType> = [
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .stepCount)!,
        ]

        do {
            try await store.requestAuthorization(toShare: Set<HKSampleType>(), read: readTypes)
            isAuthorized = true
            await fetchAll()
        } catch {
            isAuthorized = false
        }
    }

    // MARK: - Fetch all

    func fetchAll() async {
        async let sleep = fetchSleepData()
        async let hr    = fetchLatestHeartRate()
        async let steps = fetchTodaySteps()
        let (s, h, t)   = await (sleep, hr, steps)

        await MainActor.run {
            self.recentSleepLogs  = s
            self.lastNightSleep   = s.last?.hoursSlept
            self.latestHeartRate  = h
            self.todaySteps       = t
        }
    }

    // MARK: - Sleep

    private func fetchSleepData() async -> [SleepLog] {
        guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return [] }

        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let predicate    = HKQuery.predicateForSamples(withStart: sevenDaysAgo, end: Date())
        let sortDesc     = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        return await withCheckedContinuation { cont in
            let query = HKSampleQuery(
                sampleType  : type,
                predicate   : predicate,
                limit       : HKObjectQueryNoLimit,
                sortDescriptors: [sortDesc]
            ) { _, samples, _ in
                guard let samples = samples as? [HKCategorySample] else {
                    cont.resume(returning: [])
                    return
                }

                // Group by calendar day, sum asleep durations
                var byDay: [Date: TimeInterval] = [:]
                for sample in samples where sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue
                                                          || sample.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue
                                                          || sample.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue
                                                          || sample.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue {
                    let day = Calendar.current.startOfDay(for: sample.startDate)
                    byDay[day, default: 0] += sample.endDate.timeIntervalSince(sample.startDate)
                }

                let logs = byDay.map { day, duration in
                    SleepLog(date: day, hoursSlept: duration / 3600, quality: 3)
                }.sorted { $0.date < $1.date }

                cont.resume(returning: logs)
            }
            self.store.execute(query)
        }
    }

    // MARK: - Heart Rate

    private func fetchLatestHeartRate() async -> Double? {
        guard let type = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return nil }

        let sortDesc = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        return await withCheckedContinuation { cont in
            let query = HKSampleQuery(
                sampleType     : type,
                predicate      : nil,
                limit          : 1,
                sortDescriptors: [sortDesc]
            ) { _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    cont.resume(returning: nil)
                    return
                }
                let bpm = sample.quantity.doubleValue(for: .init(from: "count/min"))
                cont.resume(returning: bpm)
            }
            self.store.execute(query)
        }
    }

    // MARK: - Steps

    private func fetchTodaySteps() async -> Double? {
        guard let type = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return nil }

        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate  = HKQuery.predicateForSamples(withStart: startOfDay, end: Date())

        return await withCheckedContinuation { cont in
            let query = HKStatisticsQuery(
                quantityType               : type,
                quantitySamplePredicate    : predicate,
                options                    : .cumulativeSum
            ) { _, stats, _ in
                cont.resume(returning: stats?.sumQuantity()?.doubleValue(for: .count()))
            }
            self.store.execute(query)
        }
    }

    // MARK: - Derived signals for JITAI

    /// Estimated stress hint from resting heart rate (simple heuristic)
    var heartRateStressHint: Int? {
        guard let bpm = latestHeartRate else { return nil }
        switch bpm {
        case ..<60:  return 1
        case 60..<75: return 2
        case 75..<85: return 3
        case 85..<95: return 4
        default:      return 5
        }
    }

    /// Whether the user was physically active today (>5000 steps)
    var wasActiveToday: Bool {
        (todaySteps ?? 0) > 5000
    }
}
