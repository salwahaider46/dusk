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
                        // HealthKit requested from Settings → Apple Health (not on launch)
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
