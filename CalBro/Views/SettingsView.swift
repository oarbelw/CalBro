import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var calorieGoal: String = ""
    @State private var proteinGoal: String = ""
    @State private var apiKey: String = ""
    @State private var showAPIKeyField = false
    @State private var savedAnimation = false

    var body: some View {
        ZStack {
            Color(hex: "0F0F1A").ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Settings")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.top, 60)

                    // Goals Section
                    sectionHeader("Daily Goals")

                    VStack(spacing: 14) {
                        settingsField(
                            icon: "flame.fill",
                            iconColor: Color(hex: "FF6B35"),
                            label: "Calorie Goal",
                            suffix: "kcal",
                            value: $calorieGoal,
                            placeholder: "\(Int(appState.goals.dailyCalories))"
                        )

                        settingsField(
                            icon: "bolt.fill",
                            iconColor: Color(hex: "4ECDC4"),
                            label: "Protein Goal",
                            suffix: "g",
                            value: $proteinGoal,
                            placeholder: "\(Int(appState.goals.dailyProtein))"
                        )
                    }

                    Button(action: saveGoals) {
                        HStack(spacing: 8) {
                            if savedAnimation {
                                Image(systemName: "checkmark")
                            }
                            Text(savedAnimation ? "Saved!" : "Save Goals")
                        }
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            savedAnimation ?
                                LinearGradient(colors: [Color(hex: "4ECDC4"), Color(hex: "45B7D1")],
                                               startPoint: .leading, endPoint: .trailing) :
                                LinearGradient(colors: [Color(hex: "FF6B35"), Color(hex: "FF8C42")],
                                               startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(14)
                        .animation(.spring(), value: savedAnimation)
                    }

                    Divider().background(Color.white.opacity(0.1))

                    // API Key Section
                    sectionHeader("OpenAI API Key")

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Required for AI food analysis via GPT-4o Vision.")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.4))
                            .fixedSize(horizontal: false, vertical: true)

                        if showAPIKeyField {
                            SecureField("sk-...", text: $apiKey)
                                .font(.system(size: 15, design: .monospaced))
                                .foregroundColor(.white)
                                .padding(14)
                                .background(Color.white.opacity(0.08))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                )

                            Button(action: saveAPIKey) {
                                Text("Save API Key")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(hex: "FF6B35"))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color(hex: "FF6B35").opacity(0.1))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(hex: "FF6B35").opacity(0.3), lineWidth: 1)
                                    )
                            }
                        } else {
                            Button(action: {
                                apiKey = UserDefaults.standard.string(forKey: "openai_api_key") ?? ""
                                showAPIKeyField = true
                            }) {
                                HStack {
                                    Image(systemName: hasAPIKey ? "key.fill" : "key")
                                        .foregroundColor(hasAPIKey ? Color(hex: "4ECDC4") : Color(hex: "FF6B35"))
                                    Text(hasAPIKey ? "API Key configured ✓" : "Add API Key")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(hasAPIKey ? Color(hex: "4ECDC4") : Color(hex: "FF6B35"))
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13))
                                        .foregroundColor(.white.opacity(0.3))
                                }
                                .padding(16)
                                .background(Color.white.opacity(0.07))
                                .cornerRadius(14)
                            }
                        }

                        Text("Your API key is stored locally on your device and never shared.")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.3))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Divider().background(Color.white.opacity(0.1))

                    // App info
                    sectionHeader("About")

                    VStack(spacing: 10) {
                        infoRow(label: "Version", value: "1.0.0")
                        infoRow(label: "AI Model", value: "GPT-4o Vision")
                        infoRow(label: "Data Storage", value: "On-device only")
                    }
                    .padding(18)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)

                    Spacer().frame(height: 100)
                }
                .padding(.horizontal, 24)
            }
        }
        .onAppear {
            calorieGoal = "\(Int(appState.goals.dailyCalories))"
            proteinGoal = "\(Int(appState.goals.dailyProtein))"
        }
    }

    var hasAPIKey: Bool {
        let key = UserDefaults.standard.string(forKey: "openai_api_key") ?? ""
        return !key.isEmpty
    }

    func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(.white.opacity(0.4))
            .textCase(.uppercase)
            .tracking(1.5)
    }

    func settingsField(icon: String, iconColor: Color, label: String, suffix: String,
                       value: Binding<String>, placeholder: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .font(.system(size: 18))
                .frame(width: 28)

            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.white.opacity(0.7))

            Spacer()

            TextField(placeholder, text: value)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 80)

            Text(suffix)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.4))
        }
        .padding(18)
        .background(Color.white.opacity(0.06))
        .cornerRadius(16)
    }

    func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
        }
    }

    func saveGoals() {
        let cal = Double(calorieGoal) ?? appState.goals.dailyCalories
        let pro = Double(proteinGoal) ?? appState.goals.dailyProtein
        appState.goals = UserGoals(dailyCalories: cal, dailyProtein: pro)

        withAnimation { savedAnimation = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { savedAnimation = false }
        }
    }

    func saveAPIKey() {
        UserDefaults.standard.set(apiKey, forKey: "openai_api_key")
        showAPIKeyField = false
    }
}
