import Foundation
import UIKit

enum ClaudeError: LocalizedError {
    case invalidAPIKey
    case networkError(Error)
    case invalidResponse
    case decodingError(Error)
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .invalidAPIKey:
            return "Invalid API key. Please check your settings."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from server."
        case .decodingError(let error):
            return "Failed to parse response: \(error.localizedDescription)"
        case .apiError(let message):
            return message
        }
    }
}

@MainActor
class ClaudeService: ObservableObject {
    private let apiKey: String
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-sonnet-4-20250514"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    // MARK: - Product Recognition

    func recognizeProduct(from image: UIImage) async throws -> Product {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw ClaudeError.invalidResponse
        }

        let base64Image = imageData.base64EncodedString()

        let systemPrompt = """
        You are a product recognition expert. Analyze the image and identify the product.
        Return your response as a JSON object with this exact structure:
        {
            "productName": "Full product name with model",
            "category": "One of: Electronics, Appliances, Fashion, Groceries, Travel, Dining, Gas, Entertainment, Home Improvement, Other",
            "priceMin": 000,
            "priceMax": 000,
            "retailers": ["Retailer1", "Retailer2"]
        }
        Be specific about the product model when visible. Estimate a realistic price range.
        """

        let userMessage = "Please identify this product and provide details."

        let requestBody: [String: Any] = [
            "model": model,
            "max_tokens": 1024,
            "system": systemPrompt,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "image",
                            "source": [
                                "type": "base64",
                                "media_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ],
                        [
                            "type": "text",
                            "text": userMessage
                        ]
                    ]
                ]
            ]
        ]

        let response = try await sendRequest(body: requestBody)
        let text = try extractText(from: response)

        guard let jsonData = extractJSON(from: text)?.data(using: .utf8) else {
            throw ClaudeError.invalidResponse
        }

        let decoder = JSONDecoder()
        let productResponse = try decoder.decode(ProductRecognitionResponse.self, from: jsonData)

        return productResponse.toProduct(imageData: imageData)
    }

    // MARK: - Credit Card Recommendations

    func getRecommendations(for product: Product) async throws -> [Recommendation] {
        let systemPrompt = """
        You are a credit card expert helping users find the best card for their purchase.
        Analyze the product and recommend the top 5 credit cards.

        Return your response as a JSON object with this exact structure:
        {
            "recommendations": [
                {
                    "cardName": "Card Name",
                    "issuer": "One of: Chase, American Express, Citi, Capital One, Discover, Wells Fargo, Bank of America, U.S. Bank, Apple, Other",
                    "rewardsRate": "5% cash back",
                    "rewardsDescription": "Brief description of rewards",
                    "annualFee": 0,
                    "signUpBonus": "$200 after $500 spend in 3 months",
                    "introAPR": "0% for 15 months",
                    "benefits": ["Benefit 1", "Benefit 2"],
                    "reasoning": "Why this card is good for this purchase",
                    "estimatedValue": 50.00,
                    "matchScore": 95
                }
            ]
        }

        Consider:
        - Rewards rate for this product category
        - Sign-up bonuses that could offset the cost
        - 0% APR financing options
        - Purchase protection and extended warranty
        - Cell phone protection if applicable
        """

        let userMessage = """
        I want to purchase: \(product.name)
        Category: \(product.category.rawValue)
        Estimated Price: \(product.estimatedPrice.formatted)
        Potential Retailers: \(product.retailers.joined(separator: ", "))

        Please recommend the top 5 credit cards for this purchase, ranked by total value.
        """

        let requestBody: [String: Any] = [
            "model": model,
            "max_tokens": 4096,
            "system": systemPrompt,
            "messages": [
                [
                    "role": "user",
                    "content": userMessage
                ]
            ]
        ]

        let response = try await sendRequest(body: requestBody)
        let text = try extractText(from: response)

        guard let jsonData = extractJSON(from: text)?.data(using: .utf8) else {
            throw ClaudeError.invalidResponse
        }

        let decoder = JSONDecoder()
        let cardResponse = try decoder.decode(CardRecommendationResponse.self, from: jsonData)

        return cardResponse.toRecommendations()
    }

    // MARK: - Private Methods

    private func sendRequest(body: [String: Any]) async throws -> [String: Any] {
        guard !apiKey.isEmpty else {
            throw ClaudeError.invalidAPIKey
        }

        guard let url = URL(string: baseURL) else {
            throw ClaudeError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.addValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ClaudeError.invalidResponse
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ClaudeError.invalidResponse
        }

        if httpResponse.statusCode != 200 {
            if let error = json["error"] as? [String: Any],
               let message = error["message"] as? String {
                throw ClaudeError.apiError(message)
            }
            throw ClaudeError.apiError("API error: \(httpResponse.statusCode)")
        }

        return json
    }

    private func extractText(from response: [String: Any]) throws -> String {
        guard let content = response["content"] as? [[String: Any]],
              let firstContent = content.first,
              let text = firstContent["text"] as? String else {
            throw ClaudeError.invalidResponse
        }
        return text
    }

    private func extractJSON(from text: String) -> String? {
        // Try to find JSON in the response
        if let startIndex = text.firstIndex(of: "{"),
           let endIndex = text.lastIndex(of: "}") {
            return String(text[startIndex...endIndex])
        }
        return nil
    }
}
