import SwiftUI

struct AddSleepLogView: View {
    @Environment(UserProfile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    @State private var date        = Date()
    @State private var hoursSlept  = 7.0
    @State private var quality     = 3
    @State private var notes       = ""

    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Date
                        dateRow

                        // Hours slept stepper
                        settingsCard {
                            Stepper(
                                value: $hoursSlept,
                                in: 1...12,
                                step: 0.5
                            ) {
                                HStack {
                                    Text("Hours Slept")
                                        .foregroundColor(DuskTheme.textDark)
                                    Spacer()
                                    Text("\(hoursSlept, specifier: "%.1f") h")
                                        .foregroundColor(DuskTheme.textDark)
                                        .fontWeight(.semibold)
                                }
                            }
                        }

                        // Quality stars
                        settingsCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Sleep Quality")
                                    .foregroundColor(DuskTheme.textDark)
                                HStack(spacing: 8) {
                                    ForEach(1...5, id: \.self) { star in
                                        Image(systemName: star <= quality ? "star.fill" : "star")
                                            .foregroundColor(DuskTheme.toggleTint)
                                            .onTapGesture { quality = star }
                                    }
                                }
                            }
                        }

                        // Notes
                        settingsCard {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Notes")
                                    .foregroundColor(DuskTheme.textDark)
                                TextEditor(text: $notes)
                                    .frame(minHeight: 80)
                                    .foregroundColor(DuskTheme.textDark)
                            }
                        }

                        // Save
                        Button {
                            profile.sleepLogs.append(
                                SleepLog(date: date, hoursSlept: hoursSlept, quality: quality, notes: notes)
                            )
                            dismiss()
                        } label: {
                            Text("Save Log")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(DuskTheme.textDark)
                                .duskPillButton(dark: false)
                        }
                    }
                    .padding(DuskTheme.padding)
                }
            }
            .navigationTitle("Add Sleep Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(DuskTheme.textPrimary)
                }
            }
        }
    }

    private var dateRow: some View {
        settingsCard {
            DatePicker("Date", selection: $date, displayedComponents: .date)
                .foregroundColor(DuskTheme.textDark)
        }
    }

    private func settingsCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(DuskTheme.padding)
            .background(DuskTheme.settingsCard)
            .cornerRadius(DuskTheme.cornerRadius)
    }
}
