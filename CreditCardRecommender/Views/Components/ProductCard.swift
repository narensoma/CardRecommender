import SwiftUI

struct ProductCard: View {
    let product: Product
    let imageData: Data?

    var body: some View {
        VStack(spacing: 16) {
            // Product image
            if let imageData = imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 150)
                    .clipped()
                    .cornerRadius(Constants.Layout.smallCornerRadius)
            } else {
                // Placeholder
                RoundedRectangle(cornerRadius: Constants.Layout.smallCornerRadius)
                    .fill(Color(.secondarySystemBackground))
                    .frame(height: 150)
                    .overlay(
                        Image(systemName: product.category.icon)
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                    )
            }

            // Product info
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    // Category badge
                    Label(product.category.rawValue, systemImage: product.category.icon)
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Constants.Colors.primary)
                        .cornerRadius(Constants.Layout.smallCornerRadius)

                    Spacer()

                    // Price
                    Text(product.estimatedPrice.formatted)
                        .font(.headline)
                        .foregroundColor(Constants.Colors.primary)
                }

                Text(product.name)
                    .font(.title3)
                    .fontWeight(.bold)
                    .lineLimit(2)

                // Retailers
                if !product.retailers.isEmpty {
                    HStack {
                        Image(systemName: "building.2")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Text(product.retailers.prefix(3).joined(separator: ", "))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(Constants.Layout.cornerRadius)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Compact Product Card

struct CompactProductCard: View {
    let product: Product

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: Constants.Layout.smallCornerRadius)
                    .fill(Constants.Colors.primary.opacity(0.1))
                    .frame(width: 50, height: 50)

                Image(systemName: product.category.icon)
                    .font(.title3)
                    .foregroundColor(Constants.Colors.primary)
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)

                Text(product.estimatedPrice.formatted)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(Constants.Layout.smallCornerRadius)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        ProductCard(
            product: Product(
                name: "iPhone 16 Pro Max 256GB",
                category: .electronics,
                estimatedPrice: PriceRange(min: 1199, max: 1199),
                retailers: ["Apple Store", "Best Buy", "Amazon"]
            ),
            imageData: nil
        )
        .padding()

        CompactProductCard(
            product: Product(
                name: "iPhone 16 Pro Max 256GB",
                category: .electronics,
                estimatedPrice: PriceRange(min: 1199, max: 1199),
                retailers: ["Apple Store", "Best Buy"]
            )
        )
        .padding()
    }
}
