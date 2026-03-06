import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var goals: UserGoals {
        didSet { saveGoals() }
    }
    @Published var todayEntries: [FoodEntry] = []
    @Published var allLogs: [DailyLog] = []
    @Published var hasCompletedOnboarding: Bool

    private let goalsKey = "userGoals"
    private let logsKey = "dailyLogs"
    private let onboardingKey = "hasCompletedOnboarding"

    init() {
        // Load onboarding state
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")

        // Load goals
        if let data = UserDefaults.standard.data(forKey: "userGoals"),
           let decoded = try? JSONDecoder().decode(UserGoals.self, from: data) {
            self.goals = decoded
        } else {
            self.goals = UserGoals.default
        }

        // Load logs
        if let data = UserDefaults.standard.data(forKey: "dailyLogs"),
           let decoded = try? JSONDecoder().decode([DailyLog].self, from: data) {
            self.allLogs = decoded
        }

        // Set today's entries
        self.todayEntries = todayLog?.entries ?? []
    }

    // MARK: - Computed Properties
    var todayCalories: Double {
        todayEntries.reduce(0) { $0 + $1.calories }
    }

    var todayProtein: Double {
        todayEntries.reduce(0) { $0 + $1.protein }
    }

    var calorieProgress: Double {
        guard goals.dailyCalories > 0 else { return 0 }
        return min(todayCalories / goals.dailyCalories, 1.0)
    }

    var proteinProgress: Double {
        guard goals.dailyProtein > 0 else { return 0 }
        return min(todayProtein / goals.dailyProtein, 1.0)
    }

    var caloriesRemaining: Double {
        max(goals.dailyCalories - todayCalories, 0)
    }

    var proteinRemaining: Double {
        max(goals.dailyProtein - todayProtein, 0)
    }

    private var todayLog: DailyLog? {
        let today = Calendar.current.startOfDay(for: Date())
        return allLogs.first { Calendar.current.startOfDay(for: $0.date) == today }
    }

    // MARK: - Actions
    func addEntry(_ entry: FoodEntry, to date: Date = Date()) {
        let targetDay = Calendar.current.startOfDay(for: date)
        let today = Calendar.current.startOfDay(for: Date())

        if targetDay == today {
            todayEntries.append(entry)
            saveTodayEntries()
        } else {
            if let index = allLogs.firstIndex(where: {
                Calendar.current.startOfDay(for: $0.date) == targetDay
            }) {
                allLogs[index].entries.append(entry)
            } else {
                var newLog = DailyLog(date: date)
                newLog.entries.append(entry)
                allLogs.append(newLog)
            }
            saveAllLogs()
        }
    }

    private func saveAllLogs() {
        if let encoded = try? JSONEncoder().encode(allLogs) {
            UserDefaults.standard.set(encoded, forKey: logsKey)
        }
    }

    func deleteEntry(at offsets: IndexSet) {
        todayEntries.remove(atOffsets: offsets)
        saveTodayEntries()
    }

    func deleteEntry(id: UUID) {
        todayEntries.removeAll { $0.id == id }
        saveTodayEntries()
    }

    func completeOnboarding(goals: UserGoals) {
        self.goals = goals
        self.hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }

    // MARK: - Persistence
    private func saveGoals() {
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
    }

    private func saveTodayEntries() {
        let today = Calendar.current.startOfDay(for: Date())

        if let index = allLogs.firstIndex(where: {
            Calendar.current.startOfDay(for: $0.date) == today
        }) {
            allLogs[index].entries = todayEntries
        } else {
            let newLog = DailyLog(date: Date(), entries: todayEntries)
            allLogs.append(newLog)
        }

        if let encoded = try? JSONEncoder().encode(allLogs) {
            UserDefaults.standard.set(encoded, forKey: logsKey)
        }
    }
}
