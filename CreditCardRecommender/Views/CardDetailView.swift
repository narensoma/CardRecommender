import SwiftUI

struct CardDetailView: View {
    let recommendation: Recommendation
    @ObservedObject var viewModel: RecommendationViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var isCardSaved: Bool = false

    var card: CreditCard { recommendation.card }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Card visual
                    CreditCardView(card: card, rank: recommendation.rank)
                        .padding(.horizontal)

                    // Match score
                    matchScoreSection

                    // Key highlights
                    keyHighlights

                    // All benefits
                    benefitsSection

                    // Reasoning
                    reasoningSection

                    // Action buttons
                    actionButtons
                }
                .padding(.vertical)
            }
            .navigationTitle(card.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .onAppear {
                isCardSaved = viewModel.isCardSaved(card)
            }
        }
    }

    // MARK: - Match Score Section

    private var matchScoreSection: some View {
        HStack(spacing: 16) {
            // Score circle
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                    .frame(width: 80, height: 80)

                Circle()
                    .trim(from: 0, to: CGFloat(recommendation.matchScore) / 100)
                    .stroke(
                        recommendation.matchColor,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 0) {
                    Text("\(recommendation.matchScore)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(recommendation.matchLabel)
                    .font(.headline)
                    .foregroundColor(recommendation.matchColor)

                Text("for your purchase")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text("Est. Value: \(recommendation.formattedValue)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }

            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(Constants.Layout.cornerRadius)
        .padding(.horizontal)
    }

    // MARK: - Key Highlights

    private var keyHighlights: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Key Highlights")
                .font(.headline)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                HighlightCard(
                    icon: "percent",
                    title: "Rewards",
                    value: card.rewardsRate,
                    color: .blue
                )

                HighlightCard(
                    icon: "dollarsign.circle",
                    title: "Annual Fee",
                    value: card.annualFee == 0 ? "No Fee" : "$\(card.annualFee)",
                    color: card.annualFee == 0 ? .green : .orange
                )

                if let bonus = card.signUpBonus {
                    HighlightCard(
                        icon: "gift",
                        title: "Sign-Up Bonus",
                        value: bonus,
                        color: .purple
                    )
                }

                if let apr = card.introAPR {
                    HighlightCard(
                        icon: "calendar",
                        title: "Intro APR",
                        value: apr,
                        color: .teal
                    )
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Benefits Section

    private var benefitsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Card Benefits")
                .font(.headline)

            VStack(spacing: 12) {
                ForEach(card.benefits, id: \.self) { benefit in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)

                        Text(benefit)
                            .font(.subheadline)

                        Spacer()
                    }
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(Constants.Layout.cornerRadius)
        }
        .padding(.horizontal)
    }

    // MARK: - Reasoning Section

    private var reasoningSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Why This Card?", systemImage: "lightbulb.fill")
                .font(.headline)
                .foregroundColor(.orange)

            Text(recommendation.reasoning)
                .font(.body)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(Constants.Layout.cornerRadius)
        .padding(.horizontal)
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Apply button
            Button {
                // Open application link
                HapticFeedback.medium()
            } label: {
                HStack {
                    Image(systemName: "arrow.up.right.square")
                    Text("Apply Now")
                }
                .primaryButtonStyle()
            }

            // Save button
            Button {
                toggleSave()
            } label: {
                HStack {
                    Image(systemName: isCardSaved ? "heart.fill" : "heart")
                    Text(isCardSaved ? "Saved" : "Save Card")
                }
                .secondaryButtonStyle()
            }
        }
        .padding(.horizontal)
        .padding(.bottom)
    }

    private func toggleSave() {
        if isCardSaved {
            viewModel.removeCard(card)
        } else {
            viewModel.saveCard(card)
        }
        isCardSaved.toggle()
    }
}

// MARK: - Highlight Card

struct HighlightCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(Constants.Layout.smallCornerRadius)
    }
}

// MARK: - Preview

#Preview {
    CardDetailView(
        recommendation: Recommendation(
            card: CreditCard(
                name: "Chase Freedom Flex",
                issuer: .chase,
                rewardsRate: "5% rotating categories",
                rewardsDescription: "5% on rotating categories, 3% dining, 1% everything else",
                annualFee: 0,
                signUpBonus: "$200 after $500 spend in 3 months",
                introAPR: "0% for 15 months",
                benefits: [
                    "Cell phone protection",
                    "Purchase protection",
                    "Extended warranty",
                    "No annual fee"
                ]
            ),
            rank: 2,
            reasoning: "Great no-fee card with excellent cell phone protection when you pay your bill with it. The 15-month 0% APR gives you flexibility to pay over time.",
            estimatedValue: 215.00,
            matchScore: 92
        ),
        viewModel: RecommendationViewModel()
    )
}
