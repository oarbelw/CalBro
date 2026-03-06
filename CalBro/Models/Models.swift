import Foundation

// MARK: - Food Entry
struct FoodEntry: Identifiable, Codable {
    let id: UUID
    var name: String
    var amount: Double        // in grams (or ml)
    var unit: String          // "g", "ml", "oz", etc.
    var calories: Double
    var protein: Double       // in grams
    var date: Date
    var source: EntrySource

    init(id: UUID = UUID(), name: String, amount: Double, unit: String = "g",
         calories: Double, protein: Double, date: Date = Date(), source: EntrySource = .manual) {
        self.id = id
        self.name = name
        self.amount = amount
        self.unit = unit
        self.calories = calories
        self.protein = protein
        self.date = date
        self.source = source
    }
}

enum EntrySource: String, Codable {
    case manual = "manual"
    case photo = "photo"
    case text = "text"
}

// MARK: - User Goals
struct UserGoals: Codable {
    var dailyCalories: Double
    var dailyProtein: Double   // grams

    static let `default` = UserGoals(dailyCalories: 2000, dailyProtein: 150)
}

// MARK: - Daily Log
struct DailyLog: Identifiable, Codable {
    let id: UUID
    var date: Date
    var entries: [FoodEntry]

    var totalCalories: Double {
        entries.reduce(0) { $0 + $1.calories }
    }

    var totalProtein: Double {
        entries.reduce(0) { $0 + $1.protein }
    }

    init(id: UUID = UUID(), date: Date = Date(), entries: [FoodEntry] = []) {
        self.id = id
        self.date = date
        self.entries = entries
    }
}

// MARK: - AI Analysis Result
struct FoodAnalysisResult {
    var name: String
    var estimatedAmount: String
    var calories: Double
    var protein: Double
    var confidence: Double    // 0.0 - 1.0
    var notes: String?
}
