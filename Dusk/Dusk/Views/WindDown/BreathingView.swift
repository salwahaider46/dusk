import SwiftUI

// MARK: - Breathing patterns

struct BreathPattern: Identifiable {
    let id      = UUID()
    let name    : String
    let inhale  : Int  // seconds
    let holdIn  : Int
    let exhale  : Int
    let holdOut : Int
    let description: String

    static let all: [BreathPattern] = [
        BreathPattern(name: "4-7-8",
                      inhale: 4, holdIn: 7, exhale: 8, holdOut: 0,
                      description: "Calms the nervous system. Great for high stress."),
        BreathPattern(name: "Box Breathing",
                      inhale: 4, holdIn: 4, exhale: 4, holdOut: 4,
                      description: "Used by Navy SEALs to stay calm and focused."),
        BreathPattern(name: "Simple Breath",
                      inhale: 4, holdIn: 0, exhale: 6, holdOut: 0,
                      description: "Gentle and easy. Good for beginners."),
        BreathPattern(name: "Deep Belly",
                      inhale: 5, holdIn: 2, exhale: 7, holdOut: 0,
                      description: "Expands the belly fully. Deepest relaxation."),
    ]
}

// MARK: - Main view

struct BreathingView: View {
    @Environment(\.dismiss) private var dismiss
    let pattern: BreathPattern

    private enum Phase: CaseIterable {
        case inhale, holdIn, exhale, holdOut
        var label: String {
            switch self {
            case .inhale:  return "Breathe In"
            case .holdIn:  return "Hold"
            case .exhale:  return "Breathe Out"
            case .holdOut: return "Hold"
            }
        }
    }

    @State private var phase        : Phase   = .inhale
    @State private var secondsLeft  : Int     = 0
    @State private var circleScale  : CGFloat = 0.4
    @State private var circleColor  : Color   = DuskTheme.buttonLight
    @State private var timer        : Timer?  = nil
    @State private var isRunning    : Bool    = false
    @State private var cycleCount   : Int     = 0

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
                    Text(pattern.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(DuskTheme.textPrimary)
                    Spacer()
                    Text("\(cycleCount) cycles")
                        .font(DuskTheme.captionFont())
                        .foregroundColor(DuskTheme.textSecondary)
                }
                .padding(.horizontal, DuskTheme.padding)
                .padding(.top, 56)

                Spacer()

                // Animated breathing circle
                ZStack {
                    // Outer glow rings
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .stroke(circleColor.opacity(0.08 - Double(i) * 0.02), lineWidth: 1)
                            .scaleEffect(circleScale + CGFloat(i + 1) * 0.12)
                    }

                    Circle()
                        .fill(circleColor.opacity(0.18))
                        .scaleEffect(circleScale)

                    Circle()
                        .fill(circleColor.opacity(0.35))
                        .frame(width: 160, height: 160)
                        .scaleEffect(circleScale)

                    VStack(spacing: 8) {
                        Text(phase.label)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(DuskTheme.textPrimary)
                        if secondsLeft > 0 {
                            Text("\(secondsLeft)")
                                .font(.system(size: 48, weight: .thin, design: .rounded))
                                .foregroundColor(DuskTheme.textPrimary)
                        }
                    }
                }
                .frame(width: 260, height: 260)

                Spacer()

                // Pattern description
                Text(pattern.description)
                    .font(DuskTheme.captionFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 32)

                // Start/Stop button
                Button {
                    isRunning ? stop() : start()
                } label: {
                    Text(isRunning ? "Pause" : (cycleCount == 0 ? "Begin" : "Resume"))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(DuskTheme.textDark)
                        .duskPillButton()
                }
                .padding(.bottom, 56)
            }
        }
        .onDisappear { stop() }
    }

    // MARK: - Control

    private func start() {
        isRunning = true
        enterPhase(.inhale)
    }

    private func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    private func stopAndDismiss() {
        stop()
        dismiss()
    }

    private func enterPhase(_ p: Phase) {
        let duration = phaseDuration(p)
        guard duration > 0 else {
            nextPhase(after: p)
            return
        }

        phase       = p
        secondsLeft = duration

        withAnimation(.easeInOut(duration: Double(duration))) {
            circleScale = p == .inhale  ? 1.0
                        : p == .holdIn  ? 1.0
                        : p == .exhale  ? 0.4
                        :                 0.4
            circleColor = p == .inhale  ? Color(red: 0.6, green: 0.85, blue: 0.75)
                        : p == .holdIn  ? Color(red: 0.55, green: 0.75, blue: 0.9)
                        : p == .exhale  ? DuskTheme.buttonLight
                        :                 DuskTheme.tabUnselected
        }

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            secondsLeft -= 1
            if secondsLeft <= 0 {
                timer?.invalidate()
                nextPhase(after: p)
            }
        }
    }

    private func nextPhase(after p: Phase) {
        switch p {
        case .inhale:  enterPhase(pattern.holdIn > 0 ? .holdIn : .exhale)
        case .holdIn:  enterPhase(.exhale)
        case .exhale:
            if pattern.holdOut > 0 {
                enterPhase(.holdOut)
            } else {
                cycleCount += 1
                enterPhase(.inhale)
            }
        case .holdOut:
            cycleCount += 1
            enterPhase(.inhale)
        }
    }

    private func phaseDuration(_ p: Phase) -> Int {
        switch p {
        case .inhale:  return pattern.inhale
        case .holdIn:  return pattern.holdIn
        case .exhale:  return pattern.exhale
        case .holdOut: return pattern.holdOut
        }
    }
}
