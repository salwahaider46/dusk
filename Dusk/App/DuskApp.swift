import SwiftUI

@main
struct DuskApp: App {
    @State private var profile = UserProfile()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(profile)
                .onAppear {
                    NotificationService.shared.requestAuthorization()
                    DecisionEngine.shared.scheduleAll(for: profile)
                }
        }
    }
}
