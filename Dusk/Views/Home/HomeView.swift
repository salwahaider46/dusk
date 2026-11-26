import SwiftUI

struct HomeView: View {
    @Environment(UserProfile.self) private var profile
    @Binding var selectedTab: Int
    @State private var showWindDownSession = false

    var body: some View {
        ZStack {
            DuskTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Moon icon
                Image(systemName: "moon")
                    .font(.system(size: 90, weight: .thin))
                    .foregroundColor(DuskTheme.textPrimary)
                    .padding(.bottom, 32)

                // Greeting
                Text(greeting)
                    .font(DuskTheme.headingFont())
                    .foregroundColor(DuskTheme.textPrimary)

                Text(profile.name)
                    .font(DuskTheme.bodyFont())
                    .foregroundColor(DuskTheme.textSecondary)
                    .padding(.top, 4)

                Spacer()

                // Start Wind Down button
                Button {
                    showWindDownSession = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "zzz")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Start Wind Down")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(DuskTheme.textDark)
                    .duskPillButton()
                }
                .padding(.bottom, 100)
            }
        }
        .fullScreenCover(isPresented: $showWindDownSession) {
            WindDownSessionView()
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default:     return "Good Evening"
        }
    }
}
