import SwiftUI

struct ContentView: View {
    @State private var status = "Ready"
    private let light = LightService()

    var body: some View {
        VStack(spacing: 16) {
            Text("Dusk").font(.largeTitle).bold()
            Button("Light on")  { run { try await light.turnOn() } }
            Button("Light off") { run { try await light.turnOff() } }
            Button("Wind down (warm)") { run { try await light.warm() } }
            Text(status).foregroundStyle(.secondary)
        }
        .buttonStyle(.borderedProminent)
        .padding()
    }

    private func run(_ action: @escaping () async throws -> Void) {
        Task {
            do { try await action(); status = "Done" }
            catch { status = "Error: \(error.localizedDescription)" }
        }
    }
}
