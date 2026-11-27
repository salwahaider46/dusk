import SwiftUI

// MARK: - Meditation session model

struct MeditationSession: Identifiable {
    let id      = UUID()
    let title   : String
    let duration: Int   // total seconds
    let icon    : String
    let steps   : [MeditationStep]

    struct MeditationStep {
        let text        : String
        let durationSec : Int
    }

    static let all: [MeditationSession] = [

        MeditationSession(
            title   : "Body Scan",
            duration: 7 * 60,
            icon    : "figure.mind.and.body",
            steps   : [
                .init(text: "Find a comfortable position. Close your eyes and take three slow, deep breaths.", durationSec: 30),
                .init(text: "Bring your attention to the top of your head. Notice any tension and let it soften.", durationSec: 45),
                .init(text: "Move your awareness to your forehead, your eyes, your jaw. Let everything relax.", durationSec: 45),
                .init(text: "Sense your neck and shoulders. With each exhale, let the weight of the day drop away.", durationSec: 60),
                .init(text: "Notice your chest rising and falling. Feel your heart beating steadily. You are safe.", durationSec: 60),
                .init(text: "Bring attention to your arms and hands. Let them feel heavy and warm.", durationSec: 45),
                .init(text: "Move down to your belly. With each breath it rises and falls gently.", durationSec: 45),
                .init(text: "Notice your lower back, your hips. Release any holding there.", durationSec: 45),
                .init(text: "Feel your legs, your knees, your calves, your feet. Every muscle at ease.", durationSec: 60),
                .init(text: "Your whole body is heavy, warm, and relaxed. Rest here as long as you like.", durationSec: 60),
            ]
        ),

        MeditationSession(
            title   : "Mindful Breathing",
            duration: 5 * 60,
            icon    : "wind",
            steps   : [
                .init(text: "Sit or lie comfortably. Gently close your eyes.", durationSec: 20),
                .init(text: "Notice the natural rhythm of your breath. Don't try to change it — just observe.", durationSec: 40),
                .init(text: "Feel the air entering through your nose, cool and fresh.", durationSec: 40),
                .init(text: "Feel the warmth of the air as you exhale. Your body settling deeper with each breath.", durationSec: 40),
                .init(text: "If your mind wanders, that's okay. Gently bring it back to the breath.", durationSec: 40),
                .init(text: "Breathe in for 4 counts... hold for 2... breathe out for 6.", durationSec: 60),
                .init(text: "Continue at your own pace. Each exhale carries a little more tension away.", durationSec: 60),
                .init(text: "You are here, you are present, you are calm. Rest in this stillness.", durationSec: 60),
            ]
        ),

        MeditationSession(
            title   : "Gratitude Reflection",
            duration: 5 * 60,
            icon    : "heart.circle",
            steps   : [
                .init(text: "Take a few deep breaths and settle into comfort.", durationSec: 30),
                .init(text: "Think of one small thing that went well today. It doesn't have to be big.", durationSec: 60),
                .init(text: "Let yourself really feel the warmth of that moment. Smile if it comes naturally.", durationSec: 60),
                .init(text: "Think of one person who made your day a little better — even a stranger's kindness.", durationSec: 60),
                .init(text: "Think of one thing about your body you're grateful for today.", durationSec: 60),
                .init(text: "Hold all three things gently in your mind. Feel the warmth they bring.", durationSec: 60),
                .init(text: "Carry that warmth with you into sleep. Tomorrow is a new page.", durationSec: 50),
            ]
        ),

        MeditationSession(
            title   : "Sleep Story: The Quiet Forest",
            duration: 8 * 60,
            icon    : "tree",
            steps   : [
                .init(text: "You are walking along a soft path through an ancient forest as evening falls.", durationSec: 40),
                .init(text: "The air is cool and smells of pine and damp earth. The canopy above filters the last golden light.", durationSec: 50),
                .init(text: "Your footsteps are soft on the mossy ground. Each step feels lighter than the last.", durationSec: 50),
                .init(text: "You hear a stream nearby — a gentle, constant sound that seems to quiet every other thought.", durationSec: 60),
                .init(text: "You find a clearing with a soft bed of grass. You lie down and look up at the first stars appearing.", durationSec: 60),
                .init(text: "An owl calls softly in the distance. The trees sway just slightly in the evening breeze.", durationSec: 60),
                .init(text: "You feel perfectly safe. The forest is ancient and calm, and it holds you gently.", durationSec: 60),
                .init(text: "Your breathing slows. The stars are brilliant above you. There is nowhere to be, nothing to do.", durationSec: 60),
                .init(text: "The sounds of the forest slowly fade as your body grows heavier and sleep draws near.", durationSec: 60),
            ]
        ),
    ]
}

// MARK: - Meditation session picker

struct MeditationPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selected: MeditationSession? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        ForEach(MeditationSession.all) { session in
                            Button {
                                selected = session
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: session.icon)
                                        .font(.system(size: 24))
                                        .foregroundColor(DuskTheme.buttonLight)
                                        .frame(width: 44)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(session.title)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(DuskTheme.textPrimary)
                                        Text("\(session.duration / 60) min")
                                            .font(DuskTheme.captionFont())
                                            .foregroundColor(DuskTheme.textSecondary)
                                    }
                                    Spacer()
                                    Image(systemName: "play.circle.fill")
                                        .font(.system(size: 28))
                                        .foregroundColor(DuskTheme.buttonLight.opacity(0.8))
                                }
                                .padding(16)
                                .background(DuskTheme.cardBackground)
                                .cornerRadius(DuskTheme.cornerRadius)
                            }
                        }
                    }
                    .padding(DuskTheme.padding)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Meditations & Stories")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(DuskTheme.textPrimary)
                }
            }
            .fullScreenCover(item: $selected) { session in
                MeditationView(session: session)
            }
        }
    }
}

// MARK: - Active meditation session view

struct MeditationView: View {
    @Environment(\.dismiss) private var dismiss
    let session: MeditationSession

    @State private var stepIndex    : Int   = 0
    @State private var secondsLeft  : Int   = 0
    @State private var totalLeft    : Int   = 0
    @State private var timer        : Timer? = nil
    @State private var isRunning    : Bool  = false
    @State private var isComplete   : Bool  = false

    private var currentStep: MeditationSession.MeditationStep? {
        guard stepIndex < session.steps.count else { return nil }
        return session.steps[stepIndex]
    }

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button { stopAndDismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 26))
                            .foregroundColor(DuskTheme.textSecondary)
                    }
                    Spacer()
                    Text(session.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(DuskTheme.textPrimary)
                    Spacer()
                    Text(timeString(totalLeft))
                        .font(DuskTheme.captionFont())
                        .foregroundColor(DuskTheme.textSecondary)
                        .monospacedDigit()
                }
                .padding(.horizontal, DuskTheme.padding)
                .padding(.top, 56)

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(DuskTheme.cardBackground)
                            .frame(height: 4)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(DuskTheme.buttonLight)
                            .frame(width: geo.size.width * progress, height: 4)
                            .animation(.linear(duration: 1), value: progress)
                    }
                }
                .frame(height: 4)
                .padding(.horizontal, DuskTheme.padding)
                .padding(.top, 16)

                Spacer()

                if isComplete {
                    completionView
                } else {
                    // Meditation content
                    VStack(spacing: 32) {
                        Image(systemName: session.icon)
                            .font(.system(size: 56, weight: .thin))
                            .foregroundColor(DuskTheme.buttonLight.opacity(0.8))

                        if let step = currentStep {
                            Text(step.text)
                                .font(.system(size: 20, weight: .light))
                                .foregroundColor(DuskTheme.textPrimary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(6)
                                .padding(.horizontal, 32)
                                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                                .id(stepIndex)
                        }

                        if isRunning {
                            Text("\(secondsLeft)s")
                                .font(.system(size: 15))
                                .foregroundColor(DuskTheme.textSecondary)
                                .monospacedDigit()
                        }
                    }
                    .animation(.easeInOut(duration: 0.5), value: stepIndex)
                }

                Spacer()

                // Controls
                if !isComplete {
                    Button {
                        isRunning ? pause() : resume()
                    } label: {
                        Text(isRunning ? "Pause" : (stepIndex == 0 && !isRunning ? "Begin" : "Resume"))
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(DuskTheme.textDark)
                            .duskPillButton()
                    }
                    .padding(.bottom, 56)
                }
            }
        }
        .onAppear {
            totalLeft    = session.duration
            secondsLeft  = session.steps.first?.durationSec ?? 30
        }
        .onDisappear { stop() }
    }

    // MARK: - Completion

    private var completionView: some View {
        VStack(spacing: 20) {
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 64))
                .foregroundColor(DuskTheme.buttonLight)
            Text("Session Complete")
                .font(DuskTheme.headingFont())
                .foregroundColor(DuskTheme.textPrimary)
            Text("Well done. Rest now.")
                .font(DuskTheme.bodyFont())
                .foregroundColor(DuskTheme.textSecondary)
            Button {
                dismiss()
            } label: {
                Text("Done")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(DuskTheme.textDark)
                    .duskPillButton()
            }
        }
    }

    // MARK: - Timer control

    private func resume() {
        isRunning = true
        tick()
    }

    private func pause() {
        timer?.invalidate()
        isRunning = false
    }

    private func stop() {
        timer?.invalidate()
        isRunning = false
    }

    private func stopAndDismiss() {
        stop()
        dismiss()
    }

    private func tick() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if secondsLeft > 0 {
                secondsLeft -= 1
                if totalLeft > 0 { totalLeft -= 1 }
            } else {
                advanceStep()
            }
        }
    }

    private func advanceStep() {
        let nextIndex = stepIndex + 1
        if nextIndex >= session.steps.count {
            timer?.invalidate()
            isRunning  = false
            isComplete = true
        } else {
            withAnimation {
                stepIndex   = nextIndex
                secondsLeft = session.steps[nextIndex].durationSec
            }
        }
    }

    private var progress: CGFloat {
        let total = CGFloat(session.duration)
        guard total > 0 else { return 0 }
        return max(0, min(1, 1 - CGFloat(totalLeft) / total))
    }

    private func timeString(_ s: Int) -> String {
        let m = s / 60, sec = s % 60
        return String(format: "%d:%02d", m, sec)
    }
}
