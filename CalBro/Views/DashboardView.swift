import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @Binding var showAddFood: Bool

    var body: some View {
        ZStack {
            Color(hex: "0F0F1A").ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header
                    header
                        .padding(.top, 60)
                        .padding(.horizontal, 24)

                    // Ring Progress Cards
                    HStack(spacing: 16) {
                        progressCard(
                            title: "Calories",
                            current: appState.todayCalories,
                            goal: appState.goals.dailyCalories,
                            unit: "kcal",
                            color: Color(hex: "FF6B35"),
                            icon: "flame.fill"
                        )
                        progressCard(
                            title: "Protein",
                            current: appState.todayProtein,
                            goal: appState.goals.dailyProtein,
                            unit: "g",
                            color: Color(hex: "4ECDC4"),
                            icon: "bolt.fill"
                        )
                    }
                    .padding(.horizontal, 24)

                    // Summary bar
                    summaryBar
                        .padding(.horizontal, 24)

                    // Food Log
                    foodLog
                        .padding(.horizontal, 24)

                    Spacer().frame(height: 100)
                }
            }
        }
    }

    // MARK: - Header
    var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greetingText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
                Text(todayDateString)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
            }
            Spacer()
            streakBadge
        }
    }

    var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning 🌅"
        case 12..<17: return "Good afternoon ☀️"
        default: return "Good evening 🌙"
        }
    }

    var todayDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: Date())
    }

    var streakBadge: some View {
        HStack(spacing: 6) {
            Text("🔥")
            Text("\(appState.allLogs.count)")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("days")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
    }

    // MARK: - Progress Card
    func progressCard(title: String, current: Double, goal: Double, unit: String, color: Color, icon: String) -> some View {
        let progress = goal > 0 ? min(current / goal, 1.0) : 0

        return VStack(spacing: 16) {
            // Ring
            ZStack {
                Circle()
                    .stroke(color.opacity(0.15), lineWidth: 10)
                    .frame(width: 90, height: 90)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 90, height: 90)
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.8, dampingFraction: 0.7), value: progress)

                VStack(spacing: 2) {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(color)
                    Text("\(Int(current))")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
            }

            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                Text("\(Int(goal - current) > 0 ? "\(Int(goal - current))" : "✓") \(unit) left")
                    .font(.system(size: 11))
                    .foregroundColor(progress >= 1.0 ? color : .white.opacity(0.4))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white.opacity(0.06))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }

    // MARK: - Summary Bar
    var summaryBar: some View {
        HStack(spacing: 0) {
            summaryItem(value: "\(Int(appState.todayCalories))", label: "eaten", color: Color(hex: "FF6B35"))
            Divider().background(Color.white.opacity(0.1)).frame(height: 36)
            summaryItem(value: "\(Int(appState.caloriesRemaining))", label: "remaining", color: .white)
            Divider().background(Color.white.opacity(0.1)).frame(height: 36)
            summaryItem(value: "\(Int(appState.todayProtein))g", label: "protein", color: Color(hex: "4ECDC4"))
        }
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }

    func summaryItem(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Food Log
    var foodLog: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Today's Food")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
                Text("\(appState.todayEntries.count) items")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.4))
            }

            if appState.todayEntries.isEmpty {
                emptyState
            } else {
                VStack(spacing: 10) {
                    ForEach(appState.todayEntries.reversed()) { entry in
                        FoodEntryRow(entry: entry)
                    }
                }
            }
        }
    }

    var emptyState: some View {
        VStack(spacing: 14) {
            Text("🍽️")
                .font(.system(size: 44))
            Text("No food logged yet")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
            Text("Tap + to add your first meal")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.3))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(Color.white.opacity(0.04))
        .cornerRadius(20)
    }
}

// MARK: - Food Entry Row
struct FoodEntryRow: View {
    @EnvironmentObject var appState: AppState
    let entry: FoodEntry
    @State private var showDelete = false

    var body: some View {
        HStack(spacing: 14) {
            // Source icon
            ZStack {
                Circle()
                    .fill(entry.source == .photo ? Color(hex: "4ECDC4").opacity(0.15) : Color(hex: "FF6B35").opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: entry.source == .photo ? "camera.fill" : "fork.knife")
                    .font(.system(size: 16))
                    .foregroundColor(entry.source == .photo ? Color(hex: "4ECDC4") : Color(hex: "FF6B35"))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                Text("\(Int(entry.amount))\(entry.unit)")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(entry.calories)) kcal")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("\(String(format: "%.1f", entry.protein))g protein")
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "4ECDC4"))
            }

            Button(action: { appState.deleteEntry(id: entry.id) }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.2))
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.06))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}
