import SwiftUI
import UIKit

enum LoadingState: Equatable {
    case idle
    case recognizingProduct
    case fetchingRecommendations
    case completed
    case error(String)

    var message: String {
        switch self {
        case .idle:
            return ""
        case .recognizingProduct:
            return "Analyzing product..."
        case .fetchingRecommendations:
            return "Finding best cards..."
        case .completed:
            return "Done!"
        case .error(let message):
            return message
        }
    }

    var isLoading: Bool {
        switch self {
        case .recognizingProduct, .fetchingRecommendations:
            return true
        default:
            return false
        }
    }
}

@MainActor
class RecommendationViewModel: ObservableObject {
    @Published var product: Product?
    @Published var recommendations: [Recommendation] = []
    @Published var loadingState: LoadingState = .idle
    @Published var selectedRecommendation: Recommendation?
    @Published var savedCards: [CreditCard] = []

    private var claudeService: ClaudeService?

    init() {
        loadSavedCards()
    }

    // MARK: - API Key Setup

    func setAPIKey(_ key: String) {
        claudeService = ClaudeService(apiKey: key)
        Constants.API.setAPIKey(key)
    }

    var hasAPIKey: Bool {
        !Constants.API.claudeAPIKey.isEmpty
    }

    // MARK: - Process Image

    func processImage(_ image: UIImage) async {
        guard let service = claudeService ?? createServiceFromStoredKey() else {
            loadingState = .error("Please set your API key in Settings")
            return
        }

        // Step 1: Recognize product
        loadingState = .recognizingProduct

        do {
            let recognizedProduct = try await service.recognizeProduct(from: image)
            self.product = recognizedProduct
            HapticFeedback.success()

            // Step 2: Get recommendations
            loadingState = .fetchingRecommendations

            let cardRecommendations = try await service.getRecommendations(for: recognizedProduct)
            self.recommendations = cardRecommendations
            loadingState = .completed
            HapticFeedback.success()

        } catch let error as ClaudeError {
            loadingState = .error(error.localizedDescription)
            HapticFeedback.error()
        } catch {
            loadingState = .error("An unexpected error occurred: \(error.localizedDescription)")
            HapticFeedback.error()
        }
    }

    private func createServiceFromStoredKey() -> ClaudeService? {
        let key = Constants.API.claudeAPIKey
        guard !key.isEmpty else { return nil }
        claudeService = ClaudeService(apiKey: key)
        return claudeService
    }

    // MARK: - Card Management

    func saveCard(_ card: CreditCard) {
        if !savedCards.contains(where: { $0.id == card.id }) {
            savedCards.append(card)
            persistSavedCards()
            HapticFeedback.success()
        }
    }

    func removeCard(_ card: CreditCard) {
        savedCards.removeAll { $0.id == card.id }
        persistSavedCards()
        HapticFeedback.light()
    }

    func isCardSaved(_ card: CreditCard) -> Bool {
        savedCards.contains { $0.id == card.id }
    }

    private func persistSavedCards() {
        if let encoded = try? JSONEncoder().encode(savedCards) {
            UserDefaults.standard.set(encoded, forKey: StorageKeys.savedCards)
        }
    }

    private func loadSavedCards() {
        if let data = UserDefaults.standard.data(forKey: StorageKeys.savedCards),
           let decoded = try? JSONDecoder().decode([CreditCard].self, from: data) {
            savedCards = decoded
        }
    }

    // MARK: - Reset

    func reset() {
        product = nil
        recommendations = []
        loadingState = .idle
        selectedRecommendation = nil
    }

    // MARK: - Computed Properties

    var topRecommendation: Recommendation? {
        recommendations.first
    }

    var hasRecommendations: Bool {
        !recommendations.isEmpty
    }

    var totalPotentialSavings: Double {
        recommendations.reduce(0) { $0 + $1.estimatedValue }
    }
}
