import SwiftUI

struct EditRoutineView: View {
    @Environment(UserProfile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var profile = profile
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()

                List {
                    ForEach($profile.routineItems) { $item in
                        HStack(spacing: 14) {
                            // Time picker
                            DatePicker(
                                "",
                                selection: $item.time,
                                displayedComponents: .hourAndMinute
                            )
                            .labelsHidden()
                            .colorScheme(.dark)

                            // Label
                            TextField("Label", text: $item.label)
                                .foregroundColor(DuskTheme.textPrimary)
                                .font(DuskTheme.bodyFont())

                            Spacer()

                            Toggle("", isOn: $item.isEnabled)
                                .labelsHidden()
                                .tint(DuskTheme.toggleTint)
                        }
                        .listRowBackground(DuskTheme.cardBackground)
                    }
                    .onMove { from, to in
                        profile.routineItems.move(fromOffsets: from, toOffset: to)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Edit Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(DuskTheme.textPrimary)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                        .foregroundColor(DuskTheme.textPrimary)
                }
            }
        }
    }
}
