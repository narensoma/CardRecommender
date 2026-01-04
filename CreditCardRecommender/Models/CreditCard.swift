import Foundation
import SwiftUI

struct CreditCard: Identifiable, Codable {
    let id: UUID
    let name: String
    let issuer: CardIssuer
    let rewardsRate: String
    let rewardsDescription: String
    let annualFee: Int
    let signUpBonus: String?
    let introAPR: String?
    let benefits: [String]
    let bestFor: [ProductCategory]

    init(
        id: UUID = UUID(),
        name: String,
        issuer: CardIssuer,
        rewardsRate: String,
        rewardsDescription: String,
        annualFee: Int,
        signUpBonus: String? = nil,
        introAPR: String? = nil,
        benefits: [String] = [],
        bestFor: [ProductCategory] = []
    ) {
        self.id = id
        self.name = name
        self.issuer = issuer
        self.rewardsRate = rewardsRate
        self.rewardsDescription = rewardsDescription
        self.annualFee = annualFee
        self.signUpBonus = signUpBonus
        self.introAPR = introAPR
        self.benefits = benefits
        self.bestFor = bestFor
    }
}

enum CardIssuer: String, Codable, CaseIterable {
    case chase = "Chase"
    case amex = "American Express"
    case citi = "Citi"
    case capitalOne = "Capital One"
    case discover = "Discover"
    case wellsFargo = "Wells Fargo"
    case bankOfAmerica = "Bank of America"
    case usBank = "U.S. Bank"
    case apple = "Apple"
    case other = "Other"

    var primaryColor: Color {
        switch self {
        case .chase: return Color(red: 0.0, green: 0.4, blue: 0.8)
        case .amex: return Color(red: 0.0, green: 0.47, blue: 0.75)
        case .citi: return Color(red: 0.0, green: 0.31, blue: 0.64)
        case .capitalOne: return Color(red: 0.84, green: 0.0, blue: 0.13)
        case .discover: return Color(red: 1.0, green: 0.4, blue: 0.0)
        case .wellsFargo: return Color(red: 0.82, green: 0.0, blue: 0.11)
        case .bankOfAmerica: return Color(red: 0.88, green: 0.07, blue: 0.23)
        case .usBank: return Color(red: 0.0, green: 0.24, blue: 0.53)
        case .apple: return Color.black
        case .other: return Color.gray
        }
    }

    var secondaryColor: Color {
        switch self {
        case .chase: return Color(red: 0.0, green: 0.55, blue: 0.9)
        case .amex: return Color(red: 0.0, green: 0.6, blue: 0.85)
        case .citi: return Color(red: 0.0, green: 0.45, blue: 0.8)
        case .capitalOne: return Color(red: 0.95, green: 0.2, blue: 0.3)
        case .discover: return Color(red: 1.0, green: 0.55, blue: 0.2)
        case .wellsFargo: return Color(red: 0.95, green: 0.8, blue: 0.0)
        case .bankOfAmerica: return Color(red: 0.95, green: 0.2, blue: 0.35)
        case .usBank: return Color(red: 0.2, green: 0.4, blue: 0.7)
        case .apple: return Color.gray
        case .other: return Color.secondary
        }
    }
}

struct Recommendation: Identifiable, Codable {
    let id: UUID
    let card: CreditCard
    let rank: Int
    let reasoning: String
    let estimatedValue: Double
    let matchScore: Int // 0-100

    init(
        id: UUID = UUID(),
        card: CreditCard,
        rank: Int,
        reasoning: String,
        estimatedValue: Double,
        matchScore: Int
    ) {
        self.id = id
        self.card = card
        self.rank = rank
        self.reasoning = reasoning
        self.estimatedValue = estimatedValue
        self.matchScore = matchScore
    }

    var formattedValue: String {
        "$\(Int(estimatedValue))"
    }

    var matchLabel: String {
        switch matchScore {
        case 90...100: return "Excellent Match"
        case 75..<90: return "Great Match"
        case 60..<75: return "Good Match"
        default: return "Fair Match"
        }
    }

    var matchColor: Color {
        switch matchScore {
        case 90...100: return .green
        case 75..<90: return .blue
        case 60..<75: return .orange
        default: return .gray
        }
    }
}

// MARK: - API Response

struct CardRecommendationResponse: Codable {
    let recommendations: [RecommendationData]

    struct RecommendationData: Codable {
        let cardName: String
        let issuer: String
        let rewardsRate: String
        let rewardsDescription: String
        let annualFee: Int
        let signUpBonus: String?
        let introAPR: String?
        let benefits: [String]
        let reasoning: String
        let estimatedValue: Double
        let matchScore: Int
    }

    func toRecommendations() -> [Recommendation] {
        recommendations.enumerated().map { index, data in
            let issuer = CardIssuer(rawValue: data.issuer) ?? .other
            let card = CreditCard(
                name: data.cardName,
                issuer: issuer,
                rewardsRate: data.rewardsRate,
                rewardsDescription: data.rewardsDescription,
                annualFee: data.annualFee,
                signUpBonus: data.signUpBonus,
                introAPR: data.introAPR,
                benefits: data.benefits
            )
            return Recommendation(
                card: card,
                rank: index + 1,
                reasoning: data.reasoning,
                estimatedValue: data.estimatedValue,
                matchScore: data.matchScore
            )
        }
    }
}
