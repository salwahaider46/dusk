import SwiftUI

struct StatsView: View {
    @Environment(UserProfile.self) private var profile
    @State private var period: Period = .week
    @State private var showAddLog  = false
    private let hk = HealthKitService.shared

    enum Period: String, CaseIterable {
        case week = "Week", month = "Month", year = "Year"
    }

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Title
                    Text("Your Sleep Journey")
                        .font(DuskTheme.headingFont())
                        .foregroundColor(DuskTheme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)

                    // Period picker
                    HStack(spacing: 0) {
                        ForEach(Period.allCases, id: \.self) { p in
                            Button {
                                period = p
                            } label: {
                                Text(p.rawValue)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(
                                        period == p ? DuskTheme.textPrimary : DuskTheme.textSecondary
                                    )
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        period == p ? DuskTheme.segmentActive : Color.clear
                                    )
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .background(DuskTheme.cardBackground)
                    .clipShape(Capsule())
                    .padding(.horizontal, DuskTheme.padding)

                    // HealthKit sync banner
                    if hk.isAvailable && !hk.recentSleepLogs.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.red)
                                .font(.system(size: 12))
                            Text("Sleep data synced from Apple Health")
                                .font(DuskTheme.captionFont())
                                .foregroundColor(DuskTheme.textSecondary)
                        }
                        .padding(.horizontal, DuskTheme.padding)
                    }

                    // Bar chart
                    SleepBarChart(logs: filteredLogs)
                        .frame(height: 160)
                        .padding(.horizontal, DuskTheme.padding)

                    // HealthKit summary cards
                    if hk.isAvailable {
                        HStack(spacing: 12) {
                            if let hrs = hk.lastNightSleep {
                                healthCard(icon: "moon.zzz.fill", value: String(format: "%.1f h", hrs), label: "Last night")
                            }
                            if let bpm = hk.latestHeartRate {
                                healthCard(icon: "heart.fill", value: "\(Int(bpm)) bpm", label: "Heart rate")
                            }
                            if let steps = hk.todaySteps {
                                healthCard(icon: "figure.walk", value: "\(Int(steps))", label: "Steps today")
                            }
                        }
                        .padding(.horizontal, DuskTheme.padding)
                    }

                    // Add Sleep Log button
                    Button {
                        showAddLog = true
                    } label: {
                        Text("Add Sleep Log")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(DuskTheme.textDark)
                            .duskPillButton()
                    }
                    .frame(maxWidth: .infinity)

                    // AI insights
                    VStack(alignment: .leading, spacing: 10) {
                        Text("AI Insight and Trends")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(DuskTheme.textPrimary)

                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "sparkles")
                                .foregroundColor(DuskTheme.textSecondary)
                            Text(aiInsight)
                                .font(DuskTheme.captionFont())
                                .foregroundColor(DuskTheme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(DuskTheme.padding)
                    .duskCard()
                    .padding(.horizontal, DuskTheme.padding)

                    Spacer(minLength: 100)
                }
            }
        }
        .sheet(isPresented: $showAddLog) {
            AddSleepLogView()
        }
        .onAppear {
            // Merge HealthKit sleep data into profile logs (no duplicates)
            Task {
                await hk.fetchAll()
                let hkDays = Set(profile.sleepLogs.map { Calendar.current.startOfDay(for: $0.date) })
                for log in hk.recentSleepLogs where !hkDays.contains(Calendar.current.startOfDay(for: log.date)) {
                    profile.sleepLogs.append(log)
                }
            }
        }
    }

    // Merges manual + HealthKit logs, filtered by period
    private var filteredLogs: [SleepLog] {
        let now = Date()
        let cal = Calendar.current
        let all = profile.sleepLogs
        return all.filter { log in
            switch period {
            case .week:  return cal.isDate(log.date, equalTo: now, toGranularity: .weekOfYear)
            case .month: return cal.isDate(log.date, equalTo: now, toGranularity: .month)
            case .year:  return cal.isDate(log.date, equalTo: now, toGranularity: .year)
            }
        }.sorted { $0.date < $1.date }
    }

    private var aiInsight: String {
        let logs = profile.sleepLogs
        guard !logs.isEmpty else {
            if hk.isAvailable {
                return "Connect Apple Health to auto-import your sleep data, or add a log manually."
            }
            return "No sleep data yet. Add your first sleep log to get personalized insights."
        }
        let avg = logs.map(\.hoursSlept).reduce(0, +) / Double(logs.count)
        if let bpm = hk.latestHeartRate, bpm > 85 {
            return "Your heart rate (\(Int(bpm)) bpm) suggests some tension tonight. Try a breathing exercise before bed."
        }
        if avg >= 7 {
            return "Great job! You're averaging \(String(format: "%.1f", avg)) hours. Keep it up for optimal health."
        } else {
            return "You're averaging \(String(format: "%.1f", avg)) hours. Try to aim for 7–9 hours for better rest."
        }
    }

    private func healthCard(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(DuskTheme.buttonLight)
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(DuskTheme.textPrimary)
            Text(label)
                .font(DuskTheme.captionFont())
                .foregroundColor(DuskTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(DuskTheme.cardBackground)
        .cornerRadius(DuskTheme.cornerRadius)
    }
}

// MARK: - Simple bar chart

private struct SleepBarChart: View {
    let logs: [SleepLog]

    private let targetHours: Double = 8

    var body: some View {
        GeometryReader { geo in
            if logs.isEmpty {
                Text("No data yet")
                    .font(DuskTheme.captionFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(logs) { log in
                        let pct = min(log.hoursSlept / targetHours, 1.0)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(DuskTheme.buttonLight.opacity(0.85))
                            .frame(
                                width: max(10, (geo.size.width - CGFloat(logs.count - 1) * 8) / CGFloat(logs.count)),
                                height: geo.size.height * pct
                            )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
    }
}
