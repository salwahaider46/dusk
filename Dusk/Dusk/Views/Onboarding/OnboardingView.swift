import SwiftUI

struct OnboardingView: View {
    @Environment(UserProfile.self) private var profile
    @State private var page    = 0
    @State private var name    = ""
    @State private var bedtime = Calendar.current.date(from: DateComponents(hour: 23, minute: 0)) ?? Date()

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                switch page {
                case 0: welcomePage
                case 1: namePage
                case 2: bedtimePage
                default: EmptyView()
                }

                Spacer()

                Button {
                    advance()
                } label: {
                    Text(page == 2 ? "Get Started" : "Next")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(DuskTheme.textDark)
                        .duskPillButton()
                }
                .disabled(page == 1 && name.trimmingCharacters(in: .whitespaces).isEmpty)
                .padding(.bottom, 48)
            }
            .padding(.horizontal, DuskTheme.padding)
        }
    }

    // MARK: Pages

    private var welcomePage: some View {
        VStack(spacing: 20) {
            Image(systemName: "moon")
                .font(.system(size: 80, weight: .thin))
                .foregroundColor(DuskTheme.textPrimary)
            Text("Welcome to Dusk")
                .font(DuskTheme.headingFont())
                .foregroundColor(DuskTheme.textPrimary)
            Text("Your personalized evening companion for better sleep. Dusk checks in each night, reads your context, and suggests the right wind-down routine at the right moment.")
                .font(DuskTheme.bodyFont())
                .foregroundColor(DuskTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private var namePage: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.circle")
                .font(.system(size: 60, weight: .thin))
                .foregroundColor(DuskTheme.textPrimary)
            Text("What's your name?")
                .font(DuskTheme.headingFont())
                .foregroundColor(DuskTheme.textPrimary)
            TextField("Your first name", text: $name)
                .font(DuskTheme.bodyFont())
                .foregroundColor(DuskTheme.textDark)
                .padding(14)
                .background(DuskTheme.inputBackground)
                .cornerRadius(DuskTheme.cornerRadius)
                .autocorrectionDisabled()
        }
    }

    private var bedtimePage: some View {
        VStack(spacing: 20) {
            Image(systemName: "bed.double")
                .font(.system(size: 60, weight: .thin))
                .foregroundColor(DuskTheme.textPrimary)
            Text("When do you usually sleep?")
                .font(DuskTheme.headingFont())
                .foregroundColor(DuskTheme.textPrimary)
                .multilineTextAlignment(.center)
            DatePicker("Bedtime", selection: $bedtime, displayedComponents: .hourAndMinute)
                .labelsHidden()
                .colorScheme(.dark)
                .scaleEffect(1.2)
            Text("Dusk will check in 90 minutes before this time each evening.")
                .font(DuskTheme.captionFont())
                .foregroundColor(DuskTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: Navigation

    private func advance() {
        if page == 2 {
            profile.name         = name.trimmingCharacters(in: .whitespaces)
            profile.bedtime      = bedtime
            profile.hasOnboarded = true
            DecisionEngine.shared.scheduleAll(for: profile)
        } else {
            withAnimation { page += 1 }
        }
    }
}
