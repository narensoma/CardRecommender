import SwiftUI

struct CreditCardView: View {
    let card: CreditCard
    let rank: Int?
    var isCompact: Bool = false

    var body: some View {
        ZStack {
            // Card background with gradient
            RoundedRectangle(cornerRadius: Constants.Layout.cardCornerRadius)
                .fill(
                    LinearGradient(
                        colors: [card.issuer.primaryColor, card.issuer.secondaryColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Card content
            VStack(alignment: .leading, spacing: isCompact ? 8 : 12) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(card.issuer.rawValue)
                            .font(isCompact ? .caption : .subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.8))

                        Text(card.name)
                            .font(isCompact ? .subheadline : .title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .lineLimit(2)
                    }

                    Spacer()

                    if let rank = rank {
                        RankBadge(rank: rank)
                    }
                }

                Spacer()

                // Rewards
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("REWARDS")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))

                        Text(card.rewardsRate)
                            .font(isCompact ? .subheadline : .headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }

                    Spacer()

                    if !isCompact {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("ANNUAL FEE")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.7))

                            Text(card.annualFee == 0 ? "No Fee" : "$\(card.annualFee)")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    }
                }

                // Bonus badge
                if let bonus = card.signUpBonus, !isCompact {
                    HStack {
                        Image(systemName: "gift.fill")
                            .font(.caption)
                        Text(bonus)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(Constants.Layout.smallCornerRadius)
                }
            }
            .padding(isCompact ? 12 : 16)
        }
        .aspectRatio(Constants.Layout.cardAspectRatio, contentMode: .fit)
        .shadow(color: card.issuer.primaryColor.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

struct RankBadge: View {
    let rank: Int

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 32, height: 32)

            Text("#\(rank)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.black)
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        CreditCardView(
            card: CreditCard(
                name: "Sapphire Preferred",
                issuer: .chase,
                rewardsRate: "3x points",
                rewardsDescription: "On dining and travel",
                annualFee: 95,
                signUpBonus: "60,000 points after $4,000 spend"
            ),
            rank: 1
        )
        .padding()

        CreditCardView(
            card: CreditCard(
                name: "Blue Cash Preferred",
                issuer: .amex,
                rewardsRate: "6% back",
                rewardsDescription: "On groceries",
                annualFee: 95,
                signUpBonus: "$350 back"
            ),
            rank: 2,
            isCompact: true
        )
        .frame(width: 200)
        .padding()
    }
}
