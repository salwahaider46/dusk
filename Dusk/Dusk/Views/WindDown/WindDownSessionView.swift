import SwiftUI

struct WindDownSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: SessionTab = .sounds
    @State private var aiPrompt  = ""
    @State private var aiReply   = ""
    @State private var isPlaying: UUID? = nil

    enum SessionTab: String, CaseIterable {
        case sounds  = "Sounds"
        case stories = "Stories"
        case tips    = "Tips"
    }

    private let sounds: [(String, String)] = [
        ("Rain Sounds",     "Calming sounds from the rainforest"),
        ("Ocean Waves",     "Gentle waves on a quiet shore"),
        ("White Noise",     "Steady background hum for deep sleep"),
        ("Forest Night",    "Crickets and rustling leaves"),
    ]

    private let stories: [(String, String)] = [
        ("The Quiet Forest",  "A peaceful walk through an ancient woodland"),
        ("Starlight Meadow",  "Drifting through a field under the stars"),
        ("The Calm River",    "Following a river to its gentle end"),
    ]

    private let tips: [String] = [
        "Avoid screens 30 minutes before bed to help melatonin production.",
        "Keep your bedroom cool — around 65–68°F (18–20°C) is ideal.",
        "Try a 4-7-8 breathing pattern: inhale 4s, hold 7s, exhale 8s.",
        "Write down tomorrow's tasks now so your mind can let go.",
        "Dim lights an hour before bed to signal sleep time to your brain.",
    ]

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 26))
                            .foregroundColor(DuskTheme.textSecondary)
                    }
                    .padding(.trailing, DuskTheme.padding)
                    .padding(.top, 56)
                }

                Text("Get Ready for Sleep")
                    .font(DuskTheme.headingFont())
                    .foregroundColor(DuskTheme.textPrimary)
                    .padding(.top, 8)
                    .padding(.bottom, 20)

                // Segment
                HStack(spacing: 0) {
                    ForEach(SessionTab.allCases, id: \.self) { tab in
                        Button {
                            selectedTab = tab
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: tabIcon(tab))
                                    .font(.system(size: 13))
                                Text(tab.rawValue)
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(
                                selectedTab == tab ? DuskTheme.textPrimary : DuskTheme.textSecondary
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(
                                selectedTab == tab ? DuskTheme.segmentActive : Color.clear
                            )
                            .clipShape(Capsule())
                        }
                    }
                }
                .background(DuskTheme.cardBackground)
                .clipShape(Capsule())
                .padding(.horizontal, DuskTheme.padding)
                .padding(.bottom, 16)

                // Content
                ScrollView {
                    VStack(spacing: 12) {
                        switch selectedTab {
                        case .sounds:
                            ForEach(sounds, id: \.0) { title, subtitle in
                                MediaRow(
                                    title: title,
                                    subtitle: subtitle,
                                    isPlaying: false
                                ) {}
                            }

                        case .stories:
                            ForEach(stories, id: \.0) { title, subtitle in
                                MediaRow(
                                    title: title,
                                    subtitle: subtitle,
                                    isPlaying: false
                                ) {}
                            }

                        case .tips:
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
                    .padding(.horizontal, DuskTheme.padding)
                    .padding(.bottom, 20)
                }

                // AI prompt bar
                aiBar
                    .padding(.bottom, 20)
            }
        }
    }

    // MARK: AI prompt

    private var aiBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Let AI create a playlist")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(DuskTheme.textSecondary)
                .padding(.horizontal, DuskTheme.padding)

            if !aiReply.isEmpty {
                Text(aiReply)
                    .font(DuskTheme.captionFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .padding(.horizontal, DuskTheme.padding)
            }

            HStack(spacing: 12) {
                TextField("What would you like to know?", text: $aiPrompt)
                    .font(DuskTheme.bodyFont())
                    .foregroundColor(DuskTheme.textDark)
                    .padding(12)
                    .background(DuskTheme.inputBackground)
                    .cornerRadius(DuskTheme.cornerRadius)

                Button {
                    guard !aiPrompt.isEmpty else { return }
                    aiReply = "Sure! Here's a calming playlist for you: Rain Sounds, Ocean Waves, and Forest Night — perfect for drifting off."
                    aiPrompt = ""
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(DuskTheme.buttonLight)
                }
            }
            .padding(.horizontal, DuskTheme.padding)
        }
    }

    private func tabIcon(_ tab: SessionTab) -> String {
        switch tab {
        case .sounds:  return "music.note"
        case .stories: return "book"
        case .tips:    return "info.circle"
        }
    }
}

// MARK: - Media row

private struct MediaRow: View {
    let title: String
    let subtitle: String
    let isPlaying: Bool
    let onPlay: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            // Avatar circle
            Circle()
                .fill(DuskTheme.toggleTint)
                .frame(width: 40, height: 40)
                .overlay(
                    Text(String(title.prefix(1)))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(DuskTheme.textPrimary)
                Text(subtitle)
                    .font(DuskTheme.captionFont())
                    .foregroundColor(DuskTheme.textSecondary)
            }

            Spacer()

            Button(action: onPlay) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 16))
                    .foregroundColor(DuskTheme.textSecondary)
            }
        }
        .padding(14)
        .background(DuskTheme.cardBackground)
        .cornerRadius(DuskTheme.cornerRadius)
    }
}
