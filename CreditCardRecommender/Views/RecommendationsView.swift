import SwiftUI

struct RecommendationsView: View {
    @ObservedObject var viewModel: RecommendationViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCard: Recommendation?

    var body: some View {
        ZStack {
            if viewModel.loadingState.isLoading {
                loadingView
            } else if case .error(let message) = viewModel.loadingState {
                errorView(message)
            } else if viewModel.hasRecommendations {
                resultsView
            }
        }
        .navigationTitle("Recommendations")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(viewModel.loadingState.isLoading)
        .toolbar {
            if !viewModel.loadingState.isLoading {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.reset()
                        dismiss()
                    } label: {
                        Text("Done")
                    }
                }
            }
        }
        .sheet(item: $selectedCard) { recommendation in
            CardDetailView(
                recommendation: recommendation,
                viewModel: viewModel
            )
        }
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack {
            Spacer()
            LoadingView(state: viewModel.loadingState)
            Spacer()
        }
    }

    // MARK: - Error View

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 24) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)

            Text("Something went wrong")
                .font(.title2)
                .fontWeight(.bold)

            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button {
                viewModel.reset()
                dismiss()
            } label: {
                Text("Try Again")
                    .primaryButtonStyle()
            }
            .padding(.horizontal, 40)
        }
        .padding()
    }

    // MARK: - Results View

    private var resultsView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Product summary
                if let product = viewModel.product {
                    CompactProductCard(product: product)
                        .padding(.horizontal)
                }

                // Summary stats
                summaryStats

                // Card recommendations
                VStack(spacing: 16) {
                    HStack {
                        Text("Top Cards for This Purchase")
                            .font(.headline)
                        Spacer()
                    }
                    .padding(.horizontal)

                    ForEach(viewModel.recommendations) { recommendation in
                        RecommendationRow(recommendation: recommendation) {
                            selectedCard = recommendation
                        }
                        .padding(.horizontal)
                    }
                }

                // Disclaimer
                Text("Card offers and rates may vary. Please verify current terms before applying.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .padding(.vertical)
        }
    }

    // MARK: - Summary Stats

    private var summaryStats: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Best Value",
                value: viewModel.topRecommendation?.formattedValue ?? "$0",
                icon: "dollarsign.circle.fill",
                color: .green
            )

            StatCard(
                title: "Top Match",
                value: "\(viewModel.topRecommendation?.matchScore ?? 0)%",
                icon: "star.fill",
                color: .orange
            )

            StatCard(
                title: "Cards Found",
                value: "\(viewModel.recommendations.count)",
                icon: "creditcard.fill",
                color: .blue
            )
        }
        .padding(.horizontal)
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(value)
                .font(.headline)
                .fontWeight(.bold)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(Constants.Layout.smallCornerRadius)
    }
}

// MARK: - Recommendation Row

struct RecommendationRow: View {
    let recommendation: Recommendation
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                // Card preview
                CreditCardView(card: recommendation.card, rank: recommendation.rank)
                    .frame(height: 180)

                // Details section
                VStack(alignment: .leading, spacing: 12) {
                    // Match score
                    HStack {
                        Label(recommendation.matchLabel, systemImage: "star.fill")
                            .font(.caption)
                            .foregroundColor(recommendation.matchColor)

                        Spacer()

                        Text("Est. Value: \(recommendation.formattedValue)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }

                    // Reasoning
                    Text(recommendation.reasoning)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)

                    // Key benefits preview
                    if !recommendation.card.benefits.isEmpty {
                        HStack {
                            ForEach(recommendation.card.benefits.prefix(2), id: \.self) { benefit in
                                Label(benefit, systemImage: "checkmark.circle.fill")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                        }
                    }

                    // View details button
                    HStack {
                        Spacer()
                        Text("View Details")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(Constants.Colors.primary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.primary)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        RecommendationsView(viewModel: {
            let vm = RecommendationViewModel()
            vm.product = Product(
                name: "iPhone 16 Pro",
                category: .electronics,
                estimatedPrice: PriceRange(min: 999, max: 1199),
                retailers: ["Apple", "Best Buy"]
            )
            vm.recommendations = [
                Recommendation(
                    card: CreditCard(
                        name: "Apple Card",
                        issuer: .apple,
                        rewardsRate: "3% Daily Cash",
                        rewardsDescription: "On Apple purchases",
                        annualFee: 0,
                        signUpBonus: nil,
                        introAPR: "0% for 24 months",
                        benefits: ["No fees", "Daily Cash"]
                    ),
                    rank: 1,
                    reasoning: "Best for Apple purchases with 3% back and 0% financing",
                    estimatedValue: 35.97,
                    matchScore: 98
                )
            ]
            return vm
        }())
    }
}
