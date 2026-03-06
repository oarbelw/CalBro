import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var showAddFood = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // Use standard TabView (no swipe) so tabs are only changed via our custom bar
            TabView(selection: $selectedTab) {
                DashboardView(showAddFood: $showAddFood)
                    .tag(0)
                HistoryView()
                    .tag(1)
                SettingsView()
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            // Disable swipe gesture so only tapping the tab bar works
            .simultaneousGesture(DragGesture().onChanged { _ in })

            // Custom Tab Bar
            customTabBar
        }
        .sheet(isPresented: $showAddFood) {
            AddFoodView()
        }
        .ignoresSafeArea(edges: .bottom)
    }

    var customTabBar: some View {
        HStack(spacing: 0) {
            tabBarItem(icon: "house.fill", label: "Today", tag: 0)

            // Center Add Button
            Button(action: { showAddFood = true }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(colors: [Color(hex: "FF6B35"), Color(hex: "FF8C42")],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 58, height: 58)
                        .shadow(color: Color(hex: "FF6B35").opacity(0.5), radius: 12, y: 4)
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .offset(y: -12)
            .frame(maxWidth: .infinity)

            tabBarItem(icon: "chart.bar.fill", label: "History", tag: 1)
            tabBarItem(icon: "gearshape.fill", label: "Settings", tag: 2)
        }
        .padding(.horizontal, 8)
        .padding(.top, 12)
        .padding(.bottom, 28)
        .background(
            Color(hex: "0F0F1A")
                .shadow(color: .black.opacity(0.3), radius: 20, y: -5)
        )
    }

    func tabBarItem(icon: String, label: String, tag: Int) -> some View {
        Button(action: { selectedTab = tag }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(label)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
            }
            .foregroundColor(selectedTab == tag ? Color(hex: "FF6B35") : Color.white.opacity(0.4))
            .frame(maxWidth: .infinity)
        }
    }
}
