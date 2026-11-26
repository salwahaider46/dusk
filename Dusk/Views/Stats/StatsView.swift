import SwiftUI

struct StatsView: View {
    @Environment(UserProfile.self) private var profile
    @State private var period: Period = .week
    @State private var showAddLog  = false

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

                    // Bar chart
                    SleepBarChart(logs: filteredLogs)
                        .frame(height: 160)
                        .padding(.horizontal, DuskTheme.padding)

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
    }

    private var filteredLogs: [SleepLog] {
        let now = Date()
        let cal = Calendar.current
        return profile.sleepLogs.filter { log in
            switch period {
            case .week:
                return cal.isDate(log.date, equalTo: now, toGranularity: .weekOfYear)
            case .month:
                return cal.isDate(log.date, equalTo: now, toGranularity: .month)
            case .year:
                return cal.isDate(log.date, equalTo: now, toGranularity: .year)
            }
        }
    }

    private var aiInsight: String {
        guard !profile.sleepLogs.isEmpty else {
            return "No sleep data yet. Add your first sleep log to get personalized insights."
        }
        let avg = profile.sleepLogs.map(\.hoursSlept).reduce(0, +) / Double(profile.sleepLogs.count)
        if avg >= 7 {
            return "Great job! You're averaging \(String(format: "%.1f", avg)) hours. Keep it up for optimal health."
        } else {
            return "You're averaging \(String(format: "%.1f", avg)) hours. Try to aim for 7–9 hours for better rest."
        }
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
