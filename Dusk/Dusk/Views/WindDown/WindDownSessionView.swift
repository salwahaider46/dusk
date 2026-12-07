import SwiftUI

struct WindDownSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(UserProfile.self) private var profile

    @State private var selectedTab      : SessionTab         = .sounds
    @State private var aiPrompt         : String             = ""
    @State private var aiReply          : String             = ""
    @State private var isGenerating     : Bool               = false
    @State private var showBreathing    : BreathPattern?     = nil
    @State private var showMeditation   : Bool               = false
    @State private var started = false
    @State private var lightStatus = ""
    private let audio = AudioService.shared

    enum SessionTab: String, CaseIterable {
        case sounds  = "Sounds"
        case breathe = "Breathe"
        case stories = "Meditate"
        case tips    = "Tips"
    }

    private let tips: [String] = [
        "Avoid screens 30 minutes before bed to help melatonin production.",
        "Keep your bedroom cool — around 65–68°F (18–20°C) is ideal.",
        "Write down tomorrow's tasks now so your mind can let go.",
        "Dim lights an hour before bed to signal sleep time to your brain.",
        "A warm shower 1–2 hours before bed can lower your core temperature and trigger sleepiness.",
        "Avoid caffeine after 2 pm — it has a half-life of 5–6 hours.",
        "Journaling for 5 minutes reduces bedtime cognitive arousal.",
    ]

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                tabBar
                    .padding(.bottom, 12)
                if !lightStatus.isEmpty {
                    Text(lightStatus)
                        .font(DuskTheme.captionFont())
                        .foregroundColor(DuskTheme.textSecondary)
                        .padding(.bottom, 8)
                }
                ScrollView {
                    VStack(spacing: 12) {
                        switch selectedTab {
                        case .sounds:  soundsTab
                        case .breathe: breatheTab
                        case .stories: meditateTab
                        case .tips:    tipsTab
                        }
                    }
                    .padding(.horizontal, DuskTheme.padding)
                    .padding(.bottom, 20)
                }

                if selectedTab == .sounds {
                    aiBar
                        .padding(.bottom, 20)
                }
            }
        }
        .onDisappear { audio.stop() }
        .onAppear {
            guard !started else { return }
            started = true
            if profile.dimScreenOnWindDown { BrightnessService.shared.dim() }
            Task {
                guard SmartLightService.shared.isConnected else { return }
                lightStatus = "Dimming your light…"
                let ok = await SmartLightService.shared.dimAndWarm()
                lightStatus = ok ? "Light dimmed" : "Couldn't reach your light"
            }
        }
        .fullScreenCover(item: $showBreathing) { pattern in
            BreathingView(pattern: pattern)
        }
        .fullScreenCover(isPresented: $showMeditation) {
            MeditationPickerView()
        }
    }
    private func endSession() {
        audio.stop()
        BrightnessService.shared.restore()
        Task { await SmartLightService.shared.turnOff() }
        dismiss()
    }	
    // MARK: - Header

    private var header: some View {
        HStack {
            Spacer()
            Button { endSession() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundColor(DuskTheme.textSecondary)
            }
            .padding(.trailing, DuskTheme.padding)
            .padding(.top, 56)
        }
        .overlay(
            Text("Get Ready for Sleep")
                .font(DuskTheme.headingFont())
                .foregroundColor(DuskTheme.textPrimary)
                .padding(.top, 60)
        )
        .padding(.bottom, 8)
    }

    // MARK: - Tab bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(SessionTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation { selectedTab = tab }
                    if tab != .sounds { audio.stop() }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: tabIcon(tab)).font(.system(size: 12))
                        Text(tab.rawValue).font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(selectedTab == tab ? DuskTheme.textPrimary : DuskTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(selectedTab == tab ? DuskTheme.segmentActive : Color.clear)
                    .clipShape(Capsule())
                }
            }
        }
        .background(DuskTheme.cardBackground)
        .clipShape(Capsule())
        .padding(.horizontal, DuskTheme.padding)
    }

    // MARK: - Sounds tab

    private var soundsTab: some View {
        VStack(spacing: 12) {
            // Volume slider
            HStack(spacing: 10) {
                Image(systemName: "speaker.fill")
                    .foregroundColor(DuskTheme.textSecondary)
                    .font(.system(size: 12))
                Slider(value: Binding(
                    get: { Double(audio.volume) },
                    set: { audio.volume = Float($0) }
                ), in: 0...1)
                .tint(DuskTheme.buttonLight)
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(DuskTheme.textSecondary)
                    .font(.system(size: 12))
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)

            ForEach(SoundType.allCases) { sound in
                SoundRow(
                    sound    : sound,
                    isPlaying: audio.currentSound == sound && audio.isPlaying
                ) {
                    audio.toggle(sound)
                }
            }
        }
    }

    // MARK: - Breathe tab

    private var breatheTab: some View {
        VStack(spacing: 12) {
            Text("Choose a breathing pattern")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DuskTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(BreathPattern.all) { pattern in
                Button {
                    showBreathing = pattern
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(DuskTheme.toggleTint.opacity(0.2))
                                .frame(width: 44, height: 44)
                            Image(systemName: "wind")
                                .foregroundColor(DuskTheme.toggleTint)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(pattern.name)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(DuskTheme.textPrimary)
                            Text(pattern.description)
                                .font(DuskTheme.captionFont())
                                .foregroundColor(DuskTheme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13))
                            .foregroundColor(DuskTheme.textSecondary)
                    }
                    .padding(14)
                    .background(DuskTheme.cardBackground)
                    .cornerRadius(DuskTheme.cornerRadius)
                }
            }
        }
    }

    // MARK: - Meditate tab

    private var meditateTab: some View {
        VStack(spacing: 12) {
            Text("Guided sessions")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DuskTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(MeditationSession.all) { session in
                Button {
                    showMeditation = true
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(DuskTheme.buttonLight.opacity(0.2))
                                .frame(width: 44, height: 44)
                            Image(systemName: session.icon)
                                .foregroundColor(DuskTheme.buttonLight)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(session.title)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(DuskTheme.textPrimary)
                            Text("\(session.duration / 60) min")
                                .font(DuskTheme.captionFont())
                                .foregroundColor(DuskTheme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 26))
                            .foregroundColor(DuskTheme.buttonLight.opacity(0.8))
                    }
                    .padding(14)
                    .background(DuskTheme.cardBackground)
                    .cornerRadius(DuskTheme.cornerRadius)
                }
            }
        }
    }

    // MARK: - Tips tab

    private var tipsTab: some View {
        VStack(spacing: 10) {
            ForEach(tips, id: \.self) { tip in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "moon.stars")
                        .foregroundColor(DuskTheme.buttonLight)
                        .padding(.top, 2)
                    Text(tip)
                        .font(DuskTheme.bodyFont())
                        .foregroundColor(DuskTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .duskCard()
            }
        }
    }

    // MARK: - AI prompt bar

    private var aiBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ask Dusk for an idea")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DuskTheme.textSecondary)
                .padding(.horizontal, DuskTheme.padding)

            if !aiReply.isEmpty {
                Text(aiReply)
                    .font(DuskTheme.captionFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .padding(.horizontal, DuskTheme.padding)
                    .transition(.opacity)
            }

            HStack(spacing: 12) {
                TextField("e.g. something calming for a busy mind", text: $aiPrompt)
                    .font(DuskTheme.bodyFont())
                    .foregroundColor(DuskTheme.textDark)
                    .padding(12)
                    .background(DuskTheme.inputBackground)
                    .cornerRadius(DuskTheme.cornerRadius)

                Button {
                    sendAIPrompt()
                } label: {
                    if isGenerating {
                        ProgressView().tint(DuskTheme.buttonLight)
                            .frame(width: 32, height: 32)
                    } else {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(aiPrompt.isEmpty ? DuskTheme.textSecondary : DuskTheme.buttonLight)
                    }
                }
                .disabled(aiPrompt.isEmpty || isGenerating)
            }
            .padding(.horizontal, DuskTheme.padding)
        }
    }

    private func sendAIPrompt() {
        guard !aiPrompt.isEmpty else { return }
        isGenerating = true
        let prompt       = aiPrompt
        aiPrompt         = ""
        let stress       = HealthKitService.shared.heartRateStressHint ?? 2
        let minutesToBed = Int(max(0, profile.bedtimeToday.timeIntervalSince(Date()) / 60))

        Task {
            let reply = await RoutineGeneratorService.shared.generate(
                stress      : stress,
                phoneUse    : .medium,
                minutesToBed: minutesToBed,
                apiKey      : profile.groqAPIKey,
                userMessage : prompt
            )
            await MainActor.run {
                withAnimation { aiReply = reply }
                isGenerating = false
            }
        }
    }

    private func tabIcon(_ tab: SessionTab) -> String {
        switch tab {
        case .sounds:  return "music.note"
        case .breathe: return "wind"
        case .stories: return "brain.head.profile"
        case .tips:    return "lightbulb"
        }
    }
}

// MARK: - Sound row

private struct SoundRow: View {
    let sound    : SoundType
    let isPlaying: Bool
    let onTap    : () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(isPlaying ? DuskTheme.toggleTint : DuskTheme.tabSelected)
                        .frame(width: 44, height: 44)
                    Image(systemName: sound.icon)
                        .foregroundColor(.white)
                        .font(.system(size: 18))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(sound.rawValue)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(DuskTheme.textPrimary)
                    Text(sound.subtitle)
                        .font(DuskTheme.captionFont())
                        .foregroundColor(DuskTheme.textSecondary)
                }

                Spacer()

                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 18))
                    .foregroundColor(isPlaying ? DuskTheme.toggleTint : DuskTheme.textSecondary)

                if isPlaying {
                    SoundWaveAnimation()
                }
            }
            .padding(14)
            .background(DuskTheme.cardBackground)
            .cornerRadius(DuskTheme.cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: DuskTheme.cornerRadius)
                    .stroke(isPlaying ? DuskTheme.toggleTint.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
        }
    }
}

// MARK: - Animated sound wave indicator

private struct SoundWaveAnimation: View {
    @State private var animate = false

    private let barCount = 4
    private let heights: [CGFloat] = [8, 16, 12, 18]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<barCount, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(DuskTheme.toggleTint)
                    .frame(width: 3, height: animate ? heights[i] : 4)
                    .animation(
                        .easeInOut(duration: 0.4 + Double(i) * 0.1)
                        .repeatForever(autoreverses: true),
                        value: animate
                    )
            }
        }
        .frame(height: 20)
        .onAppear { animate = true }
    }
}
