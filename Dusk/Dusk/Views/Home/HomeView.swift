import SwiftUI

struct HomeView: View {
    @Environment(UserProfile.self) private var profile
    @Binding var selectedTab: Int
    @State private var showWindDownSession = false
    @State private var showCheckIn         = false
    @State private var showFinishPrompt    = false
    @State private var aiInsight           : String = ""
    @State private var loadingInsight      = false

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Moon icon
                Image(systemName: "moon")
                    .font(.system(size: 90, weight: .thin))
                    .foregroundColor(DuskTheme.textPrimary)
                    .padding(.bottom, 32)

                // Greeting
                Text(greeting)
                    .font(DuskTheme.headingFont())
                    .foregroundColor(DuskTheme.textPrimary)

                Text(profile.name.isEmpty ? "Welcome" : profile.name)
                    .font(DuskTheme.bodyFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .padding(.top, 4)

                // Context hint (shows when it's close to bedtime)
                if let hint = contextHint {
                    Text(hint)
                        .font(DuskTheme.captionFont())
                        .foregroundColor(DuskTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 16)
                }

                // AI insight card
                if loadingInsight {
                    ProgressView()
                        .tint(DuskTheme.textSecondary)
                        .padding(.top, 24)
                } else if !aiInsight.isEmpty {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "sparkles")
                            .foregroundColor(DuskTheme.buttonLight)
                            .font(.system(size: 14))
                            .padding(.top, 2)
                        Text(aiInsight)
                            .font(DuskTheme.captionFont())
                            .foregroundColor(DuskTheme.textSecondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(DuskTheme.cardBackground)
                    .cornerRadius(DuskTheme.cornerRadius)
                    .padding(.horizontal, DuskTheme.padding)
                    .padding(.top, 20)
                    .transition(.opacity)
                }

                Spacer()

                VStack(spacing: 14) {
                    // Check-in button (shown 90 min before bedtime)
                    if shouldShowCheckIn {
                        Button {
                            showCheckIn = true
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "checkmark.bubble")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("Evening Check-In")
                                    .font(.system(size: 17, weight: .semibold))
                            }
                            .foregroundColor(DuskTheme.textDark)
                            .duskPillButton()
                        }
                        .onAppear { profile.logEventOncePerDay(.checkInPromptShown) }
                    }

                    // Start Wind Down
                    Button {
                        profile.logEvent(.routineStarted)
                        showWindDownSession = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "zzz")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Start Wind Down")
                                .font(.system(size: 17, weight: .semibold))
                        }
                        .foregroundColor(DuskTheme.textDark)
                        .duskPillButton(dark: false)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .sheet(isPresented: $showCheckIn) {
            CheckInView(profile: profile)
                .environment(profile)
        }
        .fullScreenCover(isPresented: $showWindDownSession, onDismiss: {
            showFinishPrompt = true
        }) {
            WindDownSessionView()
                .environment(profile)
        }
        .confirmationDialog("Did you finish your routine?",
                            isPresented: $showFinishPrompt,
                            titleVisibility: .visible) {
            Button("Yes, I finished") { profile.logEvent(.routineCompletedYes) }
            Button("Not really")      { profile.logEvent(.routineCompletedNo) }
            Button("Skip", role: .cancel) { }
        }
        .onAppear { loadAIInsight() }
    }

    private func loadAIInsight() {
        guard !profile.groqAPIKey.trimmingCharacters(in: .whitespaces).isEmpty,
              aiInsight.isEmpty, !loadingInsight else { return }
        loadingInsight = true
        let hk = HealthKitService.shared
        Task {
            let insight = await RoutineGeneratorService.shared.generateInsight(
                sleep    : hk.lastNightSleep,
                heartRate: hk.latestHeartRate,
                steps    : hk.todaySteps,
                apiKey   : profile.groqAPIKey
            )
            await MainActor.run {
                withAnimation { aiInsight = insight }
                loadingInsight = false
            }
        }
    }

    // MARK: - Helpers

    private var shouldShowCheckIn: Bool {
        let mins = profile.bedtimeToday.timeIntervalSince(Date()) / 60
        // Show check-in button within 90–0 minutes of bedtime, once per evening
        guard mins >= 0 && mins <= 90 else { return false }
        let today = Calendar.current.startOfDay(for: Date())
        return !profile.checkIns.contains { Calendar.current.startOfDay(for: $0.date) == today }
    }

    private var contextHint: String? {
        let mins = Int(profile.bedtimeToday.timeIntervalSince(Date()) / 60)
        if mins > 0 && mins <= 90 {
            return "Your bedtime is in \(mins) minute\(mins == 1 ? "" : "s")."
        }
        return nil
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default:     return "Good Evening"
        }
    }
}
