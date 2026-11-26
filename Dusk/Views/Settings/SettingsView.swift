import SwiftUI

struct SettingsView: View {
    @Environment(UserProfile.self) private var profile
    @State private var showNotifications = false
    @State private var showPersonalization = false
    @State private var showAppearance = false
    @State private var showAbout = false

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Green header area (matches prototype)
                Spacer()
                    .frame(height: 80)

                // Settings card
                VStack(alignment: .leading, spacing: 0) {
                    Text("Settings")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(DuskTheme.textDark.opacity(0.6))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 8)

                    Divider()

                    settingsRow(icon: "bell",            label: "Notifications")          { showNotifications   = true }
                    settingsRow(icon: "sparkles",        label: "AI Personalization")      { showPersonalization = true }
                    settingsRow(icon: "paintpalette",    label: "Appearance")              { showAppearance      = true }
                    settingsRow(icon: "info.circle",     label: "About")                   { showAbout           = true }
                    settingsRow(icon: "hand.raised",     label: "Privacy")                 {}
                    settingsRow(icon: "questionmark.circle", label: "Help & Support",
                                showDivider: false)                                        {}
                }
                .background(DuskTheme.settingsCard)
                .cornerRadius(DuskTheme.cornerRadius)
                .padding(.horizontal, DuskTheme.padding)

                Spacer()
                Spacer(minLength: 100)
            }
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsSettingsView()
        }
        .sheet(isPresented: $showPersonalization) {
            PersonalizationView()
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
    }

    private func settingsRow(
        icon: String,
        label: String,
        showDivider: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack {
                    Image(systemName: icon)
                        .frame(width: 24)
                        .foregroundColor(DuskTheme.textDark.opacity(0.75))
                    Text(label)
                        .font(DuskTheme.bodyFont())
                        .foregroundColor(DuskTheme.textDark)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13))
                        .foregroundColor(DuskTheme.textDark.opacity(0.4))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            if showDivider { Divider().padding(.leading, 56) }
        }
    }
}

// MARK: - Notifications Settings

struct NotificationsSettingsView: View {
    @Environment(UserProfile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()
                Form {
                    Section {
                        Toggle("Enable Notifications", isOn: Bindable(profile).notificationsEnabled)
                            .tint(DuskTheme.toggleTint)
                        Toggle("Dim Screen on Wind Down", isOn: Bindable(profile).dimScreenOnWindDown)
                            .tint(DuskTheme.toggleTint)
                    }
                    Section {
                        DatePicker("Bedtime", selection: Bindable(profile).bedtime,
                                   displayedComponents: .hourAndMinute)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        DecisionEngine.shared.scheduleAll(for: profile)
                        dismiss()
                    }
                    .foregroundColor(DuskTheme.textPrimary)
                }
            }
        }
    }
}

// MARK: - AI Personalization

struct PersonalizationView: View {
    @Environment(UserProfile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()
                Form {
                    Section("Your Name") {
                        TextField("Name", text: Bindable(profile).name)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("AI Personalization")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(DuskTheme.textPrimary)
                }
            }
        }
    }
}

// MARK: - About

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: "moon.fill")
                        .font(.system(size: 60))
                        .foregroundColor(DuskTheme.buttonLight)
                    Text("Dusk")
                        .font(DuskTheme.headingFont())
                        .foregroundColor(DuskTheme.textPrimary)
                    Text("A personalized, context-aware evening companion for better sleep preparation.")
                        .font(DuskTheme.bodyFont())
                        .foregroundColor(DuskTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    Text("CS 7470 — Team 54")
                        .font(DuskTheme.captionFont())
                        .foregroundColor(DuskTheme.textSecondary)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundColor(DuskTheme.textPrimary)
                }
            }
        }
    }
}
