import Foundation
import UIKit

class OpenAIService {
    static let shared = OpenAIService()

    // MARK: - IMPORTANT: Replace with your actual OpenAI API key
    // Store this securely in production (Keychain or environment variable)
    private var apiKey: String {
        // In production, retrieve from Keychain:
        // return KeychainHelper.get("openai_api_key") ?? ""
        return UserDefaults.standard.string(forKey: "openai_api_key") ?? ""
    }

    private let endpoint = "https://api.openai.com/v1/chat/completions"

    // MARK: - Analyze Food from Image
    func analyzeFoodImage(_ image: UIImage) async throws -> FoodAnalysisResult {
        guard !apiKey.isEmpty else {
            throw OpenAIError.missingAPIKey
        }

        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw OpenAIError.imageProcessingFailed
        }
        let base64Image = imageData.base64EncodedString()

        let prompt = """
        Analyze this food image carefully. Provide a detailed nutritional estimate.

        Respond ONLY with valid JSON in this exact format:
        {
          "food_name": "name of the food or meal",
          "estimated_amount": "estimated portion size with unit (e.g. '250g', '1 cup', '1 medium plate')",
          "calories": 350,
          "protein_grams": 25.5,
          "confidence": 0.85,
          "notes": "any relevant notes about the estimate"
        }

        Be as accurate as possible. Consider:
        - Visual cues for portion size (plate size, utensils, hands if visible)
        - Food type, cooking method, and ingredients
        - Standard serving sizes for the identified food
        - Visible quantities and proportions

        Return ONLY the JSON object, no other text.
        """

        let requestBody: [String: Any] = [
            "model": "gpt-4o",
            "max_tokens": 500,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "image_url",
                            "image_url": [
                                "url": "data:image/jpeg;base64,\(base64Image)",
                                "detail": "high"
                            ]
                        ],
                        [
                            "type": "text",
                            "text": prompt
                        ]
                    ]
                ]
            ]
        ]

        return try await performRequest(body: requestBody)
    }

    // MARK: - Analyze Food from Text Description
    func analyzeFoodText(name: String, amount: String) async throws -> FoodAnalysisResult {
        guard !apiKey.isEmpty else {
            throw OpenAIError.missingAPIKey
        }

        let prompt = """
        Calculate the nutritional information for: \(amount) of \(name)

        Respond ONLY with valid JSON in this exact format:
        {
          "food_name": "\(name)",
          "estimated_amount": "\(amount)",
          "calories": 350,
          "protein_grams": 25.5,
          "confidence": 0.95,
          "notes": "any relevant notes"
        }

        Use accurate nutritional data. Account for the specific amount provided.
        Return ONLY the JSON object, no other text.
        """

        let requestBody: [String: Any] = [
            "model": "gpt-4o",
            "max_tokens": 300,
            "messages": [
                [
                    "role": "user",
                    "content": prompt
                ]
            ]
        ]

        return try await performRequest(body: requestBody)
    }

    // MARK: - Private Request Handler
    private func performRequest(body: [String: Any]) async throws -> FoodAnalysisResult {
        guard let url = URL(string: endpoint) else {
            throw OpenAIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw OpenAIError.invalidResponse
        }

        if httpResponse.statusCode == 401 {
            throw OpenAIError.invalidAPIKey
        }

        guard httpResponse.statusCode == 200 else {
            throw OpenAIError.apiError(statusCode: httpResponse.statusCode)
        }

        // Parse OpenAI response
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw OpenAIError.parsingFailed
        }

        // Parse the JSON content from the model response
        let cleanedContent = content
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let contentData = cleanedContent.data(using: .utf8),
              let resultJSON = try JSONSerialization.jsonObject(with: contentData) as? [String: Any] else {
            throw OpenAIError.parsingFailed
        }

        let foodName = resultJSON["food_name"] as? String ?? "Unknown Food"
        let estimatedAmount = resultJSON["estimated_amount"] as? String ?? ""
        let calories = resultJSON["calories"] as? Double ?? 0
        let protein = resultJSON["protein_grams"] as? Double ?? 0
        let confidence = resultJSON["confidence"] as? Double ?? 0.8
        let notes = resultJSON["notes"] as? String

        return FoodAnalysisResult(
            name: foodName,
            estimatedAmount: estimatedAmount,
            calories: calories,
            protein: protein,
            confidence: confidence,
            notes: notes
        )
    }
}

// MARK: - Errors
enum OpenAIError: LocalizedError {
    case missingAPIKey
    case invalidAPIKey
    case invalidURL
    case invalidResponse
    case imageProcessingFailed
    case parsingFailed
    case apiError(statusCode: Int)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "No API key configured. Please add your OpenAI API key in Settings."
        case .invalidAPIKey:
            return "Invalid API key. Please check your OpenAI API key in Settings."
        case .invalidURL:
            return "Invalid API endpoint URL."
        case .invalidResponse:
            return "Invalid response from server."
        case .imageProcessingFailed:
            return "Failed to process the image."
        case .parsingFailed:
            return "Failed to parse the AI response."
        case .apiError(let code):
            return "API error with status code: \(code)"
        }
    }
}
