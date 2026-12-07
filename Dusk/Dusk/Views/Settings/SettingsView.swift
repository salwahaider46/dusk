import SwiftUI

struct SettingsView: View {
    @Environment(UserProfile.self) private var profile
    @State private var showNotifications   = false
    @State private var showPersonalization = false
    @State private var showAbout           = false
    @State private var showDecisionLog     = false
    @State private var showExport          = false

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer().frame(height: 80)

                VStack(alignment: .leading, spacing: 0) {
                    Text("Settings")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(DuskTheme.textDark.opacity(0.6))
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 8)

                    Divider()

                    settingsRow(icon: "bell",              label: "Notifications")     { showNotifications   = true }
                    settingsRow(icon: "sparkles",          label: "AI Personalization"){ showPersonalization  = true }
                    settingsRow(icon: "lightbulb",         label: "Smart Light")       { showNotifications   = true }
                    settingsRow(icon: "list.bullet.clipboard", label: "Decision Log")  { showDecisionLog     = true }
                    settingsRow(icon: "square.and.arrow.up", label: "Export Study Data") { showExport        = true }
                    settingsRow(icon: "info.circle",       label: "About")             { showAbout           = true }
                    settingsRow(icon: "hand.raised",       label: "Privacy")           {}
                    settingsRow(icon: "questionmark.circle", label: "Help & Support",
                                showDivider: false)                                    {}
                }
                .background(DuskTheme.settingsCard)
                .cornerRadius(DuskTheme.cornerRadius)
                .padding(.horizontal, DuskTheme.padding)

                Spacer()
                Spacer(minLength: 100)
            }
        }
        .sheet(isPresented: $showNotifications)   { NotificationsSettingsView().environment(profile) }
        .sheet(isPresented: $showPersonalization) { PersonalizationView().environment(profile) }
        .sheet(isPresented: $showAbout)           { AboutView() }
        .sheet(isPresented: $showDecisionLog)     { DecisionLogView().environment(profile) }
        .sheet(isPresented: $showExport)          { ExportStudyDataView().environment(profile) }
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

// MARK: - Notifications + Smart Light Settings

struct NotificationsSettingsView: View {
    @Environment(UserProfile.self) private var profile
    @Environment(\.dismiss) private var dismiss
    @AppStorage("dusk_govee_key") private var goveeKey = ""
    @AppStorage("dusk_govee_sku") private var goveeSKU = ""
    @AppStorage("dusk_govee_device") private var goveeDevice = ""	
    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()
                Form {
                    Section("Notifications") {
                        Toggle("Enable Notifications", isOn: Bindable(profile).notificationsEnabled)
                            .tint(DuskTheme.toggleTint)
                        Toggle("Dim Screen on Wind Down", isOn: Bindable(profile).dimScreenOnWindDown)
                            .tint(DuskTheme.toggleTint)
                        DatePicker("Bedtime", selection: Bindable(profile).bedtime,
                                   displayedComponents: .hourAndMinute)
                    }
                    Section("Smart Light") {
                        SecureField("Govee API key", text: $goveeKey)
                        TextField("Govee model (e.g. H618F)", text: $goveeSKU)
                        TextField("Govee device ID", text: $goveeDevice)
                        Button("Test: warm light") { Task { await SmartLightService.shared.dimAndWarm() } }
                        Button("Test: restore") { Task { await SmartLightService.shared.restore() } }
                        Button("Test: turn off") { Task { await SmartLightService.shared.turnOff() } }
                        if SmartLightService.shared.isConnected {
                            Label("Light connected", systemImage: "lightbulb.fill")
                                .foregroundColor(DuskTheme.toggleTint)
                        }
                    }
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Notifications & Light")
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
                            .autocorrectionDisabled()
                    }
                    Section {
                        SecureField("Groq API Key", text: Bindable(profile).groqAPIKey)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    } header: {
                        Text("Groq API Key (free at console.groq.com)")
                    } footer: {
                        Text("Used to generate personalized routines. If left blank, Dusk uses a local fallback.")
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

// MARK: - Decision Log

struct DecisionLogView: View {
    @Environment(UserProfile.self) private var profile
    @Environment(\.dismiss) private var dismiss
    @AppStorage("dusk_govee_key") private var goveeKey = ""
    @AppStorage("dusk_govee_sku") private var goveeSKU = ""
    @AppStorage("dusk_govee_device") private var goveeDevice = ""
    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()
                if profile.decisionLog.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "list.bullet.clipboard")
                            .font(.system(size: 48))
                            .foregroundColor(DuskTheme.textSecondary)
                        Text("No decisions logged yet.\nComplete an evening check-in to start.")
                            .font(DuskTheme.bodyFont())
                            .foregroundColor(DuskTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                } else {
                    List(profile.decisionLog.reversed()) { entry in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(entry.timestamp.formatted(date: .abbreviated, time: .shortened))
                                    .font(DuskTheme.captionFont())
                                    .foregroundColor(DuskTheme.textSecondary)
                                Spacer()
                                Text(entry.suppressed ? "Suppressed" : "Sent")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(entry.suppressed ? .orange : DuskTheme.toggleTint)
                            }
                            Text("Rule: \(entry.ruleFired)")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(DuskTheme.textPrimary)
                            Text("Stress \(entry.stressLevel)/5 · Phone: \(entry.phoneUse) · \(entry.minutesToBed) min to bed")
                                .font(DuskTheme.captionFont())
                                .foregroundColor(DuskTheme.textSecondary)
                            if let b = entry.lightBrightness, let m = entry.lightOffAfterMinutes {
                                Text("Light plan: \(b)% · off in \(m) min" + (entry.lightAccepted == true ? " · accepted" : ""))
                                    .font(DuskTheme.captionFont())
                                    .foregroundColor(DuskTheme.textSecondary)
                            }
                            if !entry.routineText.isEmpty {
                                Text(entry.routineText)
                                    .font(DuskTheme.captionFont())
                                    .foregroundColor(DuskTheme.textSecondary)
                                    .italic()
                            }
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(DuskTheme.cardBackground)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Decision Log")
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

// MARK: - Export Study Data

struct ExportStudyDataView: View {
    @Environment(UserProfile.self) private var profile
    @Environment(\.dismiss) private var dismiss

    @State private var csvURL     : URL?
    @State private var jsonURL    : URL?
    @State private var exportError: String?

    var body: some View {
        NavigationStack {
            ZStack {
                DuskTheme.background.ignoresSafeArea()
                Form {
                    Section {
                        TextField("Participant ID", text: Bindable(profile).participantID)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    } header: {
                        Text("Participant ID")
                    } footer: {
                        Text("Included in exported files so we can tell participants apart without collecting names.")
                    }

                    Section {
                        if let exportError {
                            Text(exportError)
                                .font(DuskTheme.captionFont())
                                .foregroundColor(.red)
                        }
                        Button("Prepare Export") { prepareExport() }
                        if let csvURL {
                            ShareLink(item: csvURL) {
                                Label("Share CSV (decision log)", systemImage: "doc.text")
                            }
                        }
                        if let jsonURL {
                            ShareLink(item: jsonURL) {
                                Label("Share JSON (full dataset)", systemImage: "doc.badge.gearshape")
                            }
                        }
                    } footer: {
                        Text("Exports check-ins, decisions, events, sleep logs and your routine. No name or API keys are included.")
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Export Study Data")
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

    private func prepareExport() {
        exportError = nil
        let bundle = StudyExporter.makeBundle(
            participantID: profile.participantID,
            checkIns     : profile.checkIns,
            decisionLog  : profile.decisionLog,
            sleepLogs    : profile.sleepLogs,
            routineItems : profile.routineItems,
            events       : profile.events
        )
        guard let csvData = StudyExporter.csvData(for: bundle),
              let jsonData = StudyExporter.jsonData(for: bundle) else {
            exportError = "Couldn't prepare the export. Try again."
            return
        }

        let stamp = Int(Date().timeIntervalSince1970)
        let newCSVURL  = FileManager.default.temporaryDirectory.appendingPathComponent("dusk_export_\(stamp).csv")
        let newJSONURL = FileManager.default.temporaryDirectory.appendingPathComponent("dusk_export_\(stamp).json")
        do {
            try csvData.write(to: newCSVURL, options: .atomic)
            try jsonData.write(to: newJSONURL, options: .atomic)
            csvURL  = newCSVURL
            jsonURL = newJSONURL
        } catch {
            exportError = "Couldn't write export files."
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
