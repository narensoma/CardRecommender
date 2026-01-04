import Foundation

struct Product: Identifiable, Codable {
    let id: UUID
    let name: String
    let category: ProductCategory
    let estimatedPrice: PriceRange
    let retailers: [String]
    let imageData: Data?

    init(id: UUID = UUID(), name: String, category: ProductCategory, estimatedPrice: PriceRange, retailers: [String], imageData: Data? = nil) {
        self.id = id
        self.name = name
        self.category = category
        self.estimatedPrice = estimatedPrice
        self.retailers = retailers
        self.imageData = imageData
    }
}

enum ProductCategory: String, Codable, CaseIterable {
    case electronics = "Electronics"
    case appliances = "Appliances"
    case fashion = "Fashion"
    case groceries = "Groceries"
    case travel = "Travel"
    case dining = "Dining"
    case gas = "Gas"
    case entertainment = "Entertainment"
    case homeImprovement = "Home Improvement"
    case other = "Other"

    var icon: String {
        switch self {
        case .electronics: return "laptopcomputer"
        case .appliances: return "washer"
        case .fashion: return "tshirt"
        case .groceries: return "cart"
        case .travel: return "airplane"
        case .dining: return "fork.knife"
        case .gas: return "fuelpump"
        case .entertainment: return "tv"
        case .homeImprovement: return "hammer"
        case .other: return "bag"
        }
    }
}

struct PriceRange: Codable {
    let min: Double
    let max: Double

    var formatted: String {
        if min == max {
            return "$\(Int(min))"
        }
        return "$\(Int(min)) - $\(Int(max))"
    }

    var midpoint: Double {
        (min + max) / 2
    }
}

// MARK: - API Response Models

struct ProductRecognitionResponse: Codable {
    let productName: String
    let category: String
    let priceMin: Double
    let priceMax: Double
    let retailers: [String]

    func toProduct(imageData: Data?) -> Product {
        let category = ProductCategory(rawValue: category) ?? .other
        return Product(
            name: productName,
            category: category,
            estimatedPrice: PriceRange(min: priceMin, max: priceMax),
            retailers: retailers,
            imageData: imageData
        )
    }
}
