import SwiftUI

struct CheckInView: View {
    @Environment(UserProfile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    // Form state
    @State private var bedtime             : Date
    @State private var stressLevel         : Int           = 2
    @State private var phoneUse            : PhoneUseLevel = .low
    @State private var alreadyWindingDown  : Bool          = false

    // Result state
    @State private var isLoading        = false
    @State private var decision         : JITAIDecision? = nil
    @State private var timingRatingGiven = false
    @State private var lightDimmed = false
    
    init(profile: UserProfile) {
        _bedtime = State(initialValue: profile.bedtimeToday)
        // Pre-fill stress from heart rate if available
        if let hint = HealthKitService.shared.heartRateStressHint {
            _stressLevel = State(initialValue: hint)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()

                if let decision {
                    decisionView(decision)
                } else {
                    formView
                }
            }
            .navigationTitle("Evening Check-In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") { dismiss() }
                        .foregroundColor(DuskTheme.textSecondary)
                }
            }
        }
    }

    // MARK: - Form

    private var formView: some View {
        ScrollView {
            VStack(spacing: 20) {
                card {
                    VStack(alignment: .leading, spacing: 10) {
                        label("Tonight's bedtime")
                        DatePicker("", selection: $bedtime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                            .colorScheme(.dark)
                    }
                }

                card {
                    VStack(alignment: .leading, spacing: 10) {
                        label("How stressed are you right now?")
                        HStack(spacing: 4) {
                            Text("😌")
                            Slider(value: Binding(
                                get: { Double(stressLevel) },
                                set: { stressLevel = Int($0) }
                            ), in: 1...5, step: 1)
                            .tint(DuskTheme.toggleTint)
                            Text("😩")
                        }
                        Text("Level \(stressLevel) / 5")
                            .font(DuskTheme.captionFont())
                            .foregroundColor(DuskTheme.textSecondary)
                    }
                }

                card {
                    VStack(alignment: .leading, spacing: 10) {
                        label("Phone use in the last hour")
                        HStack(spacing: 10) {
                            ForEach(PhoneUseLevel.allCases, id: \.self) { level in
                                Button {
                                    phoneUse = level
                                } label: {
                                    Text(level.rawValue)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(
                                            phoneUse == level ? DuskTheme.textPrimary : DuskTheme.textSecondary
                                        )
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            phoneUse == level ? DuskTheme.segmentActive : DuskTheme.cardBackground
                                        )
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }

                card {
                    Toggle(isOn: $alreadyWindingDown) {
                        label("I'm already winding down")
                    }
                    .tint(DuskTheme.toggleTint)
                }

                Button {
                    submit()
                } label: {
                    if isLoading {
                        ProgressView().tint(DuskTheme.textDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(DuskTheme.buttonLight)
                            .cornerRadius(50)
                    } else {
                        Text("Get My Routine")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(DuskTheme.textDark)
                            .duskPillButton()
                            .frame(maxWidth: .infinity)
                    }
                }
                .disabled(isLoading)
            }
            .padding(DuskTheme.padding)
            .padding(.bottom, 32)
        }
    }

    // MARK: - Decision result

    @ViewBuilder
    private func decisionView(_ decision: JITAIDecision) -> some View {
        VStack(spacing: 28) {
            Spacer()

            switch decision {
            case .suppress:
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(DuskTheme.toggleTint)
                Text("Keep it up!")
                    .font(DuskTheme.headingFont())
                    .foregroundColor(DuskTheme.textPrimary)
                Text("You're already winding down — no nudge needed. Sleep well tonight.")
                    .font(DuskTheme.bodyFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

            case .presentNow(let routine, let entryId):
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 64))
                    .foregroundColor(DuskTheme.buttonLight)
                Text("Your Routine")
                    .font(DuskTheme.headingFont())
                    .foregroundColor(DuskTheme.textPrimary)
                Text(routine)
                    .font(DuskTheme.bodyFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(16)
                    .background(DuskTheme.cardBackground)
                    .cornerRadius(DuskTheme.cornerRadius)
                    .padding(.horizontal)
                if let plan = lightPlan(for: entryId), SmartLightService.shared.isConnected {
                    Button {
                        profile.recordLightChoice(for: entryId, accepted: true)
                        lightDimmed = true
                        Task { await SmartLightService.shared.dim(brightness: plan.brightness,
                                                                  offAfterMinutes: plan.offAfterMinutes) }
                    } label: {
                        Label(lightDimmed ? "Lights dimmed" : "Dim my lights to \(plan.brightness)%",
                              systemImage: "lightbulb.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(DuskTheme.textPrimary)
                            .duskPillButton(dark: true)
                    }
                    .disabled(lightDimmed)

                    Text("Turns off in \(plan.offAfterMinutes) min while Dusk stays open.")
                        .font(DuskTheme.captionFont())
                        .foregroundColor(DuskTheme.textSecondary)
                }
                if !timingRatingGiven {
                    TimingRatingPrompt { positive in
                        // nil = skipped/dismissed — unanswered is a valid state, not a blocker.
                        if let positive {
                            profile.recordTimingRating(for: entryId, positive: positive)
                        }
                        withAnimation { timingRatingGiven = true }
                    }
                    .padding(.horizontal)
                    .transition(.opacity)
                }

            case .scheduleReminder(let at):
                Image(systemName: "bell.fill")
                    .font(.system(size: 64))
                    .foregroundColor(DuskTheme.buttonLight)
                Text("Got it!")
                    .font(DuskTheme.headingFont())
                    .foregroundColor(DuskTheme.textPrimary)
                Text("I'll remind you to start winding down at \(at.formatted(date: .omitted, time: .shortened)).")
                    .font(DuskTheme.bodyFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            Button {
                dismiss()
            } label: {
                Text("Done")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(DuskTheme.textDark)
                    .duskPillButton()
            }
            .padding(.bottom, 48)
        }
    }

    // MARK: - Helpers

    private func submit() {
        isLoading = true
        let entry = CheckInEntry(
            bedtime           : bedtime,
            stressLevel       : stressLevel,
            phoneUse          : phoneUse,
            alreadyWindingDown: alreadyWindingDown
        )
        profile.checkIns.append(entry)

        Task {
            let result = await DecisionEngine.shared.evaluate(checkIn: entry, profile: profile)
            await MainActor.run {
                isLoading = false
                withAnimation { decision = result }
            }
        }
    }
    private func lightPlan(for entryId: UUID) -> LightPlan? {
        guard let e = profile.decisionLog.first(where: { $0.id == entryId }),
              let b = e.lightBrightness, let m = e.lightOffAfterMinutes else { return nil }
        return LightPlan(brightness: b, offAfterMinutes: m)
    }
    private func card<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        content()
            .padding(DuskTheme.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DuskTheme.cardBackground)
            .cornerRadius(DuskTheme.cornerRadius)
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(DuskTheme.textPrimary)
    }
}

// MARK: - Timing rating prompt

/// One-tap, dismissible prompt: "did this arrive at a good time?" Calls back
/// with `true`/`false` for a rating, or `nil` if skipped — unanswered is a
/// valid, expected state, never a blocker.
private struct TimingRatingPrompt: View {
    let onAnswer: (Bool?) -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text("Good time for this?")
                .font(DuskTheme.captionFont())
                .foregroundColor(DuskTheme.textSecondary)

            Spacer()

            Button { onAnswer(true) } label: {
                Image(systemName: "hand.thumbsup.fill")
                    .foregroundColor(DuskTheme.toggleTint)
            }
            Button { onAnswer(false) } label: {
                Image(systemName: "hand.thumbsdown.fill")
                    .foregroundColor(DuskTheme.textSecondary)
            }
            Button { onAnswer(nil) } label: {
                Image(systemName: "xmark")
                    .foregroundColor(DuskTheme.textSecondary.opacity(0.6))
            }
        }
        .font(.system(size: 16))
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(DuskTheme.cardBackground.opacity(0.6))
        .cornerRadius(DuskTheme.cornerRadius)
    }
}
