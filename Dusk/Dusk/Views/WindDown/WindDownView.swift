import SwiftUI

struct WindDownView: View {
    @Environment(UserProfile.self) private var profile
    @State private var showEdit    = false
    @State private var showSession = false
    @State private var showFinishPrompt = false
    
    var body: some View {
        @Bindable var profile = profile
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Title
                Text("Your Routine")
                    .font(DuskTheme.headingFont())
                    .foregroundColor(DuskTheme.textPrimary)
                    .padding(.top, 60)
                    .padding(.bottom, 32)

                // Routine item list
                VStack(spacing: 12) {
                    ForEach($profile.routineItems) { $item in
                        RoutineRow(item: $item)
                    }
                }
                .padding(.horizontal, DuskTheme.padding)

                Spacer()

                // Action buttons
                HStack(spacing: 16) {
                    Button {
                        showEdit = true
                    } label: {
                        Text("Edit Routine")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(DuskTheme.textPrimary)
                            .duskPillButton(dark: true)
                    }

                    Button {
                        profile.logEvent(.routineStarted)
                        showSession = true
                    } label: {
                        Text("Wind Down")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(DuskTheme.textPrimary)
                            .duskPillButton(dark: true)
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .sheet(isPresented: $showEdit) {
            EditRoutineView()
        }
        .fullScreenCover(isPresented: $showSession, onDismiss: {
            showFinishPrompt = true
        }) {
            WindDownSessionView()
        }
        .confirmationDialog("Did you finish your routine?",
                            isPresented: $showFinishPrompt,
                            titleVisibility: .visible) {
            Button("Yes, I finished") { profile.logEvent(.routineCompletedYes) }
            Button("Not really")      { profile.logEvent(.routineCompletedNo) }
            Button("Skip", role: .cancel) { }
        }
    }
}

// MARK: - Single routine row

private struct RoutineRow: View {
    @Binding var item: RoutineItem

    var body: some View {
        HStack {
            Text(item.label)
                .font(DuskTheme.bodyFont())
                .foregroundColor(DuskTheme.textPrimary)
            Spacer()
            Toggle("", isOn: $item.isEnabled)
                .labelsHidden()
                .tint(DuskTheme.toggleTint)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(DuskTheme.cardBackground.opacity(0.6))
        .cornerRadius(DuskTheme.cornerRadius)
    }
}
