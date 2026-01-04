import Foundation
import SwiftUI

enum Constants {
    enum Colors {
        static let primary = Color.blue
        static let secondary = Color.purple
        static let accent = Color.orange
        static let success = Color.green
        static let warning = Color.yellow
        static let error = Color.red

        static let cardBackground = Color(.systemBackground)
        static let cardShadow = Color.black.opacity(0.1)

        static let gradientStart = Color(red: 0.0, green: 0.48, blue: 1.0)
        static let gradientEnd = Color(red: 0.34, green: 0.34, blue: 0.84)
    }

    enum Layout {
        static let cornerRadius: CGFloat = 16
        static let smallCornerRadius: CGFloat = 8
        static let cardCornerRadius: CGFloat = 12
        static let padding: CGFloat = 16
        static let smallPadding: CGFloat = 8
        static let largePadding: CGFloat = 24

        static let shadowRadius: CGFloat = 8
        static let shadowY: CGFloat = 4

        static let cardAspectRatio: CGFloat = 1.586 // Standard credit card ratio
    }

    enum Animation {
        static let standard = SwiftUI.Animation.easeInOut(duration: 0.3)
        static let spring = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.7)
        static let quick = SwiftUI.Animation.easeOut(duration: 0.2)
    }

    enum API {
        // Store API key securely - this should come from Keychain or environment
        static var claudeAPIKey: String {
            // In production, retrieve from Keychain
            UserDefaults.standard.string(forKey: "claude_api_key") ?? ""
        }

        static func setAPIKey(_ key: String) {
            UserDefaults.standard.set(key, forKey: "claude_api_key")
        }
    }
}

// MARK: - App Storage Keys

enum StorageKeys {
    static let apiKey = "claude_api_key"
    static let hasCompletedOnboarding = "has_completed_onboarding"
    static let savedCards = "saved_cards"
    static let recentSearches = "recent_searches"
}
