import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // Page content
            Group {
                switch selectedTab {
                case 0: HomeView(selectedTab: $selectedTab)
                case 1: StatsView()
                case 2: WindDownView()
                case 3: SettingsView()
                default: HomeView(selectedTab: $selectedTab)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            DuskTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - Custom Tab Bar

private struct DuskTabBar: View {
    @Binding var selectedTab: Int

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill",           "Home"),
        ("chart.bar.fill",       "Stats"),
        ("moon.fill",            "Routine"),
        ("line.3.horizontal",    "Settings"),
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { idx in
                Button {
                    selectedTab = idx
                } label: {
                    Image(systemName: tabs[idx].icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(
                            selectedTab == idx ? DuskTheme.textPrimary : DuskTheme.tabUnselected
                        )
                        .frame(width: 52, height: 52)
                        .background(
                            selectedTab == idx ? DuskTheme.tabSelected : Color.clear
                        )
                        .clipShape(Circle())
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .padding(.bottom, 20)
        .background(DuskTheme.background)
    }
}
