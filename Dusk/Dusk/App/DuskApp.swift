import SwiftUI

@main
struct DuskApp: App {
    @State private var profile = UserProfile()

    var body: some Scene {
        WindowGroup {
            if profile.hasOnboarded {
                ContentView()
                    .environment(profile)
                    .onAppear {
                        NotificationService.shared.requestAuthorization()
                        DecisionEngine.shared.scheduleAll(for: profile)
                        SmartLightService.shared.bulbHost = profile.bulbHost
                        Task { await HealthKitService.shared.requestAuthorization() }
                    }
            } else {
                OnboardingView()
                    .environment(profile)
                    .onAppear {
                        NotificationService.shared.requestAuthorization()
                    }
            }
        }
    }
}
