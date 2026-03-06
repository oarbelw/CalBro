import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var appState: AppState

    var sortedLogs: [DailyLog] {
        appState.allLogs
            .filter { !$0.entries.isEmpty }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        ZStack {
            Color(hex: "0F0F1A").ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                // Header
                Text("History")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    .padding(.bottom, 24)

                if sortedLogs.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(sortedLogs) { log in
                                HistoryDayCard(log: log, goals: appState.goals)
                            }
                            Spacer().frame(height: 100)
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
        }
    }

    var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("📅")
                .font(.system(size: 60))
            Text("No history yet")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("Your past logs will appear here")
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.4))
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

struct HistoryDayCard: View {
    let log: DailyLog
    let goals: UserGoals
    @State private var isExpanded = false

    var calProgress: Double {
        goals.dailyCalories > 0 ? min(log.totalCalories / goals.dailyCalories, 1.0) : 0
    }

    var proProgress: Double {
        goals.dailyProtein > 0 ? min(log.totalProtein / goals.dailyProtein, 1.0) : 0
    }

    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: log.date)
    }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: { withAnimation(.spring()) { isExpanded.toggle() } }) {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(dateString)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("\(log.entries.count) items")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.4))
                    }

                    Spacer()

                    // Mini progress bars
                    VStack(alignment: .trailing, spacing: 6) {
                        miniBar(value: calProgress, color: Color(hex: "FF6B35"),
                                label: "\(Int(log.totalCalories)) kcal")
                        miniBar(value: proProgress, color: Color(hex: "4ECDC4"),
                                label: "\(Int(log.totalProtein))g protein")
                    }

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.3))
                }
                .padding(18)
            }

            if isExpanded {
                Divider()
                    .background(Color.white.opacity(0.08))

                VStack(spacing: 8) {
                    ForEach(log.entries) { entry in
                        HStack {
                            Text(entry.name)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.8))
                            Spacer()
                            Text("\(Int(entry.calories)) kcal · \(String(format: "%.1f", entry.protein))g")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 6)
                    }
                }
                .padding(.bottom, 12)
            }
        }
        .background(Color.white.opacity(0.06))
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    func miniBar(value: Double, color: Color, label: String) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.5))
                .frame(width: 80, alignment: .trailing)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(color.opacity(0.15))
                    RoundedRectangle(cornerRadius: 3)
                        .fill(color)
                        .frame(width: geo.size.width * value)
                }
            }
            .frame(width: 60, height: 6)
        }
    }
}
