import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var calorieGoal: String = "2000"
    @State private var proteinGoal: String = "150"
    @State private var currentPage = 0

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "0F0F1A"), Color(hex: "1A1A2E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                if currentPage == 0 {
                    welcomePage
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                } else {
                    goalsPage
                        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                }
            }
            .animation(.spring(response: 0.5, dampingFraction: 0.8), value: currentPage)
        }
    }

    // MARK: - Welcome Page
    var welcomePage: some View {
        VStack(spacing: 40) {
            Spacer()

            VStack(spacing: 16) {
                Text("🔥")
                    .font(.system(size: 80))

                Text("FuelTrack")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                Text("Track calories & protein.\nReach your goals.")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
            }

            Spacer()

            VStack(spacing: 20) {
                featureRow(icon: "fork.knife", text: "Log food by name or photo")
                featureRow(icon: "camera.fill", text: "AI-powered photo analysis")
                featureRow(icon: "chart.bar.fill", text: "Track daily progress")
            }
            .padding(.horizontal, 32)

            Spacer()

            Button(action: { currentPage = 1 }) {
                Text("Get Started")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(colors: [Color(hex: "FF6B35"), Color(hex: "FF8C42")],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(16)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 50)
        }
    }

    // MARK: - Goals Page
    var goalsPage: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer().frame(height: 60)

                VStack(spacing: 8) {
                    Text("Set Your Goals")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("You can change these anytime in Settings")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.5))
                }

                // Calorie Goal
                goalCard(
                    icon: "flame.fill",
                    iconColor: Color(hex: "FF6B35"),
                    title: "Daily Calories",
                    subtitle: "kcal / day",
                    value: $calorieGoal,
                    placeholder: "2000"
                )

                // Protein Goal
                goalCard(
                    icon: "bolt.fill",
                    iconColor: Color(hex: "4ECDC4"),
                    title: "Daily Protein",
                    subtitle: "grams / day",
                    value: $proteinGoal,
                    placeholder: "150"
                )

                // Presets
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Presets")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.5))
                        .textCase(.uppercase)
                        .tracking(1.5)

                    HStack(spacing: 10) {
                        presetButton(label: "Cut", cal: "1600", pro: "180")
                        presetButton(label: "Maintain", cal: "2000", pro: "150")
                        presetButton(label: "Bulk", cal: "2500", pro: "175")
                    }
                }
                .padding(.horizontal, 24)

                Spacer().frame(height: 20)

                Button(action: saveGoals) {
                    Text("Start Tracking")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [Color(hex: "FF6B35"), Color(hex: "FF8C42")],
                                           startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(16)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 50)
            }
        }
    }

    // MARK: - Subviews
    func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color(hex: "FF6B35"))
                .frame(width: 40)
            Text(text)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
            Spacer()
        }
    }

    func goalCard(icon: String, iconColor: Color, title: String, subtitle: String,
                  value: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.system(size: 20, weight: .bold))
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }

            HStack(alignment: .lastTextBaseline, spacing: 8) {
                TextField(placeholder, text: value)
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .keyboardType(.numberPad)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(subtitle)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.bottom, 6)
            }
        }
        .padding(24)
        .background(Color.white.opacity(0.07))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .padding(.horizontal, 24)
    }

    func presetButton(label: String, cal: String, pro: String) -> some View {
        Button(action: {
            calorieGoal = cal
            proteinGoal = pro
        }) {
            Text(label)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
        }
    }

    func saveGoals() {
        let cal = Double(calorieGoal) ?? 2000
        let pro = Double(proteinGoal) ?? 150
        appState.completeOnboarding(goals: UserGoals(dailyCalories: cal, dailyProtein: pro))
    }
}
