import SwiftUI
import PhotosUI

struct AddFoodView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var inputMode: InputMode = .text
    @State private var foodName: String = ""
    @State private var foodAmount: String = ""
    @State private var foodUnit: String = "g"

    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var imagePickerSource: UIImagePickerController.SourceType = .photoLibrary

    @State private var analysisResult: FoodAnalysisResult?
    @State private var isAnalyzing = false
    @State private var errorMessage: String?
    @State private var showError = false

    // Manual override fields (shown after AI analysis)
    @State private var overrideCalories: String = ""
    @State private var overrideProtein: String = ""
    @State private var showManualOverride = false

    // Date selection
    @State private var selectedDate: Date = Date()
    @State private var showDatePicker = false

    enum InputMode {
        case text, photo
    }

    let units = ["g", "ml", "oz", "cup", "tbsp", "tsp", "piece"]

    var body: some View {
        ZStack {
            Color(hex: "0F0F1A").ignoresSafeArea()

            VStack(spacing: 0) {
                // Handle bar
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 40, height: 4)
                    .padding(.top, 12)
                    .padding(.bottom, 20)

                // Header
                HStack {
                    Button("Cancel") { dismiss() }
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.5))
                    Spacer()
                    Text("Add Food")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: saveEntry) {
                        Text("Add")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(canSave ? Color(hex: "FF6B35") : Color.white.opacity(0.3))
                    }
                    .disabled(!canSave)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)

                // Mode Selector
                modePicker
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)

                // Date Selector
                datePicker
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        if inputMode == .text {
                            textInputSection
                        } else {
                            photoInputSection
                        }

                        // Analysis Result
                        if let result = analysisResult {
                            analysisResultCard(result)
                        }

                        // Loading
                        if isAnalyzing {
                            loadingCard
                        }

                        Spacer().frame(height: 40)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView(image: $selectedImage, sourceType: imagePickerSource)
        }
        .onChange(of: selectedImage) { _, newImage in
            if newImage != nil { analyzePhoto() }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") {}
        } message: {
            Text(errorMessage ?? "Something went wrong")
        }
    }

    // MARK: - Date Picker
    var datePicker: some View {
        VStack(spacing: 0) {
            Button(action: { withAnimation(.spring()) { showDatePicker.toggle() } }) {
                HStack(spacing: 10) {
                    Image(systemName: "calendar")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isToday ? Color(hex: "FF6B35") : Color(hex: "4ECDC4"))
                    Text(isToday ? "Today" : dateLabel)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: showDatePicker ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.07))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isToday ? Color(hex: "FF6B35").opacity(0.3) : Color(hex: "4ECDC4").opacity(0.3),
                            lineWidth: 1
                        )
                )
            }

            if showDatePicker {
                DatePicker(
                    "",
                    selection: $selectedDate,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .colorScheme(.dark)
                .tint(Color(hex: "FF6B35"))
                .padding(.top, 8)
            }
        }
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: selectedDate)
    }

    // MARK: - Mode Picker
    var modePicker: some View {
        HStack(spacing: 0) {
            modeTab(icon: "text.cursor", label: "Text", mode: .text)
            modeTab(icon: "camera.fill", label: "Photo", mode: .photo)
        }
        .background(Color.white.opacity(0.08))
        .cornerRadius(14)
    }

    func modeTab(icon: String, label: String, mode: InputMode) -> some View {
        Button(action: { withAnimation(.spring()) { inputMode = mode } }) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(label)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
            }
            .foregroundColor(inputMode == mode ? .black : .white.opacity(0.5))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                inputMode == mode ?
                    LinearGradient(colors: [Color(hex: "FF6B35"), Color(hex: "FF8C42")],
                                   startPoint: .leading, endPoint: .trailing)
                        .cornerRadius(12)
                        .eraseToAnyView()
                    : Color.clear.eraseToAnyView()
            )
        }
        .padding(3)
    }

    // MARK: - Text Input
    var textInputSection: some View {
        VStack(spacing: 16) {
            // Food name
            inputField(label: "Food Name", placeholder: "e.g. Ground Beef, Chicken Breast", text: $foodName)

            // Amount + Unit
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Amount")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                    TextField("450", text: $foodAmount)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(.white)
                        .padding(14)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(12)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Unit")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.5))
                    unitPicker
                }
            }

            // Analyze button
            if !foodName.isEmpty && !foodAmount.isEmpty {
                Button(action: analyzeText) {
                    HStack(spacing: 8) {
                        if isAnalyzing {
                            ProgressView()
                                .tint(.black)
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "sparkles")
                        }
                        Text(isAnalyzing ? "Analyzing..." : "Analyze with AI")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(colors: [Color(hex: "FF6B35"), Color(hex: "FF8C42")],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(14)
                }
                .disabled(isAnalyzing)
            }
        }
    }

    var unitPicker: some View {
        Menu {
            ForEach(units, id: \.self) { unit in
                Button(unit) { foodUnit = unit }
            }
        } label: {
            HStack {
                Text(foodUnit)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(14)
            .frame(width: 100)
            .background(Color.white.opacity(0.08))
            .cornerRadius(12)
        }
    }

    // MARK: - Photo Input
    var photoInputSection: some View {
        VStack(spacing: 16) {
            if let image = selectedImage {
                // Show selected image
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .clipped()
                        .cornerRadius(20)

                    Button(action: {
                        selectedImage = nil
                        analysisResult = nil
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                    }
                    .padding(12)
                }
            } else {
                // Photo picker buttons
                VStack(spacing: 12) {
                    photoButton(
                        icon: "camera.fill",
                        label: "Take Photo",
                        subtitle: "Use your camera",
                        action: { imagePickerSource = .camera; showImagePicker = true }
                    )
                    photoButton(
                        icon: "photo.on.rectangle",
                        label: "Choose from Library",
                        subtitle: "Pick an existing photo",
                        action: { imagePickerSource = .photoLibrary; showImagePicker = true }
                    )
                }
            }

            if selectedImage != nil && analysisResult == nil && !isAnalyzing {
                Button(action: analyzePhoto) {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                        Text("Analyze with AI")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(colors: [Color(hex: "FF6B35"), Color(hex: "FF8C42")],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .cornerRadius(14)
                }
            }
        }
    }

    func photoButton(icon: String, label: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color(hex: "FF6B35").opacity(0.15))
                        .frame(width: 50, height: 50)
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: "FF6B35"))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(label)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.4))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(18)
            .background(Color.white.opacity(0.07))
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }

    // MARK: - Analysis Result Card
    func analysisResultCard(_ result: FoodAnalysisResult) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(Color(hex: "FFD700"))
                Text("AI Analysis")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "FFD700"))
                Spacer()
                Text("\(Int(result.confidence * 100))% confident")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
            }

            Divider().background(Color.white.opacity(0.1))

            VStack(alignment: .leading, spacing: 10) {
                resultRow(label: "Food", value: result.name)
                resultRow(label: "Portion", value: result.estimatedAmount)

                HStack(spacing: 0) {
                    // Calories
                    VStack(spacing: 4) {
                        Text("\(Int(result.calories))")
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(Color(hex: "FF6B35"))
                        Text("kcal")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity)

                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 1, height: 40)

                    // Protein
                    VStack(spacing: 4) {
                        Text(String(format: "%.1f", result.protein))
                            .font(.system(size: 28, weight: .black, design: .rounded))
                            .foregroundColor(Color(hex: "4ECDC4"))
                        Text("g protein")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 8)
            }

            if let notes = result.notes, !notes.isEmpty {
                Text(notes)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
                    .italic()
            }

            // Manual override toggle
            Button(action: { showManualOverride.toggle() }) {
                HStack(spacing: 6) {
                    Image(systemName: "pencil")
                        .font(.system(size: 12))
                    Text("Edit values manually")
                        .font(.system(size: 13))
                }
                .foregroundColor(.white.opacity(0.4))
            }

            if showManualOverride {
                HStack(spacing: 12) {
                    overrideField(label: "Calories", placeholder: "\(Int(result.calories))", text: $overrideCalories)
                    overrideField(label: "Protein (g)", placeholder: String(format: "%.1f", result.protein), text: $overrideProtein)
                }
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.07))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(hex: "FFD700").opacity(0.2), lineWidth: 1)
        )
    }

    func resultRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.4))
                .frame(width: 60, alignment: .leading)
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
    }

    func overrideField(label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.white)
                .padding(10)
                .background(Color.white.opacity(0.08))
                .cornerRadius(10)
        }
    }

    // MARK: - Loading Card
    var loadingCard: some View {
        HStack(spacing: 16) {
            ProgressView()
                .tint(Color(hex: "FF6B35"))
                .scaleEffect(1.2)
            VStack(alignment: .leading, spacing: 4) {
                Text("Analyzing food...")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text("GPT-4o Vision is working its magic")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
            }
            Spacer()
        }
        .padding(20)
        .background(Color.white.opacity(0.07))
        .cornerRadius(16)
    }

    // MARK: - Input Field Helper
    func inputField(label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white.opacity(0.5))
            TextField(placeholder, text: text)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(.white)
                .padding(14)
                .background(Color.white.opacity(0.08))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        }
    }

    // MARK: - Logic
    var canSave: Bool {
        analysisResult != nil
    }

    func analyzeText() {
        guard !foodName.isEmpty, !foodAmount.isEmpty else { return }
        isAnalyzing = true
        analysisResult = nil

        Task {
            do {
                let result = try await OpenAIService.shared.analyzeFoodText(
                    name: foodName,
                    amount: "\(foodAmount)\(foodUnit)"
                )
                await MainActor.run {
                    analysisResult = result
                    isAnalyzing = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                    isAnalyzing = false
                }
            }
        }
    }

    func analyzePhoto() {
        guard let image = selectedImage else { return }
        isAnalyzing = true
        analysisResult = nil

        Task {
            do {
                let result = try await OpenAIService.shared.analyzeFoodImage(image)
                await MainActor.run {
                    analysisResult = result
                    foodName = result.name
                    isAnalyzing = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                    isAnalyzing = false
                }
            }
        }
    }

    func saveEntry() {
        guard let result = analysisResult else { return }

        let finalCalories = Double(overrideCalories) ?? result.calories
        let finalProtein = Double(overrideProtein) ?? result.protein
        let amount = Double(foodAmount) ?? 0

        let entry = FoodEntry(
            name: result.name,
            amount: amount > 0 ? amount : 100,
            unit: foodUnit,
            calories: finalCalories,
            protein: finalProtein,
            source: inputMode == .photo ? .photo : .text
        )

        appState.addEntry(entry, to: selectedDate)
        dismiss()
    }
}
